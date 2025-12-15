
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async'; // For Future
import './past_event_specific_stats_page.dart'; // Import the new page

// Data model for aggregated event statistics
class AggregatedEventStats {
  // final int totalEvents; // REMOVED
  final int totalComments;
  final int totalRatings;
  final double averageRating;
  final int totalSubscribers; // Added
  final double totalOverallRevenue; // Added

  AggregatedEventStats({
    // required this.totalEvents, // REMOVED
    required this.totalComments,
    required this.totalRatings,
    required this.averageRating,
    required this.totalSubscribers, // Added
    required this.totalOverallRevenue, // Added
  });

  factory AggregatedEventStats.fromJson(Map<String, dynamic> json) {
    return AggregatedEventStats(
      // totalEvents: json['totalEvents'] as int? ?? 0, // REMOVED
      totalComments: json['totalComentarios'] as int? ?? 0, 
      totalRatings: json['totalAvaliacoes'] as int? ?? 0,  
      averageRating: (json['mediaAvaliacoes'] as num? ?? 0.0).toDouble(), 
      totalSubscribers: json['totalSubscribers'] as int? ?? 0, // Added
      totalOverallRevenue: (json['totalOverallRevenue'] as num? ?? 0.0).toDouble(), // Added
    );
  }
}

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  late Future<AggregatedEventStats> _aggregatedStatsFuture;
  final String _apiBaseUrl = 'https://marsapi2025.azurewebsites.net/api'; // Base URL from adminHome

  @override
  void initState() {
    super.initState();
    _aggregatedStatsFuture = _fetchAggregatedEventStats();
  }

  Future<AggregatedEventStats> _fetchAggregatedEventStats() async {
    final String apiUrl = '$_apiBaseUrl/Statistics/aggregated'; 

    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        // Print the decoded data to the debug console
        print('Fetched Aggregated Stats Data: ${jsonEncode(data)}'); 
        return AggregatedEventStats.fromJson(data);
      } else {

        throw Exception('Failed to load statistics from API. Status code: ${response.statusCode}, Body: ${response.body}');
      }
    } catch (e) {

      throw Exception('Error fetching aggregated event statistics: $e');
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
          'Event Statistics',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<AggregatedEventStats>(
        future: _aggregatedStatsFuture,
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
                  'Error fetching statistics: ${snapshot.error}',
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(
              child: Text(
                'No statistics data found.',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            );
          }

          final stats = snapshot.data!;

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _aggregatedStatsFuture = _fetchAggregatedEventStats();
              });
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Card for 'Total Events' and its SizedBox were removed as 'totalEvents' is no longer part of AggregatedEventStats.
                  _buildStatCard(
                    title: 'Total Comments',
                    value: stats.totalComments.toString(),
                    icon: Icons.comment,
                    color: Colors.greenAccent,
                  ),
                  const SizedBox(height: 16),
                  _buildStatCard(
                    title: 'Total Ratings Submitted',
                    value: stats.totalRatings.toString(),
                    icon: Icons.star_half,
                    color: Colors.orangeAccent,
                  ),
                  const SizedBox(height: 16),
                  _buildStatCard(
                    title: 'Average Event Rating',
                    value: stats.averageRating.toStringAsFixed(2) + ' / 5.0',
                    icon: Icons.star_rate_rounded,
                    color: Colors.purpleAccent,
                  ),
                  const SizedBox(height: 16),
                  _buildStatCard(
                    title: 'Total Subscribers',
                    value: stats.totalSubscribers.toString(),
                    icon: Icons.group,
                    color: Colors.cyanAccent,
                  ),
                  const SizedBox(height: 16),
                  _buildStatCard(
                    title: 'Total Overall Revenue',
                    value: '€${stats.totalOverallRevenue.toStringAsFixed(2)}',
                    icon: Icons.monetization_on,
                    color: Colors.limeAccent,
                  ),
                  const SizedBox(height: 16), // Add space before the new card
                  _buildNavigationCard(
                    title: 'View Specific Event Stats',
                    icon: Icons.event_note, // Or another relevant icon
                    color: Colors.blueAccent, // Choose a color
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PastEventSpecificStatsPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNavigationCard({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4.0,
        color: const Color(0xFF1E1E1E), // Dark card background
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Icon(icon, color: color, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white, // Changed to white for better visibility as a button
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 18), // Added arrow
            ],
          ),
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

