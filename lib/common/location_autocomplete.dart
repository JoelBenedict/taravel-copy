import 'package:flutter/material.dart';
import 'package:travel_planning_app/services/location_service.dart';

class LocationAutocomplete extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData prefixIcon;
  final Color prefixIconColor;

  const LocationAutocomplete({
    Key? key,
    required this.controller,
    required this.label,
    required this.prefixIcon,
    this.prefixIconColor = const Color.fromRGBO(53, 214, 237, 1.000),
  }) : super(key: key);

  @override
  _LocationAutocompleteState createState() => _LocationAutocompleteState();
}

class _LocationAutocompleteState extends State<LocationAutocomplete> {
  List<Map<String, dynamic>> _suggestions = [];
  bool _isLoading = false;
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _removeOverlay();
    super.dispose();
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus) {
      _showSuggestions();
    } else {
      _removeOverlay();
    }
  }

  void _onTextChanged() async {
    if (widget.controller.text.isEmpty) {
      setState(() => _suggestions = []);
      _removeOverlay();
      return;
    }

    setState(() => _isLoading = true);
    final suggestions = await LocationService.searchLocations(widget.controller.text);
    setState(() {
      _suggestions = suggestions;
      _isLoading = false;
    });
    _showSuggestions();
  }

  void _showSuggestions() {
    _removeOverlay();
    if (_suggestions.isEmpty && !_isLoading) return;

    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height + 5),
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: 200,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: _isLoading
                  ? Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: _suggestions.length,
                      itemBuilder: (context, index) {
                        final suggestion = _suggestions[index];
                        return ListTile(
                          title: Text(suggestion['displayName']),
                          onTap: () {
                            widget.controller.text = suggestion['displayName'];
                            _removeOverlay();
                            _focusNode.unfocus();
                          },
                        );
                      },
                    ),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Color.fromRGBO(63, 202, 227, 0.29),
              blurRadius: 20,
              offset: Offset(0, 10),
              spreadRadius: 5,
            ),
          ],
        ),
        child: TextField(
          controller: widget.controller,
          focusNode: _focusNode,
          decoration: InputDecoration(
            labelText: widget.label,
            labelStyle: TextStyle(color: Colors.grey),
            border: InputBorder.none,
            contentPadding: EdgeInsets.all(15),
            prefixIcon: Icon(
              widget.prefixIcon,
              color: widget.prefixIconColor,
            ),
          ),
        ),
      ),
    );
  }
} 