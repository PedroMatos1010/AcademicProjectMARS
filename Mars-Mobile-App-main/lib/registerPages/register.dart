import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:email_validator/email_validator.dart';
import 'package:flutter/gestures.dart';
import '../registerPages/register_2.dart';
import '../loginPages/login.dart'; // Importação da página de login

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _schoolMailController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String? _nameError;
  String? _emailError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    // Exemplo: _schoolMailController.text = 'a31999@alunos.ipc'; // Pode remover se não quiser pré-preencher
  }

  void _processFirstRegistrationStep() {
    final email = _schoolMailController.text.trim();
    final name = _firstNameController.text.trim();
    final password = _passwordController.text; // A password não deve ser trimmed

    // --- Validação de todos os campos antes de prosseguir ---
    setState(() {
      _emailError = null;
      if (email.isEmpty) {
        _emailError = 'Email is required.'; // Translated
      } else if (!EmailValidator.validate(email)) {
        _emailError = 'Invalid email address.'; // Translated
      }

      _nameError = null;
      if (name.isEmpty) {
        _nameError = 'Name is required.'; // Translated
      } else if (name.trim().split(' ').length > 1) { // Validação de apenas uma palavra
        _nameError = 'Name should be a single word.'; // Translated
      }

      _passwordError = null;
      if (password.isEmpty) {
        _passwordError = 'Password is required.'; // Translated
      } else {
        _passwordError = _validatePassword(password); // Valida complexidade
      }
    });

    // Só avança se não houver erros e os campos obrigatórios estiverem preenchidos
    if (_nameError == null &&
        _emailError == null &&
        _passwordError == null &&
        email.isNotEmpty &&
        name.isNotEmpty &&
        password.isNotEmpty) {
      // Navega para a segunda página de registo, passando todos os dados recolhidos até agora.
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => Register2(
            email: email,
            firstName: name,
            password: password,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please correct the errors before continuing.')), // Translated
      );
    }
  }

  String? _validatePassword(String password) {
    if (password.length < 8) return 'Password must be at least 8 characters long.'; // Translated
    if (!password.contains(RegExp(r'[a-z]'))) return 'Must contain a lowercase letter.'; // Translated
    if (!password.contains(RegExp(r'[A-Z]'))) return 'Must contain an uppercase letter.'; // Translated
    if (!password.contains(RegExp(r'[0-9]'))) return 'Must contain a digit.'; // Translated
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Register',
              style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 48),
            // --- Campo School mail ---
            const Text('School mail', style: TextStyle(color: Colors.white, fontSize: 16)),
            TextField(
              controller: _schoolMailController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration( // Usa InputDecoration para errorText
                enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white)),
                focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white)),
                errorText: _emailError, // Mostra erro diretamente no TextField
                errorStyle: const TextStyle(color: Colors.red, fontSize: 12),
              ),
              keyboardType: TextInputType.emailAddress, // Teclado para email
              onChanged: (value) {
                setState(() {
                  _emailError = null;
                  if (value.isEmpty) {
                    _emailError = 'Email is required.'; // Translated
                  } else if (!EmailValidator.validate(value)) {
                    _emailError = 'Invalid email address.'; // Translated
                  }
                });
              },
            ),
            const SizedBox(height: 32),
            // --- Campo First Name ---
            const Text('First Name', style: TextStyle(color: Colors.white, fontSize: 16)),
            TextField(
              controller: _firstNameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration( // Usa InputDecoration para errorText
                enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white)),
                focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white)),
                errorText: _nameError, // Mostra erro diretamente no TextField
                errorStyle: const TextStyle(color: Colors.red, fontSize: 12),
              ),
              onChanged: (value) {
                setState(() {
                  _nameError = null;
                  if (value.isEmpty) {
                    _nameError = 'Name is required.'; // Translated
                  } else if (value.trim().split(' ').length > 1) {
                    _nameError = 'Name should be a single word.'; // Translated
                  }
                });
              },
            ),
            const SizedBox(height: 32),
            // --- Campo Password ---
            const Text('Password', style: TextStyle(color: Colors.white, fontSize: 16)),
            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white)),
                focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white)),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: Colors.white,
                  ),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
                errorText: _passwordError, // Mostra erro diretamente no TextField
                errorStyle: const TextStyle(color: Colors.red, fontSize: 12),
              ),
              onChanged: (value) {
                setState(() {
                  _passwordError = null;
                  if (value.isEmpty) {
                    _passwordError = 'Password is required.'; // Translated
                  } else {
                    _passwordError = _validatePassword(value);
                  }
                });
              },
            ),
            const Spacer(),
            Align(
              alignment: Alignment.center,
              child: ElevatedButton(
                onPressed: _processFirstRegistrationStep, // Chama o método de processamento
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  side: const BorderSide(color: Colors.white, width: 1),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.0)),
                  padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                ),
                child: const Text('Next', style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ),
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.center,
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginPage()), //
                  );
                },
                child: RichText(
                  text: const TextSpan(
                    style: TextStyle(color: Colors.grey),
                    children: [
                      TextSpan(text: 'Already have an account? '), // Translated
                      TextSpan(
                        text: 'Login Here',
                        style: TextStyle(
                          color: Colors.blue,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}