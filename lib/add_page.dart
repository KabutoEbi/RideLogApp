import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

class AddPage extends StatefulWidget {
  const AddPage({super.key});

  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  final TextEditingController _distanceController = TextEditingController();
  DateTime? _startDateTime;
  DateTime? _endDateTime;

  Future<void> pickDateTime({required bool isStart}) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (time == null) return;

    setState(() {
      final selected = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      if (isStart) {
        _startDateTime = selected;
      } else {
        _endDateTime = selected;
      }
    });
  }

  void save() {
    final box = Hive.box('rideLogs');
    final id = DateTime.now().toIso8601String();

    final distance = double.tryParse(_distanceController.text);
    if (distance == null || _startDateTime == null || _endDateTime == null)
      return;

    box.put(id, {
      'start': _startDateTime!.toIso8601String(),
      'end': _endDateTime!.toIso8601String(),
      'distance': distance,
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final startText = _startDateTime == null
        ? '未選択'
        : DateFormat('yyyy/MM/dd HH:mm').format(_startDateTime!);
    final endText = _endDateTime == null
        ? '未選択'
        : DateFormat('yyyy/MM/dd HH:mm').format(_endDateTime!);

    return Scaffold(
      appBar: AppBar(title: const Text('Add Ride Log')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _distanceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Distance (km)'),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: Text('開始: $startText')),
                ElevatedButton(
                  onPressed: () => pickDateTime(isStart: true),
                  child: const Text('開始日時選択'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: Text('終了: $endText')),
                ElevatedButton(
                  onPressed: () => pickDateTime(isStart: false),
                  child: const Text('終了日時選択'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: save, child: const Text('保存')),
          ],
        ),
      ),
    );
  }
}
