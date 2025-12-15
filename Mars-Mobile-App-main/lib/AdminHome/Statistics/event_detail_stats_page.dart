// c:\Users\josias\dev\Mars-Mobile-App\lib\AdminHome\Statistics\event_detail_stats_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // For date formatting

// Dart model for EventoDto (matching the C# DTO)
class EventoDto {
  final int eventoID;
  final String nome;
  final String? descricao;
  final String? imageUrl;
  final DateTime dataEvento;
  final String? duration;
  final int capacity;
  final int currentSubscribers;
  final bool isPastEvent;
  final int? salaID;
  final int? tipoEventoID;
  final String? tipoEventoNome;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int totalComentarios;
  final int totalAvaliacoes;
  final double mediaAvaliacoes;
  final double? preco; // Added
  final double totalRevenue; // Added

  EventoDto({
    required this.eventoID,
    required this.nome,
    this.descricao,
    this.imageUrl,
    required this.dataEvento,
    this.duration,
    required this.capacity,
    required this.currentSubscribers,
    required this.isPastEvent,
    this.salaID,
    this.tipoEventoID,
    this.tipoEventoNome,
    this.createdAt,
    this.updatedAt,
    required this.totalComentarios,
    required this.totalAvaliacoes,
    required this.mediaAvaliacoes,
    this.preco, // Added
    required this.totalRevenue, // Added
  });

  factory EventoDto.fromJson(Map<String, dynamic> json) {
    return EventoDto(
      eventoID: json['eventoID'] as int,
      nome: json['nome'] as String,
      descricao: json['descricao'] as String?,
      imageUrl: json['imageUrl'] as String?,
      dataEvento: DateTime.parse(json['dataEvento'] as String),
      duration: json['duration'] as String?,
      capacity: json['capacity'] as int? ?? 0,
      currentSubscribers: json['currentSubscribers'] as int? ?? 0,
      isPastEvent: json['isPastEvent'] as bool? ?? false,
      salaID: json['salaID'] as int?,
      tipoEventoID: json['tipoEventoID'] as int?,
      tipoEventoNome: json['tipoEventoNome'] as String?,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt'] as String) : null,
      totalComentarios: json['totalComentarios'] as int? ?? 0,
      totalAvaliacoes: json['totalAvaliacoes'] as int? ?? 0,
      mediaAvaliacoes: (json['mediaAvaliacoes'] as num? ?? 0.0).toDouble(),
      preco: (json['preco'] as num?)?.toDouble(), // Added, handles null
      totalRevenue: (json['totalRevenue'] as num? ?? 0.0).toDouble(), // Added
    );
  }
}

class EventDetailStatsPage extends StatelessWidget {
  final EventoDto eventData;

  EventDetailStatsPage({super.key, required this.eventData}) {
    // Log the received event data
    print('EventDetailStatsPage received eventData: ${eventData.nome}, ID: ${eventData.eventoID}, Subs: ${eventData.currentSubscribers}, Revenue: ${eventData.totalRevenue}, Preco: ${eventData.preco}');
  }

  @override
  Widget build(BuildContext context) {
    final DateFormat dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          eventData.nome,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Statistics for: ${eventData.nome}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Date: ${dateFormat.format(eventData.dataEvento.toLocal())}',
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 24),
            _buildStatCard(
              title: 'Total Comments',
              value: eventData.totalComentarios.toString(),
              icon: Icons.comment,
              color: Colors.blueAccent,
            ),
            const SizedBox(height: 16),
            _buildStatCard(
              title: 'Total Ratings Submitted',
              value: eventData.totalAvaliacoes.toString(),
              icon: Icons.star,
              color: Colors.orangeAccent,
            ),
            const SizedBox(height: 16),
            _buildStatCard(
              title: 'Average Rating',
              value: eventData.totalAvaliacoes > 0
                  ? '${eventData.mediaAvaliacoes.toStringAsFixed(1)} / 5.0'
                  : 'No ratings yet',
              icon: Icons.star_half,
              color: Colors.purpleAccent,
            ),
            const SizedBox(height: 16),
            _buildStatCard(
              title: 'Current Subscribers',
              value: eventData.currentSubscribers.toString(),
              icon: Icons.people,
              color: Colors.tealAccent,
            ),
            const SizedBox(height: 16),
            _buildStatCard(
              title: 'Total Revenue',
              // Assuming preco is in a standard currency format, adjust if needed
              value: '€${eventData.totalRevenue.toStringAsFixed(2)}',
              icon: Icons.attach_money,
              color: Colors.lightGreenAccent,
            ),
            // Add more details if needed, e.g., event description
            if (eventData.descricao != null && eventData.descricao!.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'Description:',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                eventData.descricao!,
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 4.0,
      color: const Color(0xFF1E1E1E), // Dark card background
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
