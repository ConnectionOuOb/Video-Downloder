import 'package:flutter/material.dart';

ButtonStyle buttonStyle() {
  return FilledButton.styleFrom(
    minimumSize: const Size(48, 48),
    padding: const EdgeInsets.all(16),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
  );
}
