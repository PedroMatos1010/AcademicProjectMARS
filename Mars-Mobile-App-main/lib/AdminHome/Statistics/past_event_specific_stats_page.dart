// c:\Users\josias\dev\Mars-Mobile-App\lib\AdminHome\Statistics\past_event_specific_stats_page.dart
// c:\Users\josias\dev\Mars-Mobile-App\lib\AdminHome\Statistics\past_event_specific_stats_page.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:intl/intl.dart'; // For date formatting

// Import the new DTO and Detail Page
import './event_detail_stats_page.dart'; 

// Old EventSpecificStats class is removed as EventoDto will be used from event_detail_stats_page.dart

class PastEventSpecificStatsPage extends StatefulWidget {
  const PastEventSpecificStatsPage({super.key});

  @override
  State<PastEventSpecificStatsPage> createState() =>
      _PastEventSpecificStatsPageState();
}

class _PastEventSpecificStatsPageState
    extends State<PastEventSpecificStatsPage> {
  late Future<List<EventoDto>> _pastEventsFuture; // Changed to use EventoDto
  final String _apiBaseUrl = 'https://marsapi2025.azurewebsites.net/api';

  @override
  void initState() {
    super.initState();
    _pastEventsFuture = _fetchPastEvents(); // Renamed and uses EventoDto
  }

  Future<List<EventoDto>> _fetchPastEvents() async { // Renamed and uses EventoDto
    final String apiUrl = '$_apiBaseUrl/Evento'; // Changed API endpoint to fetch all events
    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          // Print the first event's raw JSON to help debug
          print('Fetched First Past Event Raw Data: ${jsonEncode(data[0])}');
        }
        final now = DateTime.now();
        return data
            .map((jsonItem) => EventoDto.fromJson(jsonItem))
            .where((event) => event.dataEvento.isBefore(now)) // Filter for past events
            .toList();
      } else if (response.statusCode == 404) {
        // If API returns 404, it means no events found, return empty list for past events
        return [];
      } else {
        throw Exception(
            'Failed to load events. Status code: ${response.statusCode}, Body: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error fetching events: $e');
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
          'Past Events List', // Updated title
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<List<EventoDto>>( // Changed to use EventoDto
        future: _pastEventsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: Colors.white));
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Error: ${snapshot.error}',
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'No past events found to display statistics for.', // Updated message
                style: TextStyle(color: Colors.white70, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            );
          }

          final pastEvents = snapshot.data!;

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _pastEventsFuture = _fetchPastEvents();
              });
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: pastEvents.length,
              itemBuilder: (context, index) {
                final event = pastEvents[index];
                return _buildEventListItemCard(context, event); // Updated card builder
              },
            ),
          );
        },
      ),
    );
  }

  // Renamed and simplified card to act as a list item for navigation
  Widget _buildEventListItemCard(BuildContext context, EventoDto event) {
    final DateFormat dateFormat = DateFormat('dd/MM/yyyy');

    return Card(
      elevation: 3.0,
      color: const Color(0xFF1E1E1E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 16.0),
        title: Text(
          event.nome,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          'Date: ${dateFormat.format(event.dataEvento.toLocal())}',
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EventDetailStatsPage(eventData: event),
            ),
          );
        },
      ),
    );
  }

  // _buildStatRow is no longer needed here as stats are shown on the detail page
}
