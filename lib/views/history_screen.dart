import 'package:flutter/material.dart';
import 'package:half_full/utils/conversion.dart';
import '../controllers/day_consumption_controller.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.controller});

  final DayConsumptionController controller;

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    final history = controller.getHistory();
    final selectedDate = controller.getSelectedDate();
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
      ),
      body: history.isEmpty
          ? const Center(
              child: Text('No history yet.'),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: history.length,
              separatorBuilder: (_, __) => const Divider(height: 16),
              itemBuilder: (context, index) {
                final day = history[index];
                final isSelected =
                    day.dateTime.year == selectedDate.year &&
                        day.dateTime.month == selectedDate.month &&
                        day.dateTime.day == selectedDate.day;
                return ListTile(
                  title: Text(_formatDate(day.dateTime)),
                  subtitle: Text(
                    '${formatNumberToLiter(day.consumption)} / '
                    '${formatNumberToLiter(day.dayGoal)}',
                  ),
                  trailing:
                      isSelected ? const Icon(Icons.check_circle) : null,
                );
              },
            ),
    );
  }
}
