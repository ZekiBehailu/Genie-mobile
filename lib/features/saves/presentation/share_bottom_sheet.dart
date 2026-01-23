/// Share Bottom Sheet
///
/// Displays sharing options in a modal bottom sheet:
/// - Copy link
/// - WhatsApp
/// - Email
///
/// Implements the exact Figma design with:
/// - Drag handle at top
/// - Rounded top corners (16px)
/// - Dimmed background overlay
/// - Light gray background for content area (#F8F7FC)
/// - Separators between options
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:genie_mobile/ui/widgets/toast_message.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Show the share bottom sheet
Future<void> showShareBottomSheet(
  BuildContext context, {
  String? shareLink,
  String? title,
}) async {
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.4),
    builder: (_) => ShareBottomSheet(
      shareLink: shareLink,
      title: title,
    ),
  );
}

class ShareBottomSheet extends StatelessWidget {
  const ShareBottomSheet({
    super.key,
    this.shareLink,
    this.title,
  });
  final String? shareLink;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 242,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 6),

            // Drag handle
            Center(
              child: Container(
                width: 32,
                height: 6,
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      width: 3,
                      color: Color.fromRGBO(18, 18, 18, 0.2),
                    ),
                  ),
                  borderRadius: BorderRadius.all(Radius.circular(3)),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Content area with light gray background
            Container(
              width: 343,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.fromLTRB(12, 12, 11, 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F7FC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Copy link option
                  _buildShareOption(
                    icon: Icons.link,
                    text: 'Copy link',
                    onTap: () async {
                      HapticFeedback.lightImpact();
                      if (shareLink != null && shareLink!.isNotEmpty) {
                        // Construct full share URL
                        final fullUrl = 'https://heygenie.com/share/$shareLink';
                        await Clipboard.setData(ClipboardData(text: fullUrl));
                        if (context.mounted) {
                          Navigator.of(context).pop();
                          ToastMessage.showSuccess(
                            context,
                            message: 'Link copied to clipboard',
                          );
                        }
                      } else {
                        if (context.mounted) {
                          Navigator.of(context).pop();
                          ToastMessage.showWarning(
                            context,
                            message: 'Share link not available',
                          );
                        }
                      }
                    },
                  ),

                  // Divider
                  const SizedBox(
                    width: 321,
                    height: 0.5,
                    child: ColoredBox(
                      color: Color.fromRGBO(18, 18, 18, 0.1),
                    ),
                  ),

                  // WhatsApp option
                  _buildShareOption(
                    icon: Icons.chat_bubble_outline,
                    text: 'WhatsApp',
                    onTap: () async {
                      HapticFeedback.lightImpact();
                      if (shareLink != null && shareLink!.isNotEmpty) {
                        final fullUrl = 'https://heygenie.com/share/$shareLink';
                        final shareText = title != null
                            ? 'Check out "$title" on Genie: $fullUrl'
                            : 'Check this out on Genie: $fullUrl';
                        final whatsappUrl = Uri.parse(
                          'https://wa.me/?text=${Uri.encodeComponent(shareText)}',
                        );
                        if (await canLaunchUrl(whatsappUrl)) {
                          await launchUrl(
                            whatsappUrl,
                            mode: LaunchMode.externalApplication,
                          );
                          if (context.mounted) {
                            Navigator.of(context).pop();
                          }
                        } else {
                          if (context.mounted) {
                            Navigator.of(context).pop();
                            ToastMessage.showError(
                              context,
                              message: 'Could not open WhatsApp',
                            );
                          }
                        }
                      } else {
                        if (context.mounted) {
                          Navigator.of(context).pop();
                          ToastMessage.showWarning(
                            context,
                            message: 'Share link not available',
                          );
                        }
                      }
                    },
                  ),

                  // Divider
                  const SizedBox(
                    width: 321,
                    height: 0.5,
                    child: ColoredBox(
                      color: Color.fromRGBO(18, 18, 18, 0.1),
                    ),
                  ),

                  // Email option
                  _buildShareOption(
                    icon: Icons.mail_outline,
                    text: 'Email',
                    onTap: () async {
                      HapticFeedback.lightImpact();
                      if (shareLink != null && shareLink!.isNotEmpty) {
                        final fullUrl = 'https://heygenie.com/share/$shareLink';
                        final subject = title != null
                            ? 'Check out "$title" on Genie'
                            : 'Check this out on Genie';
                        final body = title != null
                            ? 'Check out "$title" on Genie: $fullUrl'
                            : 'Check this out on Genie: $fullUrl';
                        final emailUrl = Uri.parse(
                          'mailto:?subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}',
                        );
                        if (await canLaunchUrl(emailUrl)) {
                          await launchUrl(emailUrl);
                          if (context.mounted) {
                            Navigator.of(context).pop();
                          }
                        } else {
                          // Fallback to share_plus
                          await SharePlus.instance.share(
                            ShareParams(
                              text: body,
                              subject: subject,
                            ),
                          );
                          if (context.mounted) {
                            Navigator.of(context).pop();
                          }
                        }
                      } else {
                        if (context.mounted) {
                          Navigator.of(context).pop();
                          ToastMessage.showWarning(
                            context,
                            message: 'Share link not available',
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            ),

            // Bottom padding for home indicator
            SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
          ],
        ),
      ),
    );
  }

  Widget _buildShareOption({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 321,
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: const Color(0xFF121212),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  height: 24 / 16, // line-height: 24px
                  color: Color(0xFF000000),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
