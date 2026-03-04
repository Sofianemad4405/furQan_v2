import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/tafsir_book.dart';
import '../cubit/tafsir_books_cubit.dart';
import '../cubit/tafsir_books_state.dart';
import '../../data/data_sources/tafsir_remote_data_source.dart';
import '../../data/data_sources/tafsir_local_data_source.dart';
import '../../data/repositories/tafsir_repository_impl.dart';
import 'tafsir_surah_list_screen.dart';

class TafsirBooksScreen extends StatelessWidget {
  const TafsirBooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Read locale here, in build(), which CAN access InheritedWidgets.
    // We then capture it as a plain String so the BlocProvider.create
    // callback never needs to call context.locale itself.
    final userLocale = context.locale.languageCode;

    return FutureBuilder<SharedPreferences>(
      future: SharedPreferences.getInstance(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        // Assemble dependency tree manually to keep it isolated/clean
        final localDataSource = TafsirLocalDataSource(snapshot.data!);
        final remoteDataSource = TafsirRemoteDataSource();
        final repository = TafsirRepositoryImpl(
          remoteDataSource,
          localDataSource,
        );

        return BlocProvider(
          create: (_) =>
              TafsirBooksCubit(repository)..loadBooks(userLocale: userLocale),
          child: const _TafsirBooksView(),
        );
      },
    );
  }
}

class _TafsirBooksView extends StatefulWidget {
  const _TafsirBooksView();

  @override
  State<_TafsirBooksView> createState() => _TafsirBooksViewState();
}

class _TafsirBooksViewState extends State<_TafsirBooksView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          'tafsir_lib_title'.tr(),
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: "IBM Plex Sans Arabic",
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: BlocBuilder<TafsirBooksCubit, TafsirBooksState>(
        builder: (context, state) {
          if (state is TafsirBooksLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is TafsirBooksError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${'tafsir_books_loading_error'.tr()} ${state.message}',
                    style: TextStyle(color: Colors.red[300]),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<TafsirBooksCubit>().loadBooks(
                      userLocale: context.locale.languageCode,
                    ),
                    child: Text('tafsir_books_try_again'.tr()),
                  ),
                ],
              ),
            );
          }

          if (state is TafsirBooksLoaded) {
            final books = state.books;

            if (books.isEmpty) {
              return Center(
                child: Text(
                  'tafsir_books_empty'.tr(),
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
              );
            }

            // Filter books by search query
            final filteredBooks = books.where((book) {
              final query = _searchQuery.toLowerCase();
              final resolvedTitle = (book.titleKey ?? book.title)
                  .tr()
                  .toLowerCase();
              final resolvedAuthor = (book.authorKey ?? book.author)
                  .tr()
                  .toLowerCase();
              final resolvedDesc = (book.descriptionKey ?? book.description)
                  .tr()
                  .toLowerCase();
              return resolvedTitle.contains(query) ||
                  resolvedAuthor.contains(query) ||
                  resolvedDesc.contains(query);
            }).toList();

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _searchQuery = value),
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    decoration: InputDecoration(
                      hintText: 'tafsir_search_hint'.tr(),
                      hintStyle: TextStyle(
                        color: isDark ? Colors.white54 : Colors.black54,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: isDark ? Colors.white54 : Colors.black54,
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 20),
                              color: isDark ? Colors.white54 : Colors.black54,
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: isDark
                          ? Colors.white.withValues(alpha: 0.1)
                          : Colors.black.withValues(alpha: 0.05),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                Expanded(
                  child: filteredBooks.isEmpty
                      ? Center(
                          child: Text(
                            'No results found',
                            style: TextStyle(
                              color: isDark ? Colors.white70 : Colors.black87,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredBooks.length,
                          itemBuilder: (context, index) {
                            final book = filteredBooks[index];
                            final progress = state.downloadProgress[book.id];
                            final isDownloading = progress != null;

                            return _TafsirBookCard(
                              book: book,
                              isDownloading: isDownloading,
                              downloadProgress: progress,
                              isDark: isDark,
                              onDownload: () => _handleDownload(context, book),
                              onOpen: () => _handleOpenBook(context, book),
                              onDelete: () => context
                                  .read<TafsirBooksCubit>()
                                  .deleteBook(book.id),
                            );
                          },
                        ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _handleDownload(BuildContext context, TafsirBook book) {
    context.read<TafsirBooksCubit>().downloadBook(book).catchError((e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'tafsir_download_network_error'.tr(),
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    });
  }

  void _handleOpenBook(BuildContext context, TafsirBook book) {
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TafsirSurahListScreen(book: book)),
    );
  }
}

class _TafsirBookCard extends StatelessWidget {
  final TafsirBook book;
  final bool isDownloading;
  final double? downloadProgress;
  final bool isDark;
  final VoidCallback onDownload;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  const _TafsirBookCard({
    required this.book,
    required this.isDownloading,
    required this.downloadProgress,
    required this.isDark,
    required this.onDownload,
    required this.onOpen,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isDownloading || !book.isDownloaded ? null : onOpen,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF1E293B).withValues(alpha: 0.6)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    (book.titleKey ?? book.title).tr(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
                if (book.isDownloaded && !isDownloading)
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert,
                      color: isDark ? Colors.white54 : Colors.black54,
                    ),
                    onSelected: (value) {
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'tafsir_book_delete'.tr(),
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              (book.descriptionKey ?? book.description).tr(),
              style: TextStyle(
                fontSize: 14,
                height: 1.4,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${'tafsir_book_author_name'.tr()}: ${(book.authorKey ?? book.author).tr()}',
              style: TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: isDark ? Colors.grey[500] : Colors.grey[500],
              ),
            ),
            const SizedBox(height: 16),

            if (isDownloading)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  LinearProgressIndicator(
                    // value == null → indeterminate animated bar
                    // value == -1 sent by remote when Content-Length is unknown
                    value: (downloadProgress == null || downloadProgress == -1)
                        ? null
                        : downloadProgress!.clamp(0.0, 1.0),
                    backgroundColor: isDark ? Colors.white12 : Colors.grey[200],
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.amber,
                    ),
                    borderRadius: BorderRadius.circular(4),
                    minHeight: 8,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'tafsir_lib_downloading'.tr(),
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                      if (downloadProgress != null && downloadProgress != -1)
                        Text(
                          '${(downloadProgress!.clamp(0.0, 1.0) * 100).toStringAsFixed(1)}%',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.amber,
                          ),
                        ),
                    ],
                  ),
                ],
              )
            else if (book.isDownloaded)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.menu_book_rounded),
                  label: Text(
                    'tafsir_book_open'.tr(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      fontFamily: "IBM Plex Sans Arabic",
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              )
            else
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onDownload,
                  icon: const Icon(Icons.download_rounded),
                  label: Text(
                    'tafsir_book_download'.tr(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontFamily: "IBM Plex Sans Arabic",
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isDark
                        ? Colors.amber
                        : Colors.teal.shade700,
                    side: BorderSide(
                      color: isDark ? Colors.amber : Colors.teal.shade700,
                      width: 2,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
