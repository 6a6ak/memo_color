import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'app_menu.dart';

class PublicPage extends StatelessWidget {
  const PublicPage({super.key});

  Future<List<Color>> _fetchAllPalettes() async {
    final response = await http.get(
      Uri.parse('https://tricks.se/color/app/get_palettes_api.php'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data['status'] == 'success') {
        final palettes = data['data'];
        List<Color> colors = [];
        for (var palette in palettes) {
          for (int i = 1; i <= 10; i++) {
            final colorKey = 'color$i';
            if (palette[colorKey] != null) {
              colors.add(Color(
                  int.parse(palette[colorKey].substring(1), radix: 16) +
                      0xFF000000));
            }
          }
        }
        return colors;
      } else {
        throw Exception(data['message']);
      }
    } else {
      throw Exception('Failed to fetch palettes');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Public Palettes'),
      ),
      drawer: const AppMenu(),
      body: FutureBuilder<List<Color>>(
        future: _fetchAllPalettes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            final palettes = snapshot.data!;
            return GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8.0,
                mainAxisSpacing: 8.0,
              ),
              itemCount: palettes.length,
              padding: const EdgeInsets.all(8.0),
              itemBuilder: (context, index) {
                return Container(
                  decoration: BoxDecoration(
                    color: palettes[index],
                    borderRadius: BorderRadius.circular(8.0),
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