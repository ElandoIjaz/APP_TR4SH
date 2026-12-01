import 'package:flutter/material.dart';
import 'package:test23/core/app_colors.dart';
import 'package:test23/data/api_service.dart';
import 'package:test23/data/user_account_data.dart';
import 'package:test23/data/models/konten_model.dart';
import 'package:test23/widgets/konten/youtube_player_section.dart';
import 'package:test23/widgets/umum/auth_required_modal.dart';

class ModalDetailKonten {
  static void show(
    BuildContext context, {
    required KontenModel konten,
    required bool Function(KontenModel) isSavedGetter,
    required Future<void> Function(
      KontenModel, {
      VoidCallback? onStateChanged,
    }) onToggleBookmark,
    required void Function(String itemKey, String kontenId) onCommentPosted,
  }) {
    final commentKontenId = (konten.numericId ?? 0).toString();
    final TextEditingController commentController = TextEditingController();
    Future<ApiResponse> commentsFuture =
        ApiService.fetchComments(commentKontenId);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (modalContext, setModalState) {
          final isSaved = isSavedGetter(konten);

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
            ),
            child: Container(
              height: MediaQuery.of(sheetContext).size.height * 0.9,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD8F4E4),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          konten.jenisEdukasi,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1B6B44),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          isSaved ? Icons.bookmark : Icons.bookmark_border,
                          color: AppColors.darkGreen,
                        ),
                        onPressed: () {
                          onToggleBookmark(
                            konten,
                            onStateChanged: () {
                              if (modalContext.mounted) {
                                setModalState(() {});
                              }
                            },
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: FutureBuilder<ApiResponse>(
                      future: commentsFuture,
                      builder: (context, snapshot) {
                        List<dynamic> commentsList = [];
                        final bool isLoading =
                            snapshot.connectionState == ConnectionState.waiting;

                        if (snapshot.hasData &&
                            snapshot.data!.success &&
                            snapshot.data!.data is List) {
                          commentsList = snapshot.data!.data as List;
                        }

                        return ListView(
                          physics: const ClampingScrollPhysics(),
                          children: [
                            Text(
                              konten.title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkGreen,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (konten.isVideo)
                              YoutubePlayerSection(mediaUrl: konten.mediaUrl)
                            else if (konten.mediaUrl.isNotEmpty &&
                                konten.mediaUrl.startsWith('http'))
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.network(
                                  konten.mediaUrl,
                                  height: 200,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    height: 170,
                                    color: AppColors.darkGreen,
                                    child: const Center(
                                      child: Icon(
                                        Icons.image_not_supported_rounded,
                                        color: Colors.white,
                                        size: 40,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            const SizedBox(height: 10),
                            Text(
                              'Oleh: ${konten.penulis}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF1E8850),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Deskripsi Konten:',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkGreen,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              konten.description,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF465A50),
                                height: 1.4,
                              ),
                            ),
                            const Divider(height: 30),
                            Text(
                              'Komentar & Diskusi (${commentsList.length})',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkGreen,
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (isLoading)
                              const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(20),
                                  child: CircularProgressIndicator(
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                              )
                            else if (commentsList.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 10),
                                child: Text(
                                  'Belum ada komentar. Jadilah yang pertama berkomentar!',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              )
                            else
                              Column(
                                children: commentsList.map((comm) {
                                  final model = KomentarKontenModel.fromMap(
                                    comm is Map
                                        ? Map<String, dynamic>.from(comm)
                                        : <String, dynamic>{},
                                  );
                                  return _buildCommentItem(context, model);
                                }).toList(),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (!UserAccountData.isLoggedIn)
                    _buildGuestCommentPrompt(context, sheetContext)
                  else
                    _buildCommentInput(
                      modalContext: modalContext,
                      controller: commentController,
                      onSend: () async {
                        final text = commentController.text.trim();
                        if (text.isEmpty) return;

                        final res = await ApiService.postComment(
                          commentKontenId,
                          text,
                        );
                        if (res.success) {
                          commentController.clear();
                          onCommentPosted(konten.itemKey, commentKontenId);
                          if (modalContext.mounted) {
                            setModalState(() {
                              commentsFuture =
                                  ApiService.fetchComments(commentKontenId);
                            });
                          }
                        } else if (modalContext.mounted) {
                          ScaffoldMessenger.of(modalContext).showSnackBar(
                            SnackBar(
                              content: Text(
                                res.message.isNotEmpty
                                    ? res.message
                                    : 'Gagal mengirim komentar',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    ).whenComplete(() {
      Future.delayed(const Duration(milliseconds: 500), () {
        commentController.dispose();
      });
    });
  }

  static Widget _buildGuestCommentPrompt(
    BuildContext rootContext,
    BuildContext sheetContext,
  ) {
    return InkWell(
      onTap: () {
        Navigator.pop(sheetContext);
        AuthRequiredModal.show(
          rootContext,
          title: 'Komentar Memerlukan Akun',
          message:
              'Silakan masuk atau daftar akun terlebih dahulu untuk menuliskan komentar pada konten edukasi ini.',
          icon: Icons.chat_bubble_outline_rounded,
        );
      },
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.bgScreen,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.lock_outline_rounded,
              size: 18,
              color: AppColors.textMuted,
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Masuk ke akun untuk menulis komentar...',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.login_rounded,
              color: AppColors.darkGreen,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildCommentInput({
    required BuildContext modalContext,
    required TextEditingController controller,
    required Future<void> Function() onSend,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.bgScreen,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'Tulis komentar Anda...',
                border: InputBorder.none,
                hintStyle: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.send_rounded,
              color: AppColors.darkGreen,
              size: 20,
            ),
            onPressed: onSend,
          ),
        ],
      ),
    );
  }

  static Widget _buildCommentItem(
    BuildContext context,
    KomentarKontenModel item,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: AppColors.mintSoft,
            child: Text(
              item.initial,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item.author,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => _showReportDialog(context, item.idKomentar),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          Icons.flag_outlined,
                          size: 13,
                          color: AppColors.textMuted.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  item.comment,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF465A50),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static void _showReportDialog(BuildContext context, String idKomentar) {
    const List<String> alasanList = [
      'Spam atau Promosi',
      'Bahasa Kasar / Menyinggung',
      'Informasi Palsu',
      'Lainnya',
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => Container(
        padding: const EdgeInsets.all(22),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Laporkan Komentar',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(sheetCtx),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Pilih alasan mengapa komentar ini dilaporkan:',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: 12),
            ...alasanList.map(
              (alasan) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  alasan,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF465A50),
                  ),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: AppColors.textMuted,
                ),
                onTap: () async {
                  Navigator.pop(sheetCtx);
                  final res = await ApiService.reportComment(
                    idKomentar,
                    alasan,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          res.message.isNotEmpty
                              ? res.message
                              : 'Laporan terkirim',
                        ),
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}