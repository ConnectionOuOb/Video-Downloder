import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

void showResult(BuildContext context, String title, String content) {
  showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('ok'.tr()),
          ),
        ],
      );
    },
  );
}
