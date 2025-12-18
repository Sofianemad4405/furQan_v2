import 'package:flutter/material.dart';

class UserImg extends StatelessWidget {
  const UserImg({super.key, required this.userName, required this.context});
  final String? userName;
  final BuildContext context;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(
        color: Color(0xff00B377),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          (userName != null && userName!.isNotEmpty)
              ? userName!.substring(0, 1).toUpperCase()
              : 'U',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}
