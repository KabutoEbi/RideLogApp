import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'add_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('rideLogs');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: HomePage());
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isEditing = false;

  void addLog() {
    final box = Hive.box('rideLogs');
    final id = DateTime.now().toIso8601String();

    box.put(id, {'date': DateTime.now().toString(), 'distance': 10.0});
  }

  @override
  Widget build(BuildContext context) {
    final box = Hive.box('rideLogs');
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Ride Log',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: Icon(_isEditing ? Icons.check : Icons.edit),
              onPressed: () {
                setState(() {
                  _isEditing = !_isEditing;
                });
              },
            ),
          ],
        ),
        body: ValueListenableBuilder(
          valueListenable: box.listenable(),
          builder: (context, box, _) {
            final logs = box.values.toList();
            if (logs.isEmpty) {
              return const Center(child: Text('No ride logs yet'));
            }

            final Map<int, List<dynamic>> yearMap = {};
            for (var log in logs) {
              if (log['start'] == null) continue;
              final year = DateTime.parse(log['start']).year;
              yearMap.putIfAbsent(year, () => []).add(log);
            }
            final years = yearMap.keys.toList()..sort((a, b) => b.compareTo(a));

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(height: 0.5, thickness: 0.5),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '総走行距離: ${logs.fold<double>(0.0, (sum, log) => sum + (log['distance'] as double)).toStringAsFixed(1)} km',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '総走行時間: ${_getTotalHours(logs)} h',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 0.5, thickness: 0.5),
                Expanded(
                  child: ListView(
                    children: [
                      ...years.expand(
                        (year) => [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 8.0,
                              horizontal: 16.0,
                            ),
                            child: Text(
                              '$year',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                          ...yearMap[year]!.map((log) {
                            final date = log['start'] != null
                                ? DateFormat(
                                    'M/d',
                                  ).format(DateTime.parse(log['start']))
                                : '未登録';
                            final distance = log['distance'];
                            final duration = _getDurationHours(log);
                            return Card(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 6,
                                ),
                                title: Row(
                                  children: [
                                    SizedBox(
                                      width: 60,
                                      child: Text(
                                        date,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 80,
                                      child: Text(
                                        '${distance}km',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        '${duration}h',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: _isEditing
                                    ? IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                          color: Colors.black,
                                        ),
                                        onPressed: () {
                                          final index = logs.indexOf(log);
                                          box.deleteAt(index);
                                        },
                                      )
                                    : null,
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.black,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddPage()),
            );
          },
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  String _getDurationHours(dynamic log) {
    if (log['start'] == null || log['end'] == null) return '未登録';
    final start = DateTime.tryParse(log['start']);
    final end = DateTime.tryParse(log['end']);
    if (start == null || end == null) return '未登録';
    final diffMinutes = end.difference(start).inMinutes;
    final hours = diffMinutes / 60;
    return hours.toStringAsFixed(1);
  }

  String _getTotalHours(List<dynamic> logs) {
    final totalMinutes = logs.fold<int>(0, (sum, log) {
      if (log['start'] == null || log['end'] == null) return sum;
      final start = DateTime.tryParse(log['start']);
      final end = DateTime.tryParse(log['end']);
      if (start == null || end == null) return sum;
      return sum + end.difference(start).inMinutes;
    });
    return (totalMinutes / 60).toStringAsFixed(1);
  }
}
