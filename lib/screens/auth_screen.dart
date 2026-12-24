import 'package:flutter/material.dart';

import '../api.dart';
import 'common.dart';
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  final Api api;
  const AuthScreen({super.key, required this.api});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final email = _email.text.trim();
      if (_register) {
        await widget.api.register(_name.text.trim(), email, _password.text);
      } else {
        await widget.api.login(email, _password.text);
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => HomeScreen(api: widget.api)));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('RAFFZ CAR 2.0')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(_register ? 'Buat akun' : 'Masuk',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            if (_register) ...[
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Nama'),
                validator: (v) => v!.trim().isEmpty ? 'Isi nama' : null,
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (v) => v!.contains('@') ? null : 'Email tidak valid',
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Kata sandi'),
              validator: (v) => v!.length < 6 ? 'Minimal 6 karakter' : null,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _busy ? null : _submit,
              child: Text(_busy
                  ? 'Memproses...'
                  : _register
                      ? 'Daftar'
                      : 'Masuk'),
            ),
            TextButton(
              onPressed:
                  _busy ? null : () => setState(() => _register = !_register),
              child: Text(_register
                  ? 'Sudah punya akun? Masuk'
                  : 'Belum punya akun? Daftar'),
            ),
          ],
        ),
      ),
    );
  }
}
