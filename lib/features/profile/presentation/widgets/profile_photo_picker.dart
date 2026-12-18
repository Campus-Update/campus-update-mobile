import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/profile_providers.dart';

/// Asks whether to take a photo or choose one from the library, then
/// uploads it as the user's profile photo, telling them how it went.
Future<void> pickAndUploadProfilePhoto(
  BuildContext context,
  WidgetRef ref,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    backgroundColor: Colors.white,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const PhotoSourceSheet(),
  );
  if (source == null) return;

  final XFile? image;
  try {
    image = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
  } catch (_) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          source == ImageSource.camera
              ? 'Could not open the camera.'
              : 'Could not open your photos.',
        ),
      ),
    );
    return;
  }
  if (image == null) return;

  messenger.showSnackBar(const SnackBar(content: Text('Uploading photo…')));
  try {
    await ref.read(userProfileProvider.notifier).uploadPhoto(image.path);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Profile photo updated.')));
  } on ApiException catch (e) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            e.isValidation || e.isNetworkError
                ? e.message
                : 'Could not upload your photo. Please try again.',
          ),
        ),
      );
  }
}

/// Bottom sheet that asks where the new profile photo should come from.
/// Pops with the chosen [ImageSource], or null when dismissed.
class PhotoSourceSheet extends StatelessWidget {
  const PhotoSourceSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget option(IconData icon, String label, ImageSource source) => ListTile(
      leading: Icon(icon, color: AppColors.graphite),
      title: Text(
        label,
        style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.graphite),
      ),
      onTap: () => Navigator.of(context).pop(source),
    );

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Text('Profile photo', style: theme.textTheme.titleMedium),
          ),
          option(Icons.photo_camera_outlined, 'Take photo', ImageSource.camera),
          option(
            Icons.photo_library_outlined,
            'Choose from library',
            ImageSource.gallery,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
