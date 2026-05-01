import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';


/// This is the overlay used for showing the loading animation
final loadingOverlay = OverlayEntry(
  maintainState: true,
  builder: (context) => Center(
    child: LoadingAnimationWidget.hexagonDots(
      color:const Color.fromARGB(255, 77, 75, 75),
      size: 100,
    ),
  ),
);

/// This is the provider to store the loading state of any screen.
///
/// Update it accordingly to show the loading animation.
final isLoadingProvider = StateProvider<bool>((ref) {
  return false;
});

// startLoading(WidgetRef ref) {
//   if (ref.read(isLoadingProvider)) return; // Checking for isLoading
//   ref.read(isLoadingProvider.notifier).update((state) => true); // Start loading
// }

// stopLoading(WidgetRef ref) {
//   ref.read(isLoadingProvider.notifier).update((state) => false); // Stop loading
// }

/// Just call this function in the build method of the screen.
///
/// This will show a loader when required.
// void loadingListener(BuildContext context, WidgetRef ref,
//     [OverlayEntry? overlayEntry]) {
//   final overlay = Overlay.of(context);
//   // if (overlay == null) {
//   //   return;
//   // }
//   if (overlayEntry?.mounted == true) {
//     print(
//         "====== OVERLAY_IS_MOUNTED $context ===================================================");
//   }
//   ref.listen<bool>(isLoadingProvider, (previous, next) async {
//     if (next) {
//       await EasyLoading.show(
//         indicator: LoadingAnimationWidget.hexagonDots(
//           color: ColorName.primary,
//           size: 100,
//         ),
//       );
//     } else {
//       await EasyLoading.dismiss();
//     }
//   });
// }

Future<void> startLoading([WidgetRef? ref]) async {
  EasyLoading.instance.loadingStyle = EasyLoadingStyle.light;
  EasyLoading.instance.backgroundColor = Colors.white;
  EasyLoading.instance.indicatorSize = 40;
  await EasyLoading.show(
    indicator: SizedBox(
      width: 50,
      child: LoadingAnimationWidget.hexagonDots(
        color: Colors.white,
        size: 50,
      ),
    ),
  );
}

Future<void> stopLoading([WidgetRef? ref]) async {
  EasyLoading.removeAllCallbacks();
  await EasyLoading.dismiss();
}

bool get isLoading => EasyLoading.isShow;
// bool get isLoadingCopy => EasyLoading.removeAllCallbacks();

