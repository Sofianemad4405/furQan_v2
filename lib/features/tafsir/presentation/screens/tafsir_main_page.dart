import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/tafsir/presentation/screens/tafsir_surah_selection_sheet.dart';
import 'package:gap/gap.dart';
import '../cubit/tafsir_cubit.dart';
import '../cubit/tafsir_state.dart';

class TafsirMainPage extends StatefulWidget {
  const TafsirMainPage({super.key});

  @override
  State<TafsirMainPage> createState() => _TafsirMainPageState();
}

class _TafsirMainPageState extends State<TafsirMainPage> {
  @override
  void initState() {
    super.initState();
    context.read<TafsirCubit>().loadCollections();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          color: Colors.white,
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'tafsir_title'.tr(),
          style: const TextStyle(fontFamily: "IBM Plex Sans Arabic"),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: BlocConsumer<TafsirCubit, TafsirState>(
        listener: (context, state) {
          if (state is TafsirSurahsLoaded) {
            _showSurahSelection(context, state);
          }
        },
        builder: (context, state) {
          if (state is TafsirLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF059669)),
            );
          } else if (state is TafsirCollectionsLoaded) {
            return _buildCollectionsList(context, state.collections, isDark);
          } else if (state is TafsirSurahsLoaded) {
            return _buildCollectionsList(context, [
              state.selectedCollection,
            ], isDark);
          } else if (state is TafsirError) {
            return Center(child: Text(state.message));
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _showSurahSelection(BuildContext context, TafsirSurahsLoaded state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => TafsirSurahSelectionSheet(
        collection: state.selectedCollection,
        groupedSurahs: state.groupedSurahs,
      ),
    ).then((_) {
      // Logic to handle when sheet is dismissed
    });
  }

  Widget _buildCollectionsList(
    BuildContext context,
    List collections,
    bool isDark,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: collections.length,
      itemBuilder: (context, index) {
        final collection = collections[index];
        return GestureDetector(
          onTap: () => context.read<TafsirCubit>().selectCollection(collection),
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF0F172A).withValues(alpha: 0.6)
                  : Colors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.1)
                    : Colors.white,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFF059669).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.library_books_rounded,
                    color: Color(0xFF059669),
                    size: 30,
                  ),
                ),
                const Gap(20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (collection.name as String).tr(),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      const Gap(4),
                      Text(
                        'tafsir_select_collection'.tr(),
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white54 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.24)
                      : Colors.black.withValues(alpha: 0.24),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
