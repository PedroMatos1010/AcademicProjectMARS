import 'package:flutter/material.dart';

class AccountPage extends StatelessWidget {
  final String email;
  final String name;
  final String username;
  final String phone;
  final String nif;

  const AccountPage({
    super.key,
    required this.email,
    required this.name,
    required this.username,
    required this.phone,
    required this.nif,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Fundo preto
      appBar: AppBar(
        backgroundColor: Colors.black, // AppBar preta
        title: const Text(
          'Your Account', // Translated from "A sua conta"
          style: TextStyle(color: Colors.white), // Título branco
        ),
        iconTheme: const IconThemeData(color: Colors.white), // Ícone de voltar branco
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Your Details', // Translated from "Os seus detalhes"
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            _buildDetailRow('Full Name', name), // Translated from "Nome Completo"
            _buildDetailRow('Username', username), // Translated from "Nome de Utilizador"
            _buildDetailRow('Email', email),
            _buildDetailRow('Phone', phone), // Translated from "Telefone"
            _buildDetailRow('NIF', nif), // NIF is a specific term, usually kept as is or explained if necessary (Tax ID Number)
            // Adicionar mais detalhes se existirem e quiser que sejam visíveis
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 120, // Largura fixa para a label para alinhamento
            child: Text(
              '$label:',
              style: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}