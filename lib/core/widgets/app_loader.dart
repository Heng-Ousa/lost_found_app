import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'app_button.dart';

class AppLoader extends StatelessWidget {
  const AppLoader({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: isCupertinoPlatform
            ? const CupertinoActivityIndicator(radius: 14)
            : const CircularProgressIndicator(),
      );
}
