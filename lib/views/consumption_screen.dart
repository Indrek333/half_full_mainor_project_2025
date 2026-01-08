import 'package:flutter/material.dart';
import 'package:half_full/utils/conversion.dart';
import 'package:provider/provider.dart';
import '../controllers/day_consumption_controller.dart';
import '../controllers/profile_controller.dart';
import 'bottle_view/water_bottle.dart';
import 'history_screen.dart';
import 'profile_screen.dart';

class ConsumptionScreen extends StatefulWidget {
  const ConsumptionScreen({super.key});

  @override
  State<StatefulWidget> createState() {
    return ConsumptionScreenState();
  }
}

class ConsumptionScreenState extends State<ConsumptionScreen> {
  late DayConsumptionController _controller;
  final GlobalKey<WaterBottleState> _bottleKey = GlobalKey();
  ProfileController? _profileController;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _profileController = Provider.of<ProfileController>(context, listen: false)
      ..addListener(_handleProfileChange);
    _controller =
        DayConsumptionController(profileController: _profileController);
    _initialized = true;
    _handleProfileChange();
  }

  @override
  void dispose() {
    _profileController?.removeListener(_handleProfileChange);
    _controller.dispose();
    super.dispose();
  }

  void _handleAdd(double amount) {
    setState(() {
      final remaining = _controller.remainingToDrink();
      if (remaining == 0) {
        return;
      }
      final bottleLevel = amount / remaining;
      _controller.addConsumption(amount);
      _bottleKey.currentState?.addWater(bottleLevel);
    });
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  void _syncBottleWithCurrentDay() {
    final consumption = _controller.getConsumption();
    final ratio = consumption.dayGoal == 0
        ? 0.0
        : consumption.consumption / consumption.dayGoal;
    _bottleKey.currentState?.setLevel(ratio);
  }

  void _handleProfileChange() {
    _syncBottleWithCurrentDay();
    setState(() {});
  }

  void _goToPreviousDay() {
    setState(() {
      _controller.goToPreviousDay();
      _syncBottleWithCurrentDay();
    });
  }

  void _goToNextDay() {
    setState(() {
      _controller.goToNextDay();
      _syncBottleWithCurrentDay();
    });
  }

  Future<void> _openProfile() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
  }

  Future<void> _openHistory() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HistoryScreen(controller: _controller),
      ),
    );
  }

  Widget _buildAddButton(double amount) {
    return ElevatedButton(
      onPressed: () => _handleAdd(amount),
      child: Text("Add ${formatNumberToLiter(amount)}"),
    );
  }

  Widget _buildHistorySection() {
    final history = _controller.getHistory(limit: 7);
    final selectedDate = _controller.getSelectedDate();
    if (history.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'History',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            TextButton(
              onPressed: _openHistory,
              child: const Text('View all'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final day in history)
          Text(
            '${_formatDate(day.dateTime)}: '
            '${formatNumberToLiter(day.consumption)} / '
            '${formatNumberToLiter(day.dayGoal)}',
            style: _isSameDay(day.dateTime, selectedDate)
                ? Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    )
                : Theme.of(context).textTheme.bodyMedium,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Half Full"),
        actions: [
          IconButton(
            onPressed: _openProfile,
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profile',
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: _goToPreviousDay,
                    icon: const Icon(Icons.chevron_left),
                    tooltip: 'Previous day',
                  ),
                  Column(
                    children: [
                      Text(
                        'Selected day',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(_formatDate(_controller.getSelectedDate())),
                    ],
                  ),
                  IconButton(
                    onPressed: _goToNextDay,
                    icon: const Icon(Icons.chevron_right),
                    tooltip: 'Next day',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              WaterBottle(
                key: _bottleKey,
                width: 120,
                height: 260,
              ),
              Text(
                formatNumberToLiter(_controller.getConsumption().consumption),
              ),
              const Text("Remaining to drink for the day:"),
              Text(formatNumberToLiter(_controller.remainingToDrink())),
              Text(
                "Today's goal: ${formatNumberToLiter(_controller.getConsumption().dayGoal)}",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildAddButton(0.25),
                  _buildAddButton(0.5),
                ],
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildHistorySection(),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
