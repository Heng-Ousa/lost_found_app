import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/constants/app_dimensions.dart';

bool get isCupertinoPlatform =>
    defaultTargetPlatform == TargetPlatform.iOS ||
    defaultTargetPlatform == TargetPlatform.macOS;

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;

    final child = isLoading
        ? (isCupertinoPlatform
            ? const CupertinoActivityIndicator(color: Colors.white)
            : const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              ))
        : Text(label);

    return SizedBox(
      width: double.infinity,
      height: AppDimensions.buttonHeight,
      child: isCupertinoPlatform
          ? CupertinoButton.filled(
              onPressed: enabled ? onPressed : null,
              child: child,
            )
          : FilledButton(onPressed: enabled ? onPressed : null, child: child),
    );
  }
}
