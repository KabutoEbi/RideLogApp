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
  DateTime? _startDate;
  TimeOfDay? _startTime;
  DateTime? _endDate;
  TimeOfDay? _endTime;

  Future<void> pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (date == null) return;
    setState(() {
      if (isStart) {
        _startDate = date;
        _endDate = date;
      } else {
        _endDate = date;
      }
    });
  }

  Future<void> pickTime({required bool isStart}) async {
    final now = TimeOfDay.now();
    final time = await showTimePicker(context: context, initialTime: now);
    if (time == null) return;
    setState(() {
      if (isStart) {
        _startTime = time;
      } else {
        _endTime = time;
      }
    });
  }

  void save() {
    final distanceText = _distanceController.text;
    if (distanceText.isEmpty) {
      showError('距離を入力してください');
      return;
    }
    final distance = double.tryParse(distanceText);
    if (distance == null) {
      showError('距離は半角数字で入力してください');
      return;
    }
    if (distance < 0) {
      showError('距離は0以上で入力してください');
      return;
    }

    if (_startDate == null ||
        _startTime == null ||
        _endDate == null ||
        _endTime == null) {
      showError('開始・終了の日時をすべて入力してください');
      return;
    }
    final startDateTime = DateTime(
      _startDate!.year,
      _startDate!.month,
      _startDate!.day,
      _startTime!.hour,
      _startTime!.minute,
    );
    final endDateTime = DateTime(
      _endDate!.year,
      _endDate!.month,
      _endDate!.day,
      _endTime!.hour,
      _endTime!.minute,
    );
    if (endDateTime.isBefore(startDateTime)) {
      showError('終了日時は開始日時より後にしてください');
      return;
    }

    final box = Hive.box('rideLogs');
    final id = DateTime.now().toIso8601String();
    box.put(id, {
      'start': startDateTime.toIso8601String(),
      'end': endDateTime.toIso8601String(),
      'distance': distance,
    });

    Navigator.pop(context);
  }

  void showError(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('エラー'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final startText = _startDate == null || _startTime == null
        ? '未選択'
        : DateFormat('yyyy/MM/dd HH:mm').format(
            DateTime(
              _startDate!.year,
              _startDate!.month,
              _startDate!.day,
              _startTime!.hour,
              _startTime!.minute,
            ),
          );
    final endText = _endDate == null || _endTime == null
        ? '未選択'
        : DateFormat('yyyy/MM/dd HH:mm').format(
            DateTime(
              _endDate!.year,
              _endDate!.month,
              _endDate!.day,
              _endTime!.hour,
              _endTime!.minute,
            ),
          );

    return Scaffold(
      appBar: AppBar(title: const Text('走行データを追加')),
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
                Expanded(
                  child: Text(
                    '開始日: ${_startDate == null ? '未選択' : DateFormat('yyyy/MM/dd').format(_startDate!)}',
                  ),
                ),
                ElevatedButton(
                  style: customButtonStyle,
                  onPressed: () => pickDate(isStart: true),
                  child: const Text('選択'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '開始時刻: ${_startTime == null ? '未選択' : _startTime!.format(context)}',
                  ),
                ),
                ElevatedButton(
                  style: customButtonStyle,
                  onPressed: () => pickTime(isStart: true),
                  child: const Text('選択'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '終了日: ${_endDate == null ? '未選択' : DateFormat('yyyy/MM/dd').format(_endDate!)}',
                  ),
                ),
                ElevatedButton(
                  style: customButtonStyle,
                  onPressed: () => pickDate(isStart: false),
                  child: const Text('選択'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '終了時刻: ${_endTime == null ? '未選択' : _endTime!.format(context)}',
                  ),
                ),
                ElevatedButton(
                  style: customButtonStyle,
                  onPressed: () => pickTime(isStart: false),
                  child: const Text('選択'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: customButtonStyle,
              onPressed: save,
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }

  final ButtonStyle customButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: Colors.black,
    foregroundColor: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    textStyle: const TextStyle(fontWeight: FontWeight.bold),
  );
}
