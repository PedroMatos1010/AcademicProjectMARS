// lib/loginPages/login.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../registerPages/register.dart';
import '../homePages/home.dart';
import '../AdminHome/adminHome.dart';
import 'package:flutter/gestures.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  Future<void> _loginUser() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    // Verificar credenciais de administrador
    if (username.toLowerCase() == 'admin' && password == 'Admin123') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AdminPage()),
      );
      return;
    }

    // Verificar se os campos estão preenchidos
    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter username and password')),
      );
      return;
    }

    // Endpoint da API para login
    const String apiUrl = 'https://marsapi2025.azurewebsites.net/api/Utilizador/login';

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );

      // A API devolve 200 OK quando o login é bem-sucedido
      if (response.statusCode == 200) {
        // Os dados do utilizador estão diretamente no corpo da resposta JSON
        final Map<String, dynamic> userData = jsonDecode(response.body);

        // Extrair o UtilizadorID (assumindo que a chave é 'utilizadorID' ou 'id')
        final int? userId = userData['utilizadorID'] ?? userData['id']; // << ADICIONADO: Tenta obter 'utilizadorID' ou 'id'

        if (userId == null) {
          // Caso o ID não venha na resposta (cenário de erro)
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User ID not found in login response')),
          );
          return;
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomePage(
              currentUserEmail: userData['email'],
              currentUserName: userData['nome'],
              currentUserUsername: userData['username'],
              currentUserPhone: userData['phone'],
              currentUserNif: userData['nif'],
              currentUserId: userId, // << ADICIONADO: Passa o ID do utilizador
            ),
          ),
        );
      } else if (response.statusCode == 401) {
        // Para Unauthorized (401), a API devolve uma string simples
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.body), // Mostra a mensagem exata da API
          ),
        );
      } else {
        // Para outros erros da API, tenta decodificar a mensagem ou mostra uma genérica
        String errorMessage = 'Error logging in.';
        try {
          final responseData = jsonDecode(response.body);
          errorMessage = responseData['message'] ?? errorMessage;
        } catch (jsonError) {
          if (response.body.isNotEmpty) {
            errorMessage = response.body;
          }
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
          ),
        );
      }
    } catch (e) {
      // Tratar erros de rede
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Server connection error')),
      );
    }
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
              'Login',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 48),
            const Text(
              'Username:',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            TextField(
              controller: _usernameController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Password:',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: Colors.white,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
            ),
            const Spacer(),
            Align(
              alignment: Alignment.center,
              child: ElevatedButton(
                onPressed: _loginUser,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  side: const BorderSide(color: Colors.white, width: 1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.0),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 48,
                    vertical: 16,
                  ),
                ),
                child: const Text(
                  'Next',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.center,
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(color: Colors.grey),
                  children: [
                    const TextSpan(text: 'No account? '),
                    TextSpan(
                      text: 'Register Here',
                      style: const TextStyle(
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RegisterPage(),
                            ),
                          );
                        },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class User {
  final String email;
  final String name;
  final String username;
  final String phone;
  final String nif;
  final String password;
  // Considere adicionar o ID aqui se a classe User for usada para representar
  // o utilizador logado em outros locais.

  User({
    required this.email,
    required this.name,
    required this.username,
    required this.phone,
    required this.nif,
    required this.password,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      email: json['email'],
      name: json['name'],
      username: json['username'],
      phone: json['phone'],
      nif: json['nif'],
      password: json['password'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'name': name,
      'username': username,
      'phone': phone,
      'nif': nif,
      'password': password,
    };
  }
}