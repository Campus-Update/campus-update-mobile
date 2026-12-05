import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/profile_providers.dart';

/// Lets the user pick a photo from the gallery and uploads it as their
/// profile photo, telling them how it went.
Future<void> pickAndUploadProfilePhoto(
  BuildContext context,
  WidgetRef ref,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final XFile? image;
  try {
    image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Could not open your photos.')),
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
