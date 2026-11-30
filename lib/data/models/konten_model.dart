import 'package:test23/core/validators/konten_validator.dart';

class KontenModel {
  final Map<String, dynamic> rawMap;
  final int? numericId;
  final String sumber;
  final String itemKey;
  final String title;
  final String description;
  final String penulis;
  final String jenisEdukasi;
  final String mediaUrl;
  final String tipeMedia;
  final DateTime? releaseDate;

  const KontenModel({
    required this.rawMap,
    required this.numericId,
    required this.sumber,
    required this.itemKey,
    required this.title,
    required this.description,
    required this.penulis,
    required this.jenisEdukasi,
    required this.mediaUrl,
    required this.tipeMedia,
    required this.releaseDate,
  });

  factory KontenModel.fromMap(Map<String, dynamic> map) {
    final title = map['title']?.toString().trim().isNotEmpty == true
        ? map['title'].toString().trim()
        : 'Edukasi TR4SH';
    final description =
        map['description']?.toString().trim().isNotEmpty == true
            ? map['description'].toString().trim()
            : 'Tidak ada deskripsi tersedia.';
    final penulis = map['penulis']?.toString().trim().isNotEmpty == true
        ? map['penulis'].toString().trim()
        : 'Komunitas TR4SH';
    final jenisEdukasi =
        map['jenis_edukasi']?.toString().trim().isNotEmpty == true
            ? map['jenis_edukasi'].toString().trim()
            : 'Edukasi Lingkungan';
    final mediaUrl = map['media_url']?.toString().trim() ?? '';
    final tipeMedia =
        map['tipe_media']?.toString().trim().isNotEmpty == true
            ? map['tipe_media'].toString().trim()
            : 'Video YouTube';

    final sumber = _resolveSumber(map, penulis);
    final numericId = _resolveNumericId(map);
    final itemKey =
        numericId != null ? '${sumber}_$numericId' : '${sumber}_$title';

    return KontenModel(
      rawMap: Map<String, dynamic>.from(map),
      numericId: numericId,
      sumber: sumber,
      itemKey: itemKey,
      title: title,
      description: description,
      penulis: penulis,
      jenisEdukasi: jenisEdukasi,
      mediaUrl: mediaUrl,
      tipeMedia: tipeMedia,
      releaseDate: _extractDate(map),
    );
  }

  bool get isVideo =>
      tipeMedia.toLowerCase().contains('video') ||
      mediaUrl.contains('youtube.com') ||
      mediaUrl.contains('youtu.be');

  String? get thumbnailUrl =>
      isVideo ? KontenValidator.getYoutubeThumbnail(mediaUrl) : mediaUrl;

  bool matchesQuery(String query) {
    if (query.isEmpty) return true;
    final q = query.toLowerCase();
    return title.toLowerCase().contains(q) ||
        description.toLowerCase().contains(q) ||
        penulis.toLowerCase().contains(q) ||
        jenisEdukasi.toLowerCase().contains(q);
  }

  static String _resolveSumber(Map<String, dynamic> map, String penulis) {
    final sumberRaw =
        (map['sumber_konten'] ?? map['sumber'])?.toString().toLowerCase() ?? '';
    if (sumberRaw.isNotEmpty) {
      return sumberRaw.contains('user') ? 'user' : 'edukasi';
    }
    if (map['id_edukasi'] != null) return 'edukasi';
    if (map['id_konten'] != null || map['id_user'] != null) return 'user';
    final penulisLower = penulis.toLowerCase();
    if (penulisLower.isNotEmpty && !penulisLower.contains('admin')) {
      return 'user';
    }
    return 'edukasi';
  }

  static int? _resolveNumericId(Map<String, dynamic> map) {
    final raw = map['id_edukasi'] ?? map['id_konten'] ?? map['id'];
    if (raw == null) return null;
    return int.tryParse(raw.toString());
  }

  static DateTime? _extractDate(Map<String, dynamic> map) {
    const dateKeys = [
      'created_at',
      'tanggal_upload',
      'tgl_upload',
      'tanggal',
      'published_at',
      'date',
      'updated_at',
    ];

    for (final key in dateKeys) {
      final raw = map[key]?.toString().trim();
      if (raw == null || raw.isEmpty || raw == 'null') continue;

      final parsedIso = DateTime.tryParse(raw);
      if (parsedIso != null) return parsedIso.toLocal();

      final normalized = raw.split(' ').first;
      final parts = normalized.contains('/')
          ? normalized.split('/')
          : normalized.split('-');
      if (parts.length == 3) {
        final p0 = int.tryParse(parts[0]);
        final p1 = int.tryParse(parts[1]);
        final p2 = int.tryParse(parts[2]);
        if (p0 != null && p1 != null && p2 != null) {
          if (parts[0].length == 4) {
            return DateTime(p0, p1, p2);
          } else if (parts[2].length == 4) {
            return DateTime(p2, p1, p0);
          }
        }
      }
    }
    return null;
  }
}

class KomentarKontenModel {
  final String idKomentar;
  final String author;
  final String comment;

  const KomentarKontenModel({
    required this.idKomentar,
    required this.author,
    required this.comment,
  });

  factory KomentarKontenModel.fromMap(Map<String, dynamic> map) {
    final authorRaw = map['author']?.toString().trim() ?? '';
    return KomentarKontenModel(
      idKomentar: map['id_komentar']?.toString() ?? '0',
      author: authorRaw.isNotEmpty ? authorRaw : 'Pengguna',
      comment: map['comment']?.toString() ?? '',
    );
  }

  String get initial =>
      author.isNotEmpty ? author.substring(0, 1).toUpperCase() : 'U';
}