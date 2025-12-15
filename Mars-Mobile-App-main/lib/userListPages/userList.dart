import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class User {
  final String email;
  final String name;
  final String username;
  final String phone;
  final String nif;
  final String password;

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
}

class UserListPage extends StatefulWidget {
  const UserListPage({super.key});

  @override
  State<UserListPage> createState() => _UserListPageState();
}

class _UserListPageState extends State<UserListPage> {
  List<User> users = [];

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getStringList('users') ?? [];
    setState(() {
      users = usersJson.map((json) => User.fromJson(jsonDecode(json))).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User List'), // Translated from "Lista de Utilizadores"
        backgroundColor: Colors.black,
      ),
      body: ListView.builder(
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return ListTile(
            title: Text(user.name, style: const TextStyle(color: Colors.white)),
            subtitle: Text(
              user.email,
              style: const TextStyle(color: Colors.grey),
            ),
            onTap: () {
            },
          );
        },
      ),
      backgroundColor: Colors.black,
    );
  }
}
