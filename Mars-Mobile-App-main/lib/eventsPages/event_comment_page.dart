// lib/eventsPages/event_comment_page.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class EventCommentPage extends StatefulWidget {
  final String eventName;
  final int userId;
  final int eventId;
  final String currentUserEmail;
  final String currentUserName;
  final String currentUserUsername;
  final String currentUserPhone;
  final String currentUserNif;

  const EventCommentPage({
    super.key,
    required this.eventName,
    required this.userId,
    required this.eventId,
    required this.currentUserEmail,
    required this.currentUserName,
    required this.currentUserUsername,
    required this.currentUserPhone,
    required this.currentUserNif,
  });

  @override
  State<EventCommentPage> createState() => _EventCommentPageState();
}

class _EventCommentPageState extends State<EventCommentPage> {
  final TextEditingController _commentController = TextEditingController();
  bool _isCommentEmpty = true;

  static const String _commentsApiUrl = 'https://marsapi2025.azurewebsites.net/api/Comentario';

  @override
  void initState() {
    super.initState();
    _commentController.addListener(_checkCommentField);
  }

  void _checkCommentField() {
    setState(() {
      _isCommentEmpty = _commentController.text.trim().isEmpty;
    });
  }

  @override
  void dispose() {
    _commentController.removeListener(_checkCommentField);
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitComment() async {
    final commentText = _commentController.text.trim();
    if (commentText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write a comment.')),
      );
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(_commentsApiUrl),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'UtilizadorID': widget.userId,
          'EventoID': widget.eventId,
          'Texto': commentText, // << CORRIGIDO: Nome do campo para 'Texto'
          'DataComentario': DateTime.now().toIso8601String(),
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Comment submitted successfully for "${widget.eventName}"!')),
        );
        Navigator.of(context).pop();
      } else {
        final responseBody = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error submitting comment: ${responseBody['message'] ?? response.statusCode}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Connection error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: const Text(
          'Comment on Event',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            Text(
              'Leave your comment about "${widget.eventName}"',
              textAlign: TextAlign.left,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _commentController,
              maxLines: 5,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Write your comment here...',
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: Colors.grey[800],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.blue, width: 2),
                ),
              ),
            ),
            const Spacer(),
            Align(
              alignment: Alignment.center,
              child: ElevatedButton(
                onPressed: _isCommentEmpty ? null : _submitComment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Submit Comment',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}