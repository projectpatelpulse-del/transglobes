import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/maps_config.dart';
import '../../core/network/dio_provider.dart';
import '../../core/theme/app_theme.dart';

typedef PlaceSelectedCallback = void Function(
  String address,
  double lat,
  double lng,
);

/// Place search with Google autocomplete — same backend flow as user_app.
class PlaceSearchField extends ConsumerStatefulWidget {
  final TextEditingController controller;
  final String label;
  final PlaceSelectedCallback onPlaceSelected;
  final InputDecoration? decoration;

  const PlaceSearchField({
    super.key,
    required this.controller,
    required this.label,
    required this.onPlaceSelected,
    this.decoration,
  });

  @override
  ConsumerState<PlaceSearchField> createState() => _PlaceSearchFieldState();
}

class _PlaceSearchFieldState extends ConsumerState<PlaceSearchField> {
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce;
  List<Map<String, dynamic>> _results = [];
  bool _isSearching = false;
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _focusNode.removeListener(_onFocusChanged);
    widget.controller.removeListener(_onTextChanged);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus) {
      setState(() => _showSuggestions = true);
      _fetchSuggestions(widget.controller.text);
    } else {
      Future.delayed(const Duration(milliseconds: 250), () {
        if (mounted && !_focusNode.hasFocus) {
          setState(() => _showSuggestions = false);
        }
      });
    }
  }

  void _onTextChanged() {
    if (!_focusNode.hasFocus) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      _fetchSuggestions(widget.controller.text);
    });
  }

  Future<void> _fetchSuggestions(String query) async {
    if (query.trim().isEmpty) {
      if (mounted) {
        setState(() {
          _results = [];
          _isSearching = false;
        });
      }
      return;
    }

    if (mounted) setState(() => _isSearching = true);

    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get(
        'maps/autocomplete',
        queryParameters: {
          'input': query,
          'key': MapsConfig.googleMapsApiKey,
          'components': 'country:in',
        },
      );

      if (!mounted) return;
      final data = response.data as Map<String, dynamic>;
      final status = data['status'] as String?;
      final errorMessage = data['error_message'] as String?;

      if (status == 'REQUEST_DENIED' || (errorMessage != null && errorMessage.isNotEmpty)) {
        setState(() {
          _results = [];
          _isSearching = false;
        });
        if (mounted && errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red.shade700,
            ),
          );
        }
        return;
      }

      final predictions = data['predictions'] as List? ?? [];
      setState(() {
        _results = predictions
            .map((item) => {
                  'name': item['structured_formatting']['main_text'] as String,
                  'address': item['description'] as String,
                  'place_id': item['place_id'] as String,
                })
            .toList();
        _isSearching = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  Future<void> _selectPlace(Map<String, dynamic> place) async {
    if (mounted) setState(() => _isSearching = true);

    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get(
        'maps/details',
        queryParameters: {
          'place_id': place['place_id'],
          'key': MapsConfig.googleMapsApiKey,
          'fields': 'geometry,formatted_address',
        },
      );

      final data = response.data as Map<String, dynamic>;
      if (data['status'] == 'REQUEST_DENIED') {
        final msg = data['error_message'] as String? ?? 'Place lookup failed';
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: Colors.red.shade700),
          );
          setState(() => _isSearching = false);
        }
        return;
      }

      final result = data['result'];
      final loc = result?['geometry']?['location'];
      if (loc == null) return;

      final lat = (loc['lat'] as num).toDouble();
      final lng = (loc['lng'] as num).toDouble();
      final address =
          (result['formatted_address'] as String?) ?? place['address'] as String;

      widget.controller.text = address;
      _focusNode.unfocus();
      if (mounted) {
        setState(() {
          _showSuggestions = false;
          _results = [];
          _isSearching = false;
        });
      }
      widget.onPlaceSelected(address, lat, lng);
    } catch (_) {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  InputDecoration _defaultDecoration() {
    return InputDecoration(
      labelText: widget.label,
      labelStyle: const TextStyle(
        color: AppTheme.textSecondaryDark,
        fontSize: 12,
      ),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppTheme.lineSoft),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppTheme.lineSoft),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppTheme.primaryColor),
      ),
      suffixIcon: _isSearching
          ? const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          : const Icon(Icons.place_outlined, color: AppTheme.primaryColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: widget.controller,
          focusNode: _focusNode,
          style: const TextStyle(color: AppTheme.textPrimaryDark),
          decoration: widget.decoration ?? _defaultDecoration(),
          onTap: () {
            setState(() => _showSuggestions = true);
            _fetchSuggestions(widget.controller.text);
          },
        ),
        if (_showSuggestions && (_results.isNotEmpty || _isSearching))
          Container(
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.lineSoft),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            constraints: const BoxConstraints(maxHeight: 220),
            child: _isSearching && _results.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: _results.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = _results[index];
                      return InkWell(
                        onTap: () => _selectPlace(item),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 20,
                                color: AppTheme.primaryColor,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['name'] as String,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                        color: AppTheme.textPrimaryDark,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item['address'] as String,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.textSecondaryDark,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
      ],
    );
  }
}
