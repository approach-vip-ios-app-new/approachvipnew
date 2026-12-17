import 'package:image_cropper/image_cropper.dart';

import '../theme/app_colors.dart';

/// Crops a picked profile photo to a 1:1 square before upload.
Future<String?> cropProfilePhoto(String sourcePath) async {
  final cropped = await ImageCropper().cropImage(
    sourcePath: sourcePath,
    aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
    maxWidth: 1080,
    maxHeight: 1080,
    compressQuality: 85,
    uiSettings: [
      AndroidUiSettings(
        toolbarTitle: 'Crop photo',
        toolbarColor: AppColors.ink,
        toolbarWidgetColor: AppColors.white,
        activeControlsWidgetColor: AppColors.green,
        lockAspectRatio: true,
      ),
      IOSUiSettings(
        title: 'Crop photo',
        aspectRatioLockEnabled: true,
        resetAspectRatioEnabled: false,
      ),
    ],
  );
  return cropped?.path;
}
