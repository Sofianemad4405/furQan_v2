import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/ui/snackbar_helper.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/azkar_duaas/domain/repositories/azkar_interaction_repository.dart';
import 'package:furqan/features/azkar_duaas/presentation/widgets/azkar_theme.dart';

class AddDuaScreen extends StatefulWidget {
  const AddDuaScreen({super.key});

  @override
  State<AddDuaScreen> createState() => _AddDuaScreenState();
}

class _AddDuaScreenState extends State<AddDuaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _arabicController = TextEditingController();
  final _translationController = TextEditingController();
  final _repeatController = TextEditingController(text: '1');
  bool _isSaving = false;

  @override
  void dispose() {
    _arabicController.dispose();
    _translationController.dispose();
    _repeatController.dispose();
    super.dispose();
  }

  Future<void> _saveDua() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final arabicText = _arabicController.text.trim();
    final translation = _translationController.text.trim();
    final repeatCount = int.tryParse(_repeatController.text) ?? 1;

    try {
      await context.read<AzkarInteractionRepository>().addDua(
        arabicText,
        translation,
        repeatCount,
      );

      if (mounted) {
        SnackBarHelper.showSnackBarOnce(context, 'azkar_dua_added'.tr());
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        SnackBarHelper.showSnackBarOnce(
          context,
          'azkar_error_saving_dua'.tr(),
          backgroundColor: Colors.redAccent,
        );
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = Responsive(context);

    return Scaffold(
      backgroundColor: isDark ? FurqanColors.night : Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: EdgeInsets.all(responsive.sp(8)),
          child: AppBackButton(
            contained: true,
            onPressed: () => Navigator.pop(context),
            containerBorderRadius: responsive.radius(12),
          ),
        ),
        title: Text(
          'azkar_add_new_dua'.tr(),
          style: AzkarTheme.mainFont.copyWith(
            fontSize: responsive.fontSize(18),
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(responsive.sp(20)),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabel('azkar_arabic_text'.tr(), true, responsive),
                _buildTextField(
                  controller: _arabicController,
                  hintText: '...',
                  isDark: isDark,
                  responsive: responsive,
                  maxLines: 4,
                  textDirection: ui.TextDirection.rtl,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'azkar_required_field'.tr();
                    }
                    return null;
                  },
                ),
                SizedBox(height: responsive.sp(20)),

                _buildLabel('azkar_translation'.tr(), false, responsive),
                _buildTextField(
                  controller: _translationController,
                  hintText: 'azkar_translation_hint'.tr(),
                  isDark: isDark,
                  responsive: responsive,
                  maxLines: 3,
                ),
                SizedBox(height: responsive.sp(20)),

                _buildLabel('azkar_repeat_target'.tr(), true, responsive),
                _buildTextField(
                  controller: _repeatController,
                  hintText: '1',
                  isDark: isDark,
                  responsive: responsive,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'azkar_required_field'.tr();
                    }
                    final count = int.tryParse(value);
                    if (count == null || count < 1) {
                      return 'azkar_invalid_number'.tr();
                    }
                    return null;
                  },
                ),
                SizedBox(height: responsive.sp(40)),

                SizedBox(
                  width: double.infinity,
                  height: responsive.sp(56),
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveDua,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AzkarTheme.emerald,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AzkarTheme.emerald.withValues(
                        alpha: 0.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          responsive.radius(16),
                        ),
                      ),
                      elevation: 0,
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'common_save'.tr(),
                            style: TextStyle(
                              fontSize: responsive.fontSize(16),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text, bool isRequired, Responsive responsive) {
    return Padding(
      padding: EdgeInsets.only(bottom: responsive.sp(8)),
      child: RichText(
        text: TextSpan(
          text: text,
          style: AzkarTheme.mainFont.copyWith(
            fontSize: responsive.fontSize(14),
            fontWeight: FontWeight.w600,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white70
                : Colors.black87,
          ),
          children: [
            if (isRequired)
              const TextSpan(
                text: ' *',
                style: TextStyle(color: Colors.redAccent),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required bool isDark,
    required Responsive responsive,
    int maxLines = 1,
    TextInputType? keyboardType,
    ui.TextDirection? textDirection,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      textDirection: textDirection,
      validator: validator,
      style: TextStyle(
        fontSize: responsive.fontSize(16),
        color: isDark ? Colors.white : Colors.black87,
        fontFamily: textDirection == ui.TextDirection.rtl
            ? 'Uthmanic'
            : FurqanType.arabicFamily,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          color: isDark ? Colors.white30 : Colors.black38,
          fontSize: responsive.fontSize(14),
        ),
        filled: true,
        fillColor: isDark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.black.withValues(alpha: 0.02),
        contentPadding: EdgeInsets.all(responsive.sp(16)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(responsive.radius(16)),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(responsive.radius(16)),
          borderSide: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: 0.05),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(responsive.radius(16)),
          borderSide: const BorderSide(color: AzkarTheme.emerald, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(responsive.radius(16)),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
      ),
    );
  }
}
