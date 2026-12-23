import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/services/place_search_service.dart';

class SearchLocationDialog extends StatefulWidget {
  final PlaceSearchService search;
  final bool isDark;
  const SearchLocationDialog({
    super.key,
    required this.search,
    required this.isDark,
  });

  @override
  State<SearchLocationDialog> createState() => _SearchLocationDialogState();
}

class _SearchLocationDialogState extends State<SearchLocationDialog> {
  final TextEditingController _searchController = TextEditingController();
  List<PlaceResult> _results = [];
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (_isLoading) return;
    FocusScope.of(context).unfocus();
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final results = await widget.search.searchPlace(query);
      if (mounted) {
        setState(() {
          _results = results;
          if (results.isEmpty) {
            _error = 'prayer_no_results_found'.tr();
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'prayer_search_failed'.tr();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isDark ? FurqanColors.nightRaised : Colors.white;
    final textColor = widget.isDark ? Colors.white : Colors.black87;
    final hintColor = widget.isDark ? Colors.white38 : Colors.black38;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Dialog(
      backgroundColor: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isLandscape ? 12 : 4),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: isLandscape
              ? MediaQuery.of(context).size.height * 0.8
              : MediaQuery.of(context).size.height * 0.6,
          maxWidth: isLandscape
              ? MediaQuery.of(context).size.width * 0.5
              : double.infinity,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'prayer_search_location_title'.tr(),
                  style: TextStyle(
                    fontSize: isLandscape ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                SizedBox(height: isLandscape ? 10 : 16),
                TextField(
                  controller: _searchController,
                  style: TextStyle(color: textColor),
                  decoration: InputDecoration(
                    hintText: 'prayer_search_city_hint'.tr(),
                    hintStyle: TextStyle(color: hintColor),
                    filled: true,
                    fillColor: widget.isDark
                        ? Colors.black.withValues(alpha: 0.2)
                        : Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(FurqanRadius.md),
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        Icons.search,
                        color: widget.isDark
                            ? FurqanColors.emeraldBright
                            : FurqanColors.emerald,
                      ),
                      onPressed: _search,
                    ),
                  ),
                  onSubmitted: (_) => _search(),
                ),
                SizedBox(height: isLandscape ? 8 : 12),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CircularProgressIndicator(),
                  ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ),
                for (final (index, place) in _results.indexed) ...[
                  if (index > 0) const Divider(height: 1),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    title: Text(
                      place.displayName,
                      style: TextStyle(color: textColor, fontSize: 14),
                    ),
                    onTap: () => Navigator.of(context).pop(place),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
