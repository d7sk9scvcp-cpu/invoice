import 'package:flutter/material.dart';

class PasswordDialog extends StatefulWidget {
  final String title;
  final String message;
  final Future<bool> Function(String) onPasswordVerify;
  final Function() onCancel;

  const PasswordDialog({
    Key? key,
    required this.title,
    required this.message,
    required this.onPasswordVerify,
    required this.onCancel,
  }) : super(key: key);

  @override
  _PasswordDialogState createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<PasswordDialog> {
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordWrong = false;
  bool _isLoading = false;
  String _currentPassword = '';

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_onPasswordChanged);
  }

  void _onPasswordChanged() {
    setState(() {
      _currentPassword = _passwordController.text;
      if (_isPasswordWrong) {
        _isPasswordWrong = false;
      }
    });
  }

  void _verifyPassword() async {
    if (_currentPassword.isEmpty) return;

    setState(() {
      _isLoading = true;
      _isPasswordWrong = false;
    });

    try {
      final isCorrect = await widget.onPasswordVerify(_currentPassword);
      
      setState(() {
        _isLoading = false;
        _isPasswordWrong = !isCorrect;
      });

      if (isCorrect) {
        Navigator.pop(context, true);
      } else {
        // Показываем ошибку
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Неверный пароль'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _passwordController.removeListener(_onPasswordChanged);
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isButtonEnabled = !_isLoading && _currentPassword.isNotEmpty;

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.security, color: Colors.blue),
          SizedBox(width: 8),
          Text(widget.title),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.message,
            style: TextStyle(fontSize: 14),
          ),
          SizedBox(height: 16),
          TextField(
            controller: _passwordController,
            obscureText: true,
            autofocus: true, // ✅ Автофокус на поле ввода
            decoration: InputDecoration(
              labelText: 'Пароль',
              border: OutlineInputBorder(),
              errorText: _isPasswordWrong ? 'Неверный пароль' : null,
              prefixIcon: Icon(Icons.lock),
              suffixIcon: _isLoading
                  ? Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : null,
            ),
            onSubmitted: isButtonEnabled ? (_) => _verifyPassword() : null,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : widget.onCancel,
          child: Text('Отмена'),
        ),
        ElevatedButton(
          onPressed: isButtonEnabled ? _verifyPassword : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          child: Text('Подтвердить'),
        ),
      ],
    );
  }
}