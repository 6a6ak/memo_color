import 'package:flutter/material.dart';
import 'dart:convert'; // For JSON decoding
import 'package:http/http.dart' as http; // For making HTTP requests
import 'app_menu.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.title});

  final String title;

  Future<List<Color>> _fetchAllColors() async {
    final response = await http.get(
      Uri.parse('https://tricks.se/color/app/get_all_colors_api.php'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data['status'] == 'success' && data['data'] != null) {
        final palettes = data['data'];
        List<Color> colors = [];
        final hexColorRegex = RegExp(r'^#[0-9A-Fa-f]{6}$'); // Validates #RRGGBB format

        for (var palette in palettes) {
          for (int i = 1; i <= 10; i++) {
            final colorKey = 'color$i';
            if (palette[colorKey] != null && palette[colorKey]!.isNotEmpty) {
              String hexColor = palette[colorKey]!.trim();
              try {
                // Normalize short hex colors (#123 -> #112233)
                if (hexColor.length == 4 && hexColor.startsWith('#')) {
                  hexColor = '#${hexColor[1]}${hexColor[1]}${hexColor[2]}${hexColor[2]}${hexColor[3]}${hexColor[3]}';
                }

                // Convert to uppercase and validate
                hexColor = hexColor.toUpperCase();
                if (!hexColorRegex.hasMatch(hexColor)) {
                  throw FormatException('Invalid hex color format: $hexColor');
                }

                // Parse the color
                final parsedColor = int.parse(
                  hexColor.replaceFirst('#', ''),
                  radix: 16,
                );
                colors.add(Color(0xFF000000 | parsedColor));
              } catch (e) {
                debugPrint('Invalid color skipped: $hexColor ($e)');
              }
            }
          }
        }
        debugPrint('Fetched colors: $colors');
        return colors;
      } else {
        throw Exception(data['message'] ?? 'No data found');
      }
    } else {
      throw Exception('Failed to fetch palettes. Status code: ${response.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      drawer: const AppMenu(),
      body: FutureBuilder<List<Color>>(
        future: _fetchAllColors(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            final colors = snapshot.data!;
            return GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 6,
                crossAxisSpacing: 6.0,
                mainAxisSpacing: 6.0,
              ),
              itemCount: colors.length,
              padding: const EdgeInsets.all(6.0),
              itemBuilder: (context, index) {
                return Container(
                  decoration: BoxDecoration(
                    color: colors[index],
                    borderRadius: BorderRadius.circular(6.0),
                  ),
                );
              },
            );
          } else {
            return const Center(
              child: Text('No palettes found.'),
            );
          }
        },
      ),
    );
  }
}