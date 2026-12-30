import 'package:flutter/material.dart';
import '../config.dart';
import '../data.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final pass = TextEditingController();
  bool busy = false;
  String? err;

  Future<void> login() async {
    setState(() {
      busy = true;
      err = null;
    });
    try {
      await db.auth.signInWithPassword(email: email.text.trim().toLowerCase(), password: pass.text);
    } catch (e) {
      err = 'تعذر تسجيل الدخول: تحقق من البريد وكلمة المرور والاتصال بالإنترنت';
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              const Icon(Icons.water_drop, size: 80, color: Color(0xFF0277BD)),
              const SizedBox(height: 8),
              Text(AppConfig.appName, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 28),
              TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(labelText: 'البريد الإلكتروني', prefixIcon: Icon(Icons.email))),
              const SizedBox(height: 12),
              TextField(
                  controller: pass,
                  obscureText: true,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(labelText: 'كلمة المرور', prefixIcon: Icon(Icons.lock))),
              if (err != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(err!, style: const TextStyle(color: Colors.red))),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                    onPressed: busy ? null : login,
                    child: busy ? const CircularProgressIndicator() : const Text('دخول')),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
