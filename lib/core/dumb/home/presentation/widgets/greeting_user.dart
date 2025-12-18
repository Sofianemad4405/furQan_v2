import 'package:flutter/material.dart';

class GreetingUser extends StatefulWidget {
  const GreetingUser({
    super.key,
    this.userName,
    required this.userPhoto,
    required this.textColor,
    required this.subTextColor,
  });
  final String? userName;
  final String? userPhoto;
  final Color? textColor;
  final Color? subTextColor;

  @override
  State<GreetingUser> createState() => _GreetingUserState();
}

class _GreetingUserState extends State<GreetingUser> {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Assalamu Alaikum, ${widget.userName}",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: widget.textColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "May your day be filled with peace",
              style: TextStyle(fontSize: 12, color: widget.subTextColor),
            ),
          ],
        ),
        Container(
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF10B981), width: 2),
          ),
          child: (widget.userPhoto == null || widget.userPhoto!.isEmpty)
              ? _buildHolderImg(widget.userName, context)
              : _buildUserRealImg(widget.userPhoto),
        ),
      ],
    );
  }

  Widget _buildHolderImg(String? userName, BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(
        color: Color(0xff00B377),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          (userName != null && userName.isNotEmpty)
              ? userName.substring(0, 1).toUpperCase()
              : 'U',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildUserRealImg(String? userPhoto) {
    return CircleAvatar(radius: 20, backgroundImage: NetworkImage(userPhoto!));
  }
}
