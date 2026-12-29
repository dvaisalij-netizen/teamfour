import 'package:flutter/material.dart';

Widget buildLocalImageWidget(String path, {BoxFit fit = BoxFit.cover}) {
  return Image.network(
    path,
    fit: fit,
    errorBuilder: (context, error, stack) => const SizedBox.shrink(),
  );
}
