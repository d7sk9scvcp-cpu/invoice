// lib/screens/products_screen.dart
import 'package:flutter/material.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../services/data_service.dart';

class ProductsScreen extends StatefulWidget {
  @override
  _ProductsScreenState createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final DataService _dataService = DataService();
  List<Product> _products = [];
  List<Category> _categories = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _categories = _dataService.getActiveCategories();
      _products = _dataService.getActiveProducts();
      _isLoading = false;
    });
  }

  List<Product> get _filteredProducts {
    var filtered = _products;

    // Фильтрация по поисковому запросу
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((product) =>
          product.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }

    // Фильтрация по категории
    if (_selectedCategoryId != null && _selectedCategoryId!.isNotEmpty) {
      filtered = filtered.where((product) =>
          product.categoryId == _selectedCategoryId).toList();
    }

    return filtered;
  }

  void _showAddProductDialog({Product? productToEdit}) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController priceController = TextEditingController();
    final TextEditingController unitController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();
    final TextEditingController barcodeController = TextEditingController();

    String? selectedCategoryId;
    String selectedUnit = 'шт';

    // Если редактируем существующий товар, заполняем поля
    if (productToEdit != null) {
      nameController.text = productToEdit.name;
      priceController.text = productToEdit.price.toStringAsFixed(2);
      unitController.text = productToEdit.unit;
      descriptionController.text = productToEdit.description ?? '';
      barcodeController.text = productToEdit.barcode ?? '';
      selectedCategoryId = productToEdit.categoryId;
      selectedUnit = productToEdit.unit;
    } else {
      // Для нового товара выбираем первую категорию по умолчанию
      if (_categories.isNotEmpty) {
        selectedCategoryId = _categories.first.id;
      }
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(productToEdit == null ? 'Добавить товар' : 'Редактировать товар'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Название товара
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Название товара *',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 16),

                // Категория
                DropdownButtonFormField<String>(
                  value: selectedCategoryId,
                  decoration: InputDecoration(
                    labelText: 'Категория *',
                    border: OutlineInputBorder(),
                  ),
                  items: _categories.map((category) {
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
                  onChanged: (String? newValue) {
                    setDialogState(() {
                      selectedCategoryId = newValue;
                    });
                  },
                ),
                SizedBox(height: 16),

                // Цена и единица измерения в одной строке
                Row(
                  children: [
                    // Цена
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: priceController,
                        keyboardType: TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Цена *',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    SizedBox(width: 16),
                    // Единица измерения
                    Expanded(
                      flex: 1,
                      child: DropdownButtonFormField<String>(
                        value: selectedUnit,
                        decoration: InputDecoration(
                          labelText: 'Ед. изм.',
                          border: OutlineInputBorder(),
                        ),
                        items: ['шт', 'кг', 'г', 'л', 'мл', 'уп', 'упак'].map((unit) {
                          return DropdownMenuItem(
                            value: unit,
                            child: Text(unit),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setDialogState(() {
                            selectedUnit = newValue!;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),

                // Описание
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Описание (необязательно)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                SizedBox(height: 16),

                // Штрих-код
                TextField(
                  controller: barcodeController,
                  decoration: InputDecoration(
                    labelText: 'Штрих-код (необязательно)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () {
                _saveProduct(
                  nameController.text.trim(),
                  selectedCategoryId!,
                  priceController.text,
                  selectedUnit,
                  descriptionController.text.trim(),
                  barcodeController.text.trim(),
                  productToEdit: productToEdit,
                );
                Navigator.pop(context);
              },
              child: Text(productToEdit == null ? 'Добавить' : 'Сохранить'),
            ),
          ],
        ),
      ),
    );
  }

  void _saveProduct(
    String name,
    String categoryId,
    String priceText,
    String unit,
    String description,
    String barcode, {
    Product? productToEdit,
  }) async {
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Название товара обязательно')),
      );
      return;
    }

    if (categoryId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Выберите категорию')),
      );
      return;
    }

    final price = double.tryParse(priceText);
    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Введите корректную цену')),
      );
      return;
    }

    final product = Product(
      id: productToEdit?.id ?? _dataService.generateId(),
      name: name,
      categoryId: categoryId,
      price: price,
      unit: unit,
      description: description.isEmpty ? null : description,
      barcode: barcode.isEmpty ? null : barcode,
      createdAt: productToEdit?.createdAt ?? DateTime.now(),
    );

    if (productToEdit == null) {
      await _dataService.addProduct(product);
    } else {
      await _dataService.updateProduct(product);
    }

    _loadData();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Товар "${name}" ${productToEdit == null ? 'добавлен' : 'обновлён'}'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showDeleteDialog(Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Удалить товар?'),
        content: Text('Товар "${product.name}" будет помечен как неактивный.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              _deleteProduct(product.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Удалить'),
          ),
        ],
      ),
    );
  }

  void _deleteProduct(String productId) async {
    await _dataService.deleteProduct(productId);
    _loadData();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Товар удалён'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  Widget _buildProductCard(Product product, int index) {
    final category = _dataService.getCategoryById(product.categoryId);
    
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 2,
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
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (category != null)
              Text(
                category.name,
                style: TextStyle(color: Colors.grey[600]),
              ),
            SizedBox(height: 2),
            Text(
              '${product.price.toStringAsFixed(2)} руб. / ${product.unit}',
              style: TextStyle(fontWeight: FontWeight.w500, color: Colors.blue[700]),
            ),
            if (product.description != null) 
              Text(
                product.description!,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              _showAddProductDialog(productToEdit: product);
            } else if (value == 'delete') {
              _showDeleteDialog(product);
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 18),
                  SizedBox(width: 8),
                  Text('Редактировать'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red, size: 18),
                  SizedBox(width: 8),
                  Text('Удалить'),
                ],
              ),
            ),
          ],
        ),
        onTap: () {
          _showAddProductDialog(productToEdit: product);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredProducts = _filteredProducts;

    return Scaffold(
      appBar: AppBar(
        title: Text('Управление товарами'),
        backgroundColor: Colors.green[700],
        elevation: 0,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Панель поиска и фильтров
                Container(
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
                          contentPadding: EdgeInsets.symmetric(horizontal: 12),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                          });
                        },
                      ),
                      SizedBox(height: 12),
                      // Фильтр по категориям
                      Row(
                        children: [
                          Text(
                            'Категория:',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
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
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Статистика
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Найдено товаров: ${filteredProducts.length}',
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                      Text(
                        'Всего категорий: ${_categories.length}',
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),

                // Список товаров
                Expanded(
                  child: filteredProducts.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.shopping_basket, size: 64, color: Colors.grey[400]),
                              SizedBox(height: 16),
                              Text(
                                _searchQuery.isNotEmpty || _selectedCategoryId != null
                                    ? 'Товары не найдены'
                                    : 'Нет товаров',
                                style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                              ),
                              SizedBox(height: 8),
                              Text(
                                _searchQuery.isNotEmpty || _selectedCategoryId != null
                                    ? 'Попробуйте изменить поиск или фильтр'
                                    : 'Нажмите + чтобы добавить первый товар',
                                style: TextStyle(color: Colors.grey[500]),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: filteredProducts.length,
                          itemBuilder: (context, index) {
                            return _buildProductCard(filteredProducts[index], index);
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddProductDialog(),
        child: Icon(Icons.add),
        backgroundColor: Colors.green[700],
      ),
    );
  }
}