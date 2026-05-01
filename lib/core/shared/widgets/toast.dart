/// All common bot toast widgets here..
import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'gap.dart';

/// Show this toast when any kind of error occurs
///
/// icon is optional, if not provided, default errorIcon will be used
void Function() errorToast(
  String title, [
  String? message,
  Duration? duration,
  bool dissmissable = true,
]) {
  return BotToast.showCustomNotification(
    duration: duration ?? const Duration(seconds: kDebugMode ? 15 : 5),
    enableSlideOff: dissmissable,
    toastBuilder:
        (cancelFunc) => Container(
          // height: 64,
          decoration: BoxDecoration(
            color: const Color(0xFFFFD8CB),
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 21, vertical: 10),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              // icon ?? const SizedBox(),
              const Gap(12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    (message == null)
                        ? const SizedBox()
                        : Text(
                          message,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                  ],
                ),
              ),
            ],
          ),
        ),
  );
}

/// Show this toast when any kind of success occurs
///
/// icon is optional, if not provided, default successIcon will be used
successToast(
  String? title,
  String? message, {
  Widget? icon,
  Duration? duration,
}) {
  if (title == null) return;
  return BotToast.showCustomNotification(
    duration: duration ?? const Duration(seconds: 2),
    toastBuilder:
        (cancelFunc) => Container(
          // height: 70,
          decoration: BoxDecoration(
            color: const Color(0xFFDAF2E1),
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 21, vertical: 10),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              icon ?? const SizedBox(),
              const Gap(12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                    ),
                    message != null
                        ? Text(
                          message,
                          style: const TextStyle(fontWeight: FontWeight.w400),
                        )
                        : const SizedBox(),
                  ],
                ),
              ),
            ],
          ),
        ),
  );
}

void Function() plainToast(String title, [Widget? icon]) {
  return BotToast.showCustomNotification(
    toastBuilder:
        (cancelFunc) => Container(
          // height: 70,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                offset: const Offset(0, 4),
                color: const Color(0xFF000000).withOpacity(0.25),
                blurRadius: 4,
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 21, vertical: 12),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              // icon ?? Assets.icons.checkIcon.svg(width: 18, height: 18),
              const Gap(12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
  );
}
