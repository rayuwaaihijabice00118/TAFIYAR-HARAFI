import 'dart:async';
import 'package:flutter/material.dart';

void main() => runApp(const TafiyarHarafiApp());

class TafiyarHarafiApp extends StatelessWidget {
  const TafiyarHarafiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TAFIYAR HARAFI',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B52)),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late DateTime now;
  Timer? clock;

  @override
  void initState() {
    super.initState();
    now = DateTime.now();
    clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => now = DateTime.now());
    });
  }

  @override
  void dispose() {
    clock?.cancel();
    super.dispose();
  }

  String two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final time = '${two(now.hour)}:${two(now.minute)}:${two(now.second)}';
    final date = '${two(now.day)}/${two(now.month)}/${now.year}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('TAFIYAR HARAFI',
          style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text('LOKACIN YANZU',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(time, style: const TextStyle(
                    fontSize: 34, fontWeight: FontWeight.bold)),
                  Text(date),
                  const SizedBox(height: 4),
                  const Text('Agogon awa 24'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const InfoTile(
            title: 'Tauraron mai mulkin sa’a',
            value: 'Za a cika bayan tabbatar da tsarin lissafi',
            icon: Icons.public,
          ),
          const InfoTile(
            title: 'Harafin Manzila',
            value: 'Za a cika bayan tabbatar da jadawalin haruffa',
            icon: Icons.text_fields,
          ),
          const InfoTile(
            title: 'Burjin Dali’i',
            value: 'Ba a saita bayanan Dali’i ba tukuna',
            icon: Icons.north_east,
          ),
          const SizedBox(height: 16),
          const Text(
            'Mataki na farko: an kafa fuskar manhaja da agogon awa 24. '
            'Lissafin taurari, Manāzil da Burjin Dali’i zai biyo bayan '
            'tabbatar da ƙa’idojin lissafi da jadawalin asali.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class InfoTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const InfoTile({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(value),
      ),
    );
  }
}
