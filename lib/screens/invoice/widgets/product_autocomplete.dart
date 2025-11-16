import 'package:flutter/material.dart';
import 'package:invoice/models/product.dart';
import 'package:invoice/services/data_service.dart';

class ProductAutocompleteField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isCompactMode;
  final DataService dataService;
  final Function(Product) onProductSelected;
  final Function(String) onTextChanged;

  const ProductAutocompleteField({
    Key? key,
    required this.controller,
    required this.focusNode,
    required this.isCompactMode,
    required this.dataService,
    required this.onProductSelected,
    required this.onTextChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<Product>(
      focusNode: focusNode,
      textEditingController: controller,
      optionsBuilder: (TextEditingValue textEditingValue) {
        if (textEditingValue.text.isEmpty) {
          return const Iterable<Product>.empty();
        }
        return dataService.searchProducts(textEditingValue.text);
      },
      displayStringForOption: (Product product) => product.name,
      fieldViewBuilder: (
        BuildContext context,
        TextEditingController textEditingController,
        FocusNode focusNode,
        VoidCallback onFieldSubmitted,
      ) {
        return TextField(
          controller: textEditingController,
          focusNode: focusNode,
          decoration: InputDecoration(
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(
              horizontal: isCompactMode ? 2 : 4,
              vertical: isCompactMode ? 4 : 8,
            ),
            hintText: 'Начните вводить название...',
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: isCompactMode ? 10 : 12,
            ),
          ),
          style: TextStyle(fontSize: isCompactMode ? 10 : 12),
          onChanged: onTextChanged,
        );
      },
      optionsViewBuilder: (
        BuildContext context,
        AutocompleteOnSelected<Product> onSelected,
        Iterable<Product> options,
      ) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4.0,
            child: Container(
              constraints: BoxConstraints(maxHeight: 200),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (BuildContext context, int optionIndex) {
                  final Product product = options.elementAt(optionIndex);
                  final category = dataService.getCategoryById(product.categoryId);
                  
                  return ListTile(
                    leading: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: category != null 
                            ? Color(int.parse(category.color.substring(1, 7), radix: 16) + 0xFF000000)
                            : Colors.grey,
                        shape: BoxShape.circle,
                      ),
                    ),
                    title: Text(
                      product.name,
                      style: TextStyle(fontSize: 14),
                    ),
                    subtitle: Text(
                      '${product.price.toStringAsFixed(2)} руб. / ${product.unit}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    trailing: category != null 
                        ? Text(
                            category.name,
                            style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                          )
                        : null,
                    onTap: () {
                      onSelected(product);
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
      onSelected: onProductSelected,
    );
  }
}