import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/sync/sync_api.dart' show syncUrl;
import '../onboarding/onboarding_state.dart' show sharedPreferencesProvider;
import 'cards.dart';

/// Sending a dua card to someone: the card goes to the sync Worker
/// (server/sync, `/v1/cards`) and comes back as a code and a link. Whoever
/// opens it adds a copy to their own cards. No sign-in either way.
///
/// Items travel as references (ayah ids, Hisn numbers, dua ids) plus own
/// words: Quran and dua text always comes from the recipient's own packs.

/// No 0/O or 1/I: the code is read aloud and typed. Same as the Worker.
const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const cardCodeLength = 8;

/// "abcd-efgh", "ABCDEFGH " → "ABCDEFGH"; null when it can't be a code.
String? normalCardCode(String value) {
  final code = value.toUpperCase().replaceAll(RegExp(r'[\s-]'), '');
  if (code.length != cardCodeLength) return null;
  if (code.split('').any((c) => !_alphabet.contains(c))) return null;
  return code;
}

/// "ABCD-EFGH", as shown and shared.
String prettyCardCode(String code) =>
    '${code.substring(0, 4)}-${code.substring(4)}';

/// The link a sent card opens: a page with "Open in Tadabr".
String cardLink(String code) => '${_trim(syncUrl)}/c/$code';

String _trim(String base) =>
    base.endsWith('/') ? base.substring(0, base.length - 1) : base;

/// A card someone sent: its name, who sent it, and its items.
typedef SentCard = ({
  String code,
  String name,
  String from,
  List<CardItemDraft> items,
});

/// Why sending or opening a card failed.
enum CardLinkError { offline, notFound, limit }

class CardLinkException implements Exception {
  const CardLinkException(this.error);
  final CardLinkError error;
}

abstract interface class CardLinksApi {
  /// Stores the card and returns its code.
  Future<String> send({
    required String device,
    required String name,
    required String from,
    required List<CardItemDraft> items,
  });

  /// The card behind [code].
  Future<SentCard> open(String code);
}

Map<String, Object?> _itemJson(CardItemDraft i) => {
  'kind': i.kind,
  'repeat': i.repeat,
  if (i.kind == 'quran') ...{'ayahFrom': i.ayahFrom, 'ayahTo': i.ayahTo},
  if (i.kind == 'own') ...{'title': i.title, 'body': i.body},
  if (i.kind == 'dua' || i.kind == 'daily') 'ref': i.ref,
};

CardItemDraft _itemOf(Map<String, dynamic> j) => (
  kind: j['kind'] as String,
  ref: j['ref'] as String? ?? '',
  ayahFrom: j['ayahFrom'] as int?,
  ayahTo: j['ayahTo'] as int?,
  title: j['title'] as String? ?? '',
  body: j['body'] as String? ?? '',
  repeat: j['repeat'] as int? ?? 1,
);

SentCard _cardOf(Map<String, dynamic> j) => (
  code: j['code'] as String,
  name: j['name'] as String,
  from: j['from'] as String? ?? '',
  items: [
    for (final i in j['items'] as List)
      _itemOf(Map<String, dynamic>.from(i as Map)),
  ],
);

class HttpCardLinksApi implements CardLinksApi {
  HttpCardLinksApi(String base) : base = _trim(base);
  final String base;

  @override
  Future<String> send({
    required String device,
    required String name,
    required String from,
    required List<CardItemDraft> items,
  }) async {
    final (status, text) = await _request('POST', '$base/v1/cards', {
      'device': device,
      'name': name,
      'from': from,
      'items': [for (final i in items) _itemJson(i)],
    });
    if (status == 429) throw const CardLinkException(CardLinkError.limit);
    if (status != 201) throw const CardLinkException(CardLinkError.offline);
    return (jsonDecode(text) as Map<String, dynamic>)['code'] as String;
  }

  @override
  Future<SentCard> open(String code) async {
    final (status, text) = await _request('GET', '$base/v1/cards/$code');
    if (status == 404) throw const CardLinkException(CardLinkError.notFound);
    if (status != 200) throw const CardLinkException(CardLinkError.offline);
    try {
      return _cardOf(jsonDecode(text) as Map<String, dynamic>);
    } on Object {
      throw const CardLinkException(CardLinkError.offline);
    }
  }

  Future<(int, String)> _request(
    String method,
    String url, [
    Object? body,
  ]) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final req = await client.openUrl(method, Uri.parse(url));
      req.headers.set(HttpHeaders.acceptHeader, 'application/json');
      if (body != null) {
        req.headers.contentType = ContentType.json;
        req.write(jsonEncode(body));
      }
      final res = await req.close().timeout(const Duration(seconds: 15));
      return (res.statusCode, await res.transform(utf8.decoder).join());
    } on IOException {
      throw const CardLinkException(CardLinkError.offline);
    } on TimeoutException {
      throw const CardLinkException(CardLinkError.offline);
    } finally {
      client.close();
    }
  }
}

/// Keeps sent cards for this run only: tests, and builds without a Worker.
class MemoryCardLinksApi implements CardLinksApi {
  final cards = <String, SentCard>{};
  var _next = 0;

  @override
  Future<String> send({
    required String device,
    required String name,
    required String from,
    required List<CardItemDraft> items,
  }) async {
    final code = 'ABCDEFG${_alphabet[_next++ % _alphabet.length]}';
    cards[code] = (code: code, name: name, from: from, items: items);
    return code;
  }

  @override
  Future<SentCard> open(String code) async =>
      cards[code] ?? (throw const CardLinkException(CardLinkError.notFound));
}

final cardLinksApiProvider = Provider<CardLinksApi>(
  (ref) => syncUrl.isEmpty ? MemoryCardLinksApi() : HttpCardLinksApi(syncUrl),
);

/// Whether cards can be sent and added by code in this build.
final cardLinksEnabledProvider = Provider<bool>((ref) => syncUrl.isNotEmpty);

/// This phone, for the Worker's daily limit on sent cards.
final cardDeviceProvider = Provider<String>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final saved = prefs.getString('cards.device');
  if (saved != null) return saved;
  final random = Random.secure();
  final id = List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
  unawaited(prefs.setString('cards.device', id));
  return id;
});

/// The card opened from a link or a code. Not retried by itself: a missing
/// code never appears, and offline shows Try again.
final sentCardProvider = FutureProvider.autoDispose.family<SentCard, String>(
  (ref, code) => ref.watch(cardLinksApiProvider).open(code),
  retry: (_, _) => null,
);

/// Codes already added on this phone, with the card each became: opening the
/// same link again shows that card instead of adding a second copy.
class AddedCardCodes extends Notifier<Map<String, int>> {
  static const storageKey = 'cards.added';

  @override
  Map<String, int> build() {
    final raw = ref.read(sharedPreferencesProvider).getString(storageKey);
    if (raw == null) return const {};
    return Map<String, int>.from(jsonDecode(raw) as Map);
  }

  void add(String code, int card) {
    state = {...state, code: card};
    unawaited(
      ref
          .read(sharedPreferencesProvider)
          .setString(storageKey, jsonEncode(state)),
    );
  }
}

final addedCardCodesProvider =
    NotifierProvider<AddedCardCodes, Map<String, int>>(AddedCardCodes.new);
