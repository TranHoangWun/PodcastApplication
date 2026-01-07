import 'package:flutter/material.dart';

Widget networkOrLogo(String? url, {BoxFit fit = BoxFit.cover}) {
  if (url == null || url.isEmpty) {
    return Image.asset('assets/images/logo.png', fit: fit);
  }
  return Image.network(
    url,
    fit: fit,
    errorBuilder: (_, __, ___) =>
        Image.asset('assets/images/logo.png', fit: fit),
  );
}
