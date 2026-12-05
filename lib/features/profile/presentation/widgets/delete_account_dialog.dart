import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/links/website_links.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../shared/widgets/app_button.dart';

/// What to tell the user when the server would not delete their account.
///
/// The API refuses accounts it cannot delete on its own: admins (403) and
/// anyone who has published posts (409). Those need a person, so the message
/// points at the support email the website's delete page also gives.
String deleteAccountErrorMessage(Object error) {
  if (error is ApiException) {
    if (error.isForbidden || error.isConflict) {
      return 'This account can\'t be deleted from the app. Email '
          '${WebsiteLinks.supportEmail} from your account\'s email address '
          'and we\'ll delete it for you.';
    }
    if (error.isNetworkError) return error.message;
  }
  return 'Your account was not deleted. Please try again.';
}

/// Modal dialog confirming permanent deletion of the user's account and data.
class DeleteAccountDialog extends StatelessWidget {
  const DeleteAccountDialog({super.key});

  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (context) => const DeleteAccountDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      alignment: Alignment.bottomCenter,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 0,
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.fromLTRB(20, 0, 20, 36),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Concentric layered red warning badge
            Container(
              width: 120,
              height: 120,
              decoration: const BoxDecoration(
                color: AppColors.dangerSurface,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  width: 94,
                  height: 94,
                  decoration: const BoxDecoration(
                    color: AppColors.dangerBorder,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Container(
                      width: 66,
                      height: 66,
                      decoration: const BoxDecoration(
                        color: AppColors.alertRed,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(child: _WarningTriangleIcon()),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Delete Account?',
              style: TextStyle(
                fontFamily: AppFonts.family,
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.neutral900,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'Are you sure you want to delete your account? '
                'This action is permanent and cannot be undone. All your personal '
                'details, preferences, and saved articles will be deleted.',
                style: TextStyle(
                  fontFamily: AppFonts.family,
                  fontSize: 14,
                  height: 1.45,
                  color: AppColors.neutral600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Cancel',
                    variant: AppButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    label: 'Delete Account',
                    variant: AppButtonVariant.danger,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WarningTriangleIcon extends StatelessWidget {
  const _WarningTriangleIcon();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
      size: Size(26, 26),
      painter: _WarningTrianglePainter(),
    );
  }
}

class _WarningTrianglePainter extends CustomPainter {
  const _WarningTrianglePainter();

  static const _iconColor = AppColors.alertRed;
  static const _backgroundColor = Colors.white;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 29.0;
    canvas.save();
    canvas.scale(scale, scale);

    final bgPaint = Paint()
      ..color = _backgroundColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final redPaint = Paint()
      ..color = _iconColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Rounded equilateral-like triangle with smooth corners
    final triPath = Path()
      ..moveTo(10.5, 6.0)
      ..cubicTo(12.5, 2.0, 16.5, 2.0, 18.5, 6.0)
      ..lineTo(24.5, 17.5)
      ..cubicTo(28.0, 23.0, 25.5, 25.5, 21.5, 25.5)
      ..lineTo(7.5, 25.5)
      ..cubicTo(3.5, 25.5, 1.0, 23.0, 4.5, 17.5)
      ..close();

    canvas.drawPath(triPath, bgPaint);

    // Inner exclamation dot
    canvas.drawCircle(const Offset(14.5, 21.0), 1.4, redPaint);

    // Inner exclamation stem with rounded edges
    final stemRRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(13.3, 10.5, 2.4, 8.0),
      const Radius.circular(1.2),
    );
    canvas.drawRRect(stemRRect, redPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
