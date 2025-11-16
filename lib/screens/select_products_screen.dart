import 'package:flutter/material.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../services/data_service.dart';

class SelectProductsScreen extends StatefulWidget {
  final DataService dataService;
  final List<Product> initiallySelectedProducts;

  const SelectProductsScreen({
    Key? key,
    required this.dataService,
    this.initiallySelectedProducts = const [],
  }) : super(key: key);

  @override
  _SelectProductsScreenState createState() => _SelectProductsScreenState();
}

class _SelectProductsScreenState extends State<SelectProductsScreen> {
  List<Product> _allProducts = [];
  List<Category> _categories = [];
  List<Product> _filteredProducts = [];
  List<Product> _selectedProducts = [];
  String _searchQuery = '';
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _loadData();
    _selectedProducts = List.from(widget.initiallySelectedProducts);
  }

  void _loadData() {
    setState(() {
      _allProducts = widget.dataService.getActiveProducts();
      _categories = widget.dataService.getActiveCategories();
      _filteredProducts = _allProducts;
    });
  }

  void _applyFilters() {
    var filtered = _allProducts;

    // Фильтрация по поисковому запросу
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((product) =>
          product.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (product.description?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false))
          .toList();
    }

    // Фильтрация по категории
    if (_selectedCategoryId != null) {
      filtered = filtered.where((product) => 
          product.categoryId == _selectedCategoryId).toList();
    }

    setState(() {
      _filteredProducts = filtered;
    });
  }

  void _toggleProductSelection(Product product) {
    setState(() {
      if (_selectedProducts.contains(product)) {
        _selectedProducts.remove(product);
      } else {
        _selectedProducts.add(product);
      }
    });
  }

  void _addAllVisibleProducts() {
    setState(() {
      for (final product in _filteredProducts) {
        if (!_selectedProducts.contains(product)) {
          _selectedProducts.add(product);
        }
      }
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedProducts.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Выбор товаров'),
        actions: [
          IconButton(
            icon: Icon(Icons.select_all),
            onPressed: _addAllVisibleProducts,
            tooltip: 'Выбрать все отфильтрованные товары',
          ),
          IconButton(
            icon: Icon(Icons.clear_all),
            onPressed: _clearSelection,
            tooltip: 'Очистить выбор',
          ),
        ],
      ),
      body: Column(
        children: [
          // Панель поиска и фильтров
          _buildSearchPanel(),
          
          // Статистика
          _buildStatsPanel(),
          
          // Список товаров
          _buildProductsList(),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildSearchPanel() {
    return Container(
      padding: EdgeInsets.all(16),
      color: Colors.grey[50],
      child: Column(
        children: [
          // Поиск
          TextField(
            decoration: InputDecoration(
              hintText: 'Поиск товаров...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
              _applyFilters();
            },
          ),
          SizedBox(height: 12),
          
          // Фильтр по категориям
          Row(
            children: [
              Text('Категория:', style: TextStyle(fontWeight: FontWeight.w500)),
              SizedBox(width: 12),
              Expanded(
                child: DropdownButton<String>(
                  value: _selectedCategoryId,
                  isExpanded: true,
                  hint: Text('Все категории'),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text('Все категории'),
                    ),
                    ..._categories.map((category) {
                      return DropdownMenuItem(
                        value: category.id,
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: Color(int.parse(category.color.substring(1, 7), radix: 16) + 0xFF000000),
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(category.name),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedCategoryId = newValue;
                    });
                    _applyFilters();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsPanel() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.blue[50],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Найдено: ${_filteredProducts.length}',
            style: TextStyle(fontSize: 14),
          ),
          Text(
            'Выбрано: ${_selectedProducts.length}',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsList() {
    return Expanded(
      child: ListView.builder(
        itemCount: _filteredProducts.length,
        itemBuilder: (context, index) {
          final product = _filteredProducts[index];
          final category = widget.dataService.getCategoryById(product.categoryId);
          final isSelected = _selectedProducts.contains(product);
          
          return Card(
            margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            color: isSelected ? Colors.blue[50] : Colors.white,
            child: ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: category != null 
                      ? Color(int.parse(category.color.substring(1, 7), radix: 16) + 0xFF000000)
                      : Colors.grey,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.shopping_basket,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              title: Text(
                product.name,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.blue[800] : Colors.black,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (category != null)
                    Text(
                      category.name,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  Text(
                    '${product.price.toStringAsFixed(2)} руб. / ${product.unit}',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Colors.green[700],
                    ),
                  ),
                  if (product.description != null)
                    Text(
                      product.description!,
                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
              trailing: Checkbox(
                value: isSelected,
                onChanged: (_) => _toggleProductSelection(product),
              ),
              onTap: () => _toggleProductSelection(product),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Выбрано товаров: ${_selectedProducts.length}',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          ElevatedButton.icon(
            onPressed: _selectedProducts.isNotEmpty
                ? () => Navigator.pop(context, _selectedProducts)
                : null,
            icon: Icon(Icons.add),
            label: Text('Добавить в накладную'),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}