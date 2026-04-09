import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/maps_service.dart';
import '../utils/app_colors.dart';

class AddressAutocompleteField extends StatefulWidget {
  const AddressAutocompleteField({
    super.key,
    required this.controller,
    required this.mapsService,
    this.labelText,
    this.hintText,
    this.autofocus = false,
    this.onSelected,
    this.prefixIcon,
    this.maxVisibleSuggestions = 5,
  });

  final TextEditingController controller;
  final MapsService mapsService;
  final String? labelText;
  final String? hintText;
  final bool autofocus;
  final ValueChanged<String>? onSelected;
  final Widget? prefixIcon;
  final int maxVisibleSuggestions;

  @override
  State<AddressAutocompleteField> createState() =>
      _AddressAutocompleteFieldState();
}

class _AddressAutocompleteFieldState extends State<AddressAutocompleteField> {
  final FocusNode _focusNode = FocusNode();
  final GlobalKey _suggestionsKey = GlobalKey();
  Timer? _debounce;
  bool _isLoading = false;
  List<String> _suggestions = [];

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (!_focusNode.hasFocus) {
      setState(() => _suggestions = []);
    }
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    if (value.trim().length < 3) {
      setState(() {
        _suggestions = [];
        _isLoading = false;
      });
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 350), () {
      _fetchSuggestions(value);
    });
  }

  Future<void> _fetchSuggestions(String value) async {
    setState(() {
      _isLoading = true;
    });
    try {
      final results = await widget.mapsService.getAddressSuggestions(value);
      if (!mounted) return;
      setState(() {
        _suggestions = results;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Impossible de récupérer les suggestions : $e',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _handleSelection(String suggestion) {
    widget.controller.text = suggestion;
    widget.onSelected?.call(suggestion);
    setState(() => _suggestions = []);
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasSuggestions =
        _suggestions.isNotEmpty && _focusNode.hasFocus && !_isLoading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: widget.controller,
          focusNode: _focusNode,
          autofocus: widget.autofocus,
          keyboardType: TextInputType.streetAddress,
          textInputAction: TextInputAction.done,
          onEditingComplete: () => FocusScope.of(context).unfocus(),
          onTapOutside: (event) {
            final suggestionsContext = _suggestionsKey.currentContext;
            if (suggestionsContext != null) {
              final renderBox =
                  suggestionsContext.findRenderObject() as RenderBox?;
              if (renderBox != null) {
                final localPosition = renderBox.globalToLocal(event.position);
                final rect = Offset.zero & renderBox.size;
                if (rect.contains(localPosition)) {
                  return;
                }
              }
            }
            FocusScope.of(context).unfocus();
          },
          style: GoogleFonts.poppins(color: AppColors.white),
          decoration: InputDecoration(
            labelText: widget.labelText,
            hintText: widget.hintText,
            prefixIcon: widget.prefixIcon,
            suffixIcon: _isLoading
                ? Padding(
                    padding: const EdgeInsets.all(12),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.accentSoft,
                        ),
                      ),
                    ),
                  )
                : (widget.controller.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          widget.controller.clear();
                          setState(() => _suggestions = []);
                        },
                      )),
          ),
          onChanged: _onChanged,
        ),
        if (hasSuggestions) const SizedBox(height: 8),
        if (hasSuggestions)
          Material(
            color: Colors.transparent,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Container(
                key: _suggestionsKey,
                decoration: BoxDecoration(
                  color: theme.cardColor.withOpacity(0.95),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Builder(
                  builder: (_) {
                    const tileHeight = 56.0;
                    const dividerHeight = 1.0;
                    final int visibleCount =
                        _suggestions.length > widget.maxVisibleSuggestions
                            ? widget.maxVisibleSuggestions
                            : _suggestions.length;
                    final double currentHeight = visibleCount == 0
                        ? 0
                        : visibleCount * tileHeight +
                            (visibleCount - 1) * dividerHeight;
                    final double maxHeight =
                        widget.maxVisibleSuggestions * tileHeight +
                            (widget.maxVisibleSuggestions - 1) * dividerHeight;

                    return ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: maxHeight,
                        minHeight: currentHeight,
                      ),
                      child: SizedBox(
                        height: currentHeight,
                        child: ListView.separated(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          physics: const BouncingScrollPhysics(),
                          itemCount: _suggestions.length,
                          separatorBuilder: (_, __) => Divider(
                            height: 1,
                            color: Colors.white.withOpacity(0.08),
                          ),
                          itemBuilder: (context, index) {
                            final suggestion = _suggestions[index];
                            return ListTile(
                              onTap: () => _handleSelection(suggestion),
                              title: Text(
                                suggestion,
                                style: GoogleFonts.poppins(
                                  color: AppColors.white,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }
}
