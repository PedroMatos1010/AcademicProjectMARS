// lib/eventsPages/past_events.dart
import 'package:flutter/material.dart';
import '../eventsPages/event_comment_page.dart'; // Import EventCommentPage
import '../eventsPages/event_rating_page.dart'; // Import EventRatingPage
import '../eventsPages/events.dart'; // NOVO: Importar EventPage

class PastEventsPage extends StatefulWidget {
  // Alterar para Map<String, dynamic> para permitir 'id' como int, se preferir,
  // ou manter String e converter para int ao passar. Vou assumir String e converter.
  final List<Map<String, String>> pastEvents; // Recebe a lista de eventos passados
  final String currentUserEmail;
  final String currentUserName;
  final String currentUserUsername;
  final String currentUserPhone;
  final String currentUserNif;
  final int currentUserId; // << ADICIONADO: ID do utilizador atual

  const PastEventsPage({
    super.key,
    required this.pastEvents,
    required this.currentUserEmail,
    required this.currentUserName,
    required this.currentUserUsername,
    required this.currentUserPhone,
    required this.currentUserNif,
    required this.currentUserId, // << ADICIONADO
  });

  @override
  _PastEventsPageState createState() => _PastEventsPageState();
}

class _PastEventsPageState extends State<PastEventsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: const Text(
          'Past Events',
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: widget.pastEvents.isEmpty
          ? const Center(
        child: Text(
          'No past events available.',
          style: TextStyle(color: Colors.white70, fontSize: 18),
          textAlign: TextAlign.center,
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: widget.pastEvents.length,
        itemBuilder: (context, index) {
          final event = widget.pastEvents[index];
          return _buildEventCard(
            context,
            event['title']!,
            event['description']!,
            event['image']!,
            event['date']!,
            event['id']!, // << ADICIONADO: Passa o ID do evento
            event['tipoEventoNome']!, // << NOVO: Passa o nome do tipo de evento
          );
        },
      ),
    );
  }

  Widget _buildEventCard(
      BuildContext context,
      String title,
      String description,
      String imagePath,
      String date,
      String eventId, // << ADICIONADO: Parâmetro eventId
      String tipoEventoNome, // << NOVO: Parâmetro tipoEventoNome
      ) {
    // Extrair event details do widget.pastEvents para passar para EventPage
    // Assumindo que widget.pastEvents contém mapas com 'preco' e 'salaID'
    final eventData = widget.pastEvents.firstWhere((e) => e['id'] == eventId, orElse: () => {});
    final double eventPrice = double.tryParse(eventData['preco'] ?? '0.0') ?? 0.0;
    final int salaID = int.tryParse(eventData['salaID'] ?? '0') ?? 0;

    return GestureDetector(
      onTap: () { // MODIFICADO: Restaurar showModalBottomSheet
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          builder: (BuildContext bc) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: const BorderRadius.vertical(top: Radius.circular(25.0)),
              ),
              padding: const EdgeInsets.all(20),
              child: Wrap(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Text(
                      'Options for "$title"',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.star_half, color: Colors.blueAccent),
                    title: const Text('Rate Event', style: TextStyle(color: Colors.white)),
                    onTap: () {
                      Navigator.of(bc).pop(); // Close the bottom sheet
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EventRatingPage(
                            eventName: title,
                            eventId: int.parse(eventId),
                            userId: widget.currentUserId,
                            currentUserEmail: widget.currentUserEmail,
                            currentUserName: widget.currentUserName,
                            currentUserUsername: widget.currentUserUsername,
                            currentUserPhone: widget.currentUserPhone,
                            currentUserNif: widget.currentUserNif,
                          ),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.comment, color: Colors.blueAccent),
                    title: const Text('Comment on Event', style: TextStyle(color: Colors.white)),
                    onTap: () { // MODIFICADO: Navegar para EventPage com todos os parâmetros
                      Navigator.of(bc).pop(); // Close the bottom sheet
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EventCommentPage(
                          eventName: title,
                          eventId: int.parse(eventId), // << ADICIONADO: Passa o ID do evento
                          userId: widget.currentUserId,     // << ADICIONADO: Passa o ID do utilizador
                          currentUserEmail: widget.currentUserEmail,
                          currentUserName: widget.currentUserName,
                          currentUserUsername: widget.currentUserUsername,
                          currentUserPhone: widget.currentUserPhone,
                          currentUserNif: widget.currentUserNif,
                        ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Colors.grey[800],
        ),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 120,
              height: 120,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(10),
                  bottomLeft: Radius.circular(10),
                ),
                child: imagePath.startsWith('http') || imagePath.startsWith('https')
                    ? Image.network(
                  imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(
                        Icons.broken_image,
                        color: Colors.grey,
                      ),
                    );
                  },
                )
                    : Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(
                        Icons.image_not_supported,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Date: ${DateTime.parse(date).toLocal().toShortDateString()}',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}

extension DateTimeExtension on DateTime {
  String toShortDateString() {
    return '${day.toString().padLeft(2, '0')}/${month.toString().padLeft(2, '0')}/${year.toString()}';
  }
}