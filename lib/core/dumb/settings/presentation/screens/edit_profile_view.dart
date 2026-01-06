import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/dumb/settings/presentation/cubit/cubit/user_settings_cubit.dart'
    as user_settings;
import 'package:furqan/core/dumb/settings/presentation/widgets/text_field.dart';
import 'package:furqan/core/dumb/settings/presentation/widgets/edit_stat.dart';
import 'package:furqan/core/dumb/settings/presentation/widgets/avatar_upload.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileView extends StatefulWidget {
  const EditProfileView({
    super.key,
    required this.isDark,
    required this.textColor,
    required this.subTextColor,
    required this.cardColor,
    required this.borderColor,
    required this.onCancel,
    required this.onSave,
    required this.userPhoto,
    required this.userName,
    required this.userEmail,
    required this.userBio,
    required this.streak,
    required this.hasanat,
    required this.surahs,
  });

  final bool isDark;
  final Color textColor;
  final Color subTextColor;
  final Color cardColor;
  final Color borderColor;
  final VoidCallback onCancel;
  final VoidCallback onSave;
  final String? userPhoto;
  final String? userName;
  final String? userEmail;
  final String? userBio;
  final int streak;
  final int hasanat;
  final int surahs;

  @override
  State<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<EditProfileView>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _isLoading = false;
  String? _profileImagePath;
  String? _originalProfileImage; // Track original image for cancel

  @override
  void initState() {
    super.initState();

    // Initialize text controllers with widget values
    _nameController = TextEditingController(text: widget.userName ?? '');
    _emailController = TextEditingController(text: widget.userEmail ?? '');

    // Store original profile image
    _originalProfileImage = widget.userPhoto;

    // Initialize animation controller
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // Start animation
    _animationController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        // Just update the path to show preview, don't upload yet
        _profileImagePath = image.path;
      });
    }
  }

  Future<void> _uploadProfileImage() async {
    if (_profileImagePath == null) return;

    setState(() => _isLoading = true);

    try {
      // Upload avatar using the SettingsCubit
      await context.read<user_settings.SettingsCubit>().uploadAvatar(
        filePath: _profileImagePath!,
      );

      // Also update local prefs for immediate UI refresh
      final loadedSettings = context.read<user_settings.SettingsCubit>().state;
      final newPhotoUrl = loadedSettings.profile?.profileImage;
      if (newPhotoUrl != null) {
        sl<Prefs>().savePhoto(newPhotoUrl);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Text(
                  'success_updated'.tr(),
                  style: TextStyle(
                    fontFamily: context.locale.languageCode == 'ar'
                        ? 'IBM Plex Sans Arabic'
                        : null,
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('common_error'.tr() + ': $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        // Upload profile image first if changed
        if (_profileImagePath != null) {
          await _uploadProfileImage();
        }

        // TODO: Implement updateProfile in SettingsCubit
        // Then update profile info
        // await context.read<SettingsCubit>().updateProfile(
        //   name: _nameController.text,
        //   email: _emailController.text,
        // );

        // Refresh user progress to get updated data
        // await context.read<SettingsCubit>().refresh();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  const SizedBox(width: 12),
                  Text(
                    'success_updated'.tr(),
                    style: TextStyle(
                      fontFamily: context.locale.languageCode == 'ar'
                          ? 'IBM Plex Sans Arabic'
                          : null,
                    ),
                  ),
                ],
              ),
              backgroundColor: const Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );

          widget.onSave(); // Call the widget's onSave callback
          Navigator.pop(context, true); // Return true to indicate update
        }
      } catch (e) {
        if (mounted) {
          log(e.toString());
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('common_error'.tr() + ': $e')));
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  void _handleCancel() {
    // Restore original profile image if user cancels
    if (_profileImagePath != null &&
        _profileImagePath != _originalProfileImage) {
      setState(() {
        _profileImagePath = _originalProfileImage;
      });
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: _isLoading ? null : _handleCancel,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: widget.borderColor),
                          ),
                          child: Icon(
                            Icons.arrow_back,
                            color: widget.textColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        "profile_edit_profile".tr(),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                          color: widget.textColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Avatar Edit with loading indicator
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      AvatarUpload(
                        imageUrl: _profileImagePath ?? widget.userPhoto,
                        userName: widget.userName,
                        onImageSelected: _pickImage,
                      ),
                      if (_isLoading)
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black.withValues(alpha: 0.5),
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Fields with controllers
                  FTextField(
                    label: "profile_name".tr(),
                    initialValue: _nameController.text,
                    isDark: widget.isDark,
                    borderColor: widget.borderColor,
                    textColor: widget.textColor,
                    subTextColor: widget.subTextColor,
                    cardColor: widget.cardColor,
                    onChanged: (value) => _nameController.text = value,
                  ),
                  const SizedBox(height: 16),
                  FTextField(
                    label: "profile_email".tr(),
                    initialValue: _emailController.text,
                    isDark: widget.isDark,
                    borderColor: widget.borderColor,
                    textColor: widget.textColor,
                    subTextColor: widget.subTextColor,
                    cardColor: widget.cardColor,
                    enabled: false, // Email is disabled
                    onChanged: (value) {}, // No-op since disabled
                  ),
                  const SizedBox(height: 32),

                  // Stats Row in Edit
                  Row(
                    children: [
                      Expanded(
                        child: EditStat(
                          icon: Icons.star_rounded,
                          value: localizeNumber(widget.hasanat, context),
                          label: "stats_hasanat".tr(),
                          color: Colors.amber,
                          isDark: widget.isDark,
                          bgColor: widget.cardColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: EditStat(
                          icon: Icons.local_fire_department_rounded,
                          value: localizeNumber(widget.streak, context),
                          label: "home_your_streak".tr(),
                          color: Colors.orange,
                          isDark: widget.isDark,
                          bgColor: widget.cardColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: EditStat(
                          icon: Icons.menu_book_rounded,
                          value: localizeNumber(widget.surahs, context),
                          label: "stats_surahs".tr(),
                          color: Colors.blue,
                          isDark: widget.isDark,
                          bgColor: widget.cardColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),

                  // Actions with loading states
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _isLoading ? null : _handleCancel,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(color: widget.borderColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            "common_cancel".tr(),
                            style: TextStyle(
                              color: widget.subTextColor,
                              fontFamily: isArabic
                                  ? 'IBM Plex Sans Arabic'
                                  : null,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _saveProfile,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: const Color(0xFF10B981),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Text(
                                  "common_save".tr(),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontFamily: isArabic
                                        ? 'IBM Plex Sans Arabic'
                                        : null,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
