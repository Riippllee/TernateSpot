import 'package:flutter/material.dart';

import '../../../services/address_search_service.dart';

class AddressAutocompleteField extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<AddressSuggestion> onSelected;

  const AddressAutocompleteField({
    super.key,
    required this.controller,
    required this.onSelected,
  });

  @override
  State<AddressAutocompleteField> createState() =>
      _AddressAutocompleteFieldState();
}

class _AddressAutocompleteFieldState extends State<AddressAutocompleteField> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<AddressSuggestion>(
      textEditingController: widget.controller,
      focusNode: _focusNode,
      displayStringForOption: (option) => option.displayName,

      optionsBuilder: (textEditingValue) {
        return AddressSearchService.searchAddress(textEditingValue.text);
      },

      onSelected: widget.onSelected,

      fieldViewBuilder: (context, textController, focusNode, onFieldSubmitted) {
        return TextField(
          controller: textController,
          focusNode: focusNode,
          maxLines: 2,
          style: const TextStyle(fontSize: 12, color: Colors.black87),
          decoration: InputDecoration(
            hintText: 'Ketik nama jalan atau lokasi destinasi...',
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 12),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: Color(0xFF1D61E7),
              size: 19,
            ),
            suffixIcon: IconButton(
              tooltip: 'Hapus alamat',
              onPressed: () {
                textController.clear();
                focusNode.requestFocus();
              },
              icon: const Icon(
                Icons.close_rounded,
                size: 17,
                color: Colors.grey,
              ),
            ),
            contentPadding: const EdgeInsets.all(12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF1D61E7)),
            ),
          ),
        );
      },

      optionsViewBuilder: (context, onSelected, options) {
        final suggestions = options.toList();

        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 7,
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 260, maxWidth: 500),
              child: ListView.separated(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: suggestions.length,
                separatorBuilder: (_, _) =>
                    Divider(height: 1, color: Colors.grey.shade100),
                itemBuilder: (context, index) {
                  final suggestion = suggestions[index];

                  return InkWell(
                    onTap: () => onSelected(suggestion),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: Color(0xFF1D61E7),
                            size: 19,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              suggestion.displayName,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF263238),
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
