// lib/screens/categories_screen.dart
import 'package:flutter/material.dart';
import 'package:invoice/models/category.dart';
import 'package:invoice/services/data_service.dart';

class CategoriesScreen extends StatefulWidget {
  @override
  _CategoriesScreenState createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final DataService _dataService = DataService();
  List<Category> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  void _loadCategories() {
    setState(() {
      _categories = _dataService.getActiveCategories();
      _isLoading = false;
    });
  }

  void _showAddCategoryDialog({Category? categoryToEdit}) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();
    String selectedColor = '#4285F4'; // Синий по умолчанию

    // Если редактируем существующую категорию, заполняем поля
    if (categoryToEdit != null) {
      nameController.text = categoryToEdit.name;
      descriptionController.text = categoryToEdit.description ?? '';
      selectedColor = categoryToEdit.color;
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(categoryToEdit == null ? 'Добавить категорию' : 'Редактировать категорию'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Название категории *',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Описание (необязательно)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Цвет категории:',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                    SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildColorOption('#4285F4', 'Синий', selectedColor, setDialogState),
                        _buildColorOption('#34A853', 'Зеленый', selectedColor, setDialogState),
                        _buildColorOption('#FBBC05', 'Желтый', selectedColor, setDialogState),
                        _buildColorOption('#EA4335', 'Красный', selectedColor, setDialogState),
                        _buildColorOption('#8B4513', 'Коричневый', selectedColor, setDialogState),
                        _buildColorOption('#1E90FF', 'Голубой', selectedColor, setDialogState),
                        _buildColorOption('#D2691E', 'Шоколадный', selectedColor, setDialogState),
                        _buildColorOption('#9370DB', 'Фиолетовый', selectedColor, setDialogState),
                      ],
                    ),
                  ],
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
                _saveCategory(
                  nameController.text.trim(),
                  descriptionController.text.trim(),
                  selectedColor,
                  categoryToEdit: categoryToEdit,
                );
                Navigator.pop(context);
              },
              child: Text(categoryToEdit == null ? 'Добавить' : 'Сохранить'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorOption(String color, String label, String selectedColor, Function setDialogState) {
    final bool isSelected = color == selectedColor;
    
    return GestureDetector(
      onTap: () {
        setDialogState(() {
          selectedColor = color;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Color(int.parse(color.substring(1, 7), radix: 16) + 0xFF000000),
          borderRadius: BorderRadius.circular(20),
          border: isSelected ? Border.all(color: Colors.white, width: 2) : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  void _saveCategory(String name, String description, String color, {Category? categoryToEdit}) async {
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Название категории обязательно')),
      );
      return;
    }

    final category = Category(
      id: categoryToEdit?.id ?? _dataService.generateId(),
      name: name,
      description: description.isEmpty ? null : description,
      color: color,
      createdAt: categoryToEdit?.createdAt ?? DateTime.now(),
    );

    if (categoryToEdit == null) {
      await _dataService.addCategory(category);
    } else {
      await _dataService.updateCategory(category);
    }

    _loadCategories();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Категория "${name}" ${categoryToEdit == null ? 'добавлена' : 'обновлена'}'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showDeleteDialog(Category category) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Удалить категорию?'),
        content: Text('Категория "${category.name}" будет помечена как неактивная.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              _deleteCategory(category.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Удалить'),
          ),
        ],
      ),
    );
  }

  void _deleteCategory(String categoryId) async {
    await _dataService.deleteCategory(categoryId);
    _loadCategories();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Категория удалена'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  Widget _buildCategoryCard(Category category, int index) {
    final productCount = _dataService.getProductsByCategory(category.id).length;
    
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 2,
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Color(int.parse(category.color.substring(1, 7), radix: 16) + 0xFF000000),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.category,
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          category.name,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (category.description != null) 
              Text(category.description!),
            SizedBox(height: 4),
            Text(
              'Товаров: $productCount',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              _showAddCategoryDialog(categoryToEdit: category);
            } else if (value == 'delete') {
              _showDeleteDialog(category);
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
          _showAddCategoryDialog(categoryToEdit: category);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Управление категориями'),
        backgroundColor: Colors.blue[700],
        elevation: 0,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _categories.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.category, size: 64, color: Colors.grey[400]),
                      SizedBox(height: 16),
                      Text(
                        'Нет категорий',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Нажмите + чтобы добавить первую категорию',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Всего категорий: ${_categories.length}',
                            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                          ),
                          Text(
                            'Активных товаров: ${_dataService.getActiveProducts().length}',
                            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _categories.length,
                        itemBuilder: (context, index) {
                          return _buildCategoryCard(_categories[index], index);
                        },
                      ),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddCategoryDialog(),
        child: Icon(Icons.add),
        backgroundColor: Colors.blue[700],
      ),
    );
  }
}