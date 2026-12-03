import 'package:flutter/material.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    required this.radius,
    this.photoUrl,
    this.fallbackText = '',
    super.key,
  });

  final double radius;
  final String? photoUrl;
  final String fallbackText;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final initial = fallbackText.trim();
    Widget fallback() => Center(
      child: initial.isEmpty
          ? Icon(Icons.person_outline, color: colors.primary, size: radius)
          : Text(
              initial.substring(0, 1).toUpperCase(),
              style: TextStyle(
                color: colors.primary,
                fontSize: radius,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
    final url = photoUrl?.trim();
    return CircleAvatar(
      radius: radius,
      backgroundColor: colors.surfaceContainerHigh,
      child: url == null || url.isEmpty
          ? fallback()
          : ClipOval(
              child: Image.network(
                url,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback(),
              ),
            ),
    );
  }
}
