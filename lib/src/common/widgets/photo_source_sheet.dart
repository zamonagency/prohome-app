import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/settings_controller.dart';
import '../../app/theme.dart';

/// Opens photo source picker (Camera or Gallery) via standard Apple CupertinoActionSheet
Future<ImageSource?> pushPhotoSourcePicker(
  BuildContext context, {
  String? title,
}) {
  final s = stringsOf(context);
  return showCupertinoModalPopup<ImageSource>(
    context: context,
    builder: (ctx) => CupertinoActionSheet(
      title: Text(
        title ?? s('support.pick_source'),
        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
      ),
      actions: [
        CupertinoActionSheetAction(
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(ctx).pop(ImageSource.camera);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                CupertinoIcons.camera_fill,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 10),
              Text(
                s('photo.camera'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        CupertinoActionSheetAction(
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(ctx).pop(ImageSource.gallery);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                CupertinoIcons.photo_on_rectangle,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 10),
              Text(
                s('photo.gallery'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ],
      cancelButton: CupertinoActionSheetAction(
        isDestructiveAction: true,
        onPressed: () => Navigator.of(ctx).pop(),
        child: Text(
          s('common.cancel'),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    ),
  );
}
