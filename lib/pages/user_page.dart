import 'package:flutter/material.dart';
import 'api_services.dart';
import 'app_menu.dart';

class UserPage extends StatefulWidget {
  const UserPage({super.key});

  @override
  State<UserPage> createState() => _UserPageState();
}

class _UserPageState extends State<UserPage> {
  late Future<List<Map<String, dynamic>>> _userPalettesFuture;

  @override
  void initState() {
    super.initState();
    _userPalettesFuture = fetchUserPalettes();
  }

  Future<List<Map<String, dynamic>>> fetchUserPalettes() async {
    try {
      final palettes = await ApiService().getUserPalettes();
      return palettes;
    } catch (e) {
      debugPrint('Error fetching palettes: $e');
      return [];
    }
  }

  Future<void> _showAddPaletteDialog() async {
    final nameController = TextEditingController();
    final colorControllers = List.generate(10, (_) => TextEditingController());
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Palette'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Palette Name'),
                ),
                ...List.generate(10, (i) => TextField(
                  controller: colorControllers[i],
                  decoration: InputDecoration(labelText: 'Color #${i + 1} (e.g. #123456)'),
                )),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final colors = colorControllers.map((c) => c.text.trim()).where((c) => c.isNotEmpty).toList();
                if (name.isNotEmpty && colors.isNotEmpty) {
                  try {
                    final success = await ApiService().addUserPalette(name, colors);
                    if (success) {
                      if (mounted) Navigator.pop(context);
                      setState(() {});
                    } else {
                      if (mounted) Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to add palette')));
                    }
                  } catch (e) {
                    if (mounted) Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: \\${e.toString()}')));
                  }
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Palettes'),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _userPalettesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: \\${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No palettes found.'));
          }
          final palettes = snapshot.data!;
          return ListView.builder(
            itemCount: palettes.length,
            itemBuilder: (context, index) {
              final palette = palettes[index];
              return Card(
                child: ListTile(
                  title: Text(palette['pack_name'] ?? 'Unnamed'),
                  subtitle: Text(
                    'Colors: ' +
                      List.generate(10, (i) {
                        final color = palette['color${i + 1}'];
                        return color ?? 'No color';
                      }).join(', ')
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddPaletteDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}