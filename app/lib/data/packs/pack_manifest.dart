/// One downloadable file listed in the catalog's `manifest.json`.
class PackFile {
  const PackFile({
    required this.id,
    required this.file,
    required this.sha256,
    required this.sizeBytes,
  });

  /// `quran` for the Quran pack; an extra's own id otherwise
  /// (e.g. `ibn-kathir-en`).
  final String id;
  final String file, sha256;
  final int sizeBytes;

  Map<String, Object?> toJson() => {
    'id': id,
    'file': file,
    'sha256': sha256,
    'size_bytes': sizeBytes,
  };

  static PackFile fromJson(Map<String, dynamic> j, {String? id}) => PackFile(
    id: id ?? j['id'] as String,
    file: j['file'] as String,
    sha256: j['sha256'] as String,
    sizeBytes: (j['size_bytes'] as num).toInt(),
  );
}

/// The packs the catalog publishes: the Quran pack and optional extras
/// (tafsirs), each with its checksum.
class PackManifest {
  const PackManifest({required this.packVersion, required this.files});

  static const quranId = 'quran';

  final String packVersion;
  final Map<String, PackFile> files;

  static PackManifest fromJson(Map<String, dynamic> j) {
    final quran = PackFile.fromJson(
      j['pack'] as Map<String, dynamic>,
      id: quranId,
    );
    return PackManifest(
      packVersion: j['pack_version'] as String,
      files: {
        quranId: quran,
        for (final e in (j['extras'] as List? ?? const []))
          (e as Map<String, dynamic>)['id'] as String: PackFile.fromJson(e),
      },
    );
  }
}
