import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/athar/athar_screens.dart' show AtharScreen;
import '../features/audio/player_screen.dart';
import '../features/badges/badges_screen.dart';
import '../features/cards/card_screens.dart';
import '../features/cards/card_send.dart' show SentCardScreen;
import '../features/cards/cards.dart' show CardItemDraft, cardOfGoal;
import '../features/community/community_screen.dart';
import '../features/community/event_detail.dart';
import '../features/community/share_event.dart';
import '../features/goals/goals.dart' show hadithGoalKey, quranGoalKey;
import '../features/goals/goals_screen.dart';
import '../features/goals/manage_goals_screen.dart';
import '../features/hadith/daily_duas.dart';
import '../features/hadith/hadith_detail.dart';
import '../features/hadith/hadith_screen.dart';
import '../features/home/home_screen.dart';
import '../features/lookback/lookback.dart' show LookbackKind;
import '../features/lookback/lookback_screens.dart';
import '../features/memorise/memorise_screen.dart';
import '../features/onboarding/onboarding_flow.dart';
import '../features/onboarding/onboarding_state.dart';
import '../features/profile/goal_detail_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/profile/progress_screen.dart';
import '../features/quran/bookmarks_screen.dart';
import '../features/quran/mushaf_screen.dart';
import '../features/quran/quran_screen.dart';
import '../features/quran/tafsir_screen.dart';
import '../features/scan/scan_screen.dart';
import '../features/search/books_search.dart' show AskScreen;
import '../features/search/search_screen.dart';
import 'app_shell.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Scroll controllers for tabs that scroll to the top when tapped again.
final homeScrollProvider = Provider<ScrollController>((ref) {
  final c = ScrollController();
  ref.onDispose(c.dispose);
  return c;
});
final quranScrollProvider = Provider<ScrollController>((ref) {
  final c = ScrollController();
  ref.onDispose(c.dispose);
  return c;
});

/// Turns the custom-scheme deep link `tadabr://quran/18/10` into the app path
/// `/quran/18/10`; other locations pass through.
String? deepLinkPath(Uri uri) {
  if (uri.scheme != 'tadabr') return null;
  return '/${uri.host}${uri.path}';
}

int _int(GoRouterState s, String name, int fallback) =>
    int.tryParse(s.pathParameters[name] ?? '') ?? fallback;

/// The app's routes: onboarding until it is finished, then four tabs. The
/// reader, tafsir and bookmarks open above the tab bar.
final routerProvider = Provider<GoRouter>((ref) {
  final completed = ValueNotifier(ref.read(onboardingProvider).completed);
  ref.listen(
    onboardingProvider.select((a) => a.completed),
    (_, v) => completed.value = v,
  );
  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/home',
    refreshListenable: completed,
    redirect: (context, state) {
      final link = deepLinkPath(state.uri);
      if (link != null) return link;
      final atOnboarding = state.matchedLocation == '/onboarding';
      if (!completed.value) return atOnboarding ? null : '/onboarding';
      return atOnboarding ? '/home' : null;
    },
    routes: [
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingFlow()),
      GoRoute(path: '/memorise', builder: (_, _) => const MemoriseScreen()),
      GoRoute(path: '/scan', builder: (_, _) => const ScanScreen()),
      GoRoute(
        path: '/ask',
        builder: (_, s) => AskScreen(initial: s.uri.queryParameters['q'] ?? ''),
      ),
      GoRoute(path: '/goal/quran', builder: (_, _) => const GoalReaderRoute()),
      GoRoute(path: '/goals', builder: (_, _) => const GoalsScreen()),
      GoRoute(
        path: '/routine/goals',
        builder: (_, _) => const ManageGoalsScreen(),
      ),
      GoRoute(
        path: '/routine/goals/edit',
        builder: (_, _) => const EditGoalsScreen(),
      ),
      GoRoute(path: '/today', builder: (_, _) => const TodayScreen()),
      GoRoute(
        path: '/goals/:kind',
        builder: (_, s) {
          final kind = s.pathParameters['kind']!;
          if (cardOfGoal(kind) case final card?) {
            return CardGoalScreen(card: card);
          }
          return GoalDetailScreen(
            kind: kind == hadithGoalKey ? hadithGoalKey : quranGoalKey,
          );
        },
      ),
      GoRoute(
        path: '/goals/:kind/edit',
        builder: (_, s) => GoalEditScreen(
          kind: s.pathParameters['kind'] == hadithGoalKey
              ? hadithGoalKey
              : quranGoalKey,
        ),
      ),
      GoRoute(
        path: '/lookbacks',
        builder: (_, _) => const LookbacksScreen(),
        routes: [
          GoRoute(
            path: ':kind',
            builder: (_, s) => LookbackPlayer(
              kind:
                  LookbackKind.values.asNameMap()[s.pathParameters['kind']] ??
                  LookbackKind.month,
            ),
          ),
        ],
      ),
      GoRoute(path: '/progress', builder: (_, _) => const ProgressScreen()),
      GoRoute(path: '/badges', builder: (_, _) => const BadgesScreen()),
      GoRoute(path: '/athar', builder: (_, _) => const AtharScreen()),
      // Community: from Home and Profile (no longer a tab).
      GoRoute(
        path: '/community',
        builder: (_, _) => const CommunityScreen(),
        routes: [
          GoRoute(path: 'new', builder: (_, _) => const ShareEventScreen()),
          GoRoute(
            path: 'event/:id',
            builder: (_, state) =>
                EventDetailScreen(id: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(path: '/cards', builder: (_, _) => const CardsScreen()),
      // A card someone sent: tadabr://card/<code>, or a typed code.
      GoRoute(
        path: '/card/:code',
        builder: (_, s) => SentCardScreen(code: s.pathParameters['code']!),
      ),
      GoRoute(
        path: '/cards/new',
        builder: (_, s) => CardEditScreen(first: s.extra as CardItemDraft?),
      ),
      GoRoute(
        path: '/cards/:id',
        builder: (_, s) => CardScreen(id: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/cards/:id/edit',
        builder: (_, s) =>
            CardEditScreen(id: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/cards/:id/do',
        builder: (_, s) => CardDoScreen(id: int.parse(s.pathParameters['id']!)),
      ),
      // The full audio player slides up over everything.
      GoRoute(
        path: '/player',
        pageBuilder: (_, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const PlayerScreen(),
          transitionDuration: const Duration(milliseconds: 380),
          reverseTransitionDuration: const Duration(milliseconds: 260),
          transitionsBuilder: (_, a, _, child) => SlideTransition(
            position: Tween(begin: const Offset(0, 1), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: a,
                    curve: Curves.easeOutCubic,
                    reverseCurve: Curves.easeInCubic,
                  ),
                ),
            child: child,
          ),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/quran',
                builder: (_, _) => const QuranScreen(),
                routes: [
                  GoRoute(
                    path: 'bookmarks',
                    parentNavigatorKey: _rootKey,
                    builder: (_, _) => const BookmarksScreen(),
                  ),
                  GoRoute(
                    path: 'search',
                    parentNavigatorKey: _rootKey,
                    builder: (_, s) => SearchScreen(
                      scan: s.uri.queryParameters['scan'] == '1',
                    ),
                  ),
                  GoRoute(
                    path: 'page/:page',
                    parentNavigatorKey: _rootKey,
                    builder: (_, s) => MushafScreen(page: _int(s, 'page', 1)),
                  ),
                  GoRoute(
                    path: ':surah/:ayah',
                    parentNavigatorKey: _rootKey,
                    builder: (_, s) => QuranReaderRoute(
                      surah: _int(s, 'surah', 1).clamp(1, 114),
                      ayah: _int(s, 'ayah', 1),
                    ),
                    routes: [
                      GoRoute(
                        path: 'tafsir',
                        parentNavigatorKey: _rootKey,
                        builder: (_, s) => TafsirScreen(
                          surah: _int(s, 'surah', 1),
                          ayah: _int(s, 'ayah', 1),
                          focusReflection:
                              s.uri.queryParameters['focus'] == 'reflection',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/hadith',
                builder: (context, _) => const HadithTab(),
                routes: [
                  GoRoute(
                    path: 'book/:book',
                    parentNavigatorKey: _rootKey,
                    builder: (_, s) =>
                        HadithBookScreen(book: s.pathParameters['book']!),
                    routes: [
                      GoRoute(
                        path: ':chapter',
                        parentNavigatorKey: _rootKey,
                        builder: (_, s) => HadithChapterScreen(
                          book: s.pathParameters['book']!,
                          chapter: _int(s, 'chapter', 1),
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'one/:id',
                    parentNavigatorKey: _rootKey,
                    builder: (_, s) => HadithScreen(
                      key: ValueKey(s.pathParameters['id']),
                      id: _int(s, 'id', 0),
                    ),
                  ),
                  GoRoute(
                    path: 'search',
                    parentNavigatorKey: _rootKey,
                    builder: (_, _) => const HadithSearchScreen(),
                  ),
                  GoRoute(
                    path: 'duas/:key',
                    parentNavigatorKey: _rootKey,
                    builder: (_, s) =>
                        DuaListScreen(listKey: s.pathParameters['key']!),
                  ),
                  GoRoute(
                    path: 'daily/:occasion',
                    parentNavigatorKey: _rootKey,
                    builder: (_, s) =>
                        DailyOccasionScreen(occasion: _int(s, 'occasion', 1)),
                  ),
                  GoRoute(
                    path: 'daily/dua/:n',
                    parentNavigatorKey: _rootKey,
                    builder: (_, s) =>
                        DailyDuaScreen(n: s.pathParameters['n']!),
                  ),
                  GoRoute(
                    path: 'dua/:id',
                    parentNavigatorKey: _rootKey,
                    builder: (_, s) => DuaScreen(id: s.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/routine',
                builder: (context, _) => const GoalsScreen(tab: true),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  ref.onDispose(completed.dispose);
  return router;
});
