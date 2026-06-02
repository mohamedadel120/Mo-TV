import 'package:flutter/material.dart';

class PlatformItem {
  final String name;
  final int companyId;
  final String logoUrl;
  final Color? blendColor;

  const PlatformItem({
    required this.name,
    required this.companyId,
    required this.logoUrl,
    this.blendColor,
  });
}
