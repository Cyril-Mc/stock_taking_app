import 'package:flutter/material.dart';
import '../db_helper.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passwordCtrl = TextEditingController();
  bool _obscurePassword = true;
  String? _errorText;

    void _login() async {
      String email = emailCtrl.text.trim();
      String password = passwordCtrl.text.trim();
      final user = await DBHelper.getUserByEmailAndPassword(email, password);
      setState(() {
        if (user != null) {
          _errorText = null;
          DBHelper.currentUser = user;
          Navigator.pushReplacementNamed(context, '/dashboard');
        } else {
          _errorText = 'Invalid email or password';
        }
      });
    }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: emailCtrl,
              decoration: InputDecoration(
                labelText: 'Email',
                errorText: _errorText,
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            SizedBox(height: 16),
            TextField(
              controller: passwordCtrl,
              decoration: InputDecoration(
                labelText: 'Password',
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
              ),
              obscureText: _obscurePassword,
            ),
            SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () async {
                  final emailController = TextEditingController();
                  final passwordController = TextEditingController();
                  await showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text('Reset Password'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextField(
                            controller: emailController,
                            decoration: InputDecoration(labelText: 'Email'),
                            keyboardType: TextInputType.emailAddress,
                          ),
                          TextField(
                            controller: passwordController,
                            decoration: InputDecoration(labelText: 'New Password'),
                            obscureText: true,
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () async {
                            String email = emailController.text.trim();
                            String newPassword = passwordController.text.trim();
                            if (email.isNotEmpty && newPassword.isNotEmpty) {
                              final db = await DBHelper.getDB();
                              final result = await db.update(
                                'users',
                                {'password': newPassword},
                                where: 'email = ?',
                                whereArgs: [email],
                              );
                              Navigator.of(ctx).pop();
                              if (result > 0) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Password reset successful!')),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('No user found with that email.')),
                                );
                              }
                            }
                          },
                          child: Text('Reset'),
                        ),
                      ],
                    ),
                  );
                },
                child: Text('Forgot Password?'),
              ),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _login,
              style: ElevatedButton.styleFrom(minimumSize: Size(double.infinity, 50)),
              child: Text('Login'),
            ),
          ],
        ),
      ),
    );
  }
}
