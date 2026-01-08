import '../models/day_consumption.dart';
import 'profile_controller.dart';

class DayConsumptionController {
  DayConsumptionController({ProfileController? profileController})
      : this._(profileController ?? ProfileController());

  DayConsumptionController._(this._profileController)
      : _dailyConsumption = {},
        _selectedDate = _normalizeDate(DateTime.now()) {
    _ensureConsumptionFor(_selectedDate);
    _profileController.addListener(_handleProfileUpdated);
  }

  final ProfileController _profileController;
  final Map<DateTime, DayConsumption> _dailyConsumption;
  DateTime _selectedDate;

  static DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  DayConsumption _ensureConsumptionFor(DateTime date) {
    final normalizedDate = _normalizeDate(date);
    return _dailyConsumption.putIfAbsent(
      normalizedDate,
      () => DayConsumption(
        normalizedDate,
        0,
        _profileController.dailyGoalInLiters(),
      ),
    );
  }

  void _handleProfileUpdated() {
    final goal = _profileController.dailyGoalInLiters();
    for (final consumption in _dailyConsumption.values) {
      consumption.dayGoal = goal;
      if (consumption.consumption > consumption.dayGoal) {
        consumption.consumption = consumption.dayGoal;
      }
    }
  }

  void addConsumption(double consumption) {
    final selectedConsumption = _ensureConsumptionFor(_selectedDate);
    selectedConsumption.consumption += consumption;
    if (selectedConsumption.consumption > selectedConsumption.dayGoal) {
      selectedConsumption.consumption = selectedConsumption.dayGoal;
    }
  }

  double remainingToDrink() {
    final selectedConsumption = _ensureConsumptionFor(_selectedDate);
    if (selectedConsumption.consumption > selectedConsumption.dayGoal) {
      return 0;
    }
    return selectedConsumption.dayGoal - selectedConsumption.consumption;
  }

  DayConsumption getConsumption() {
    return _ensureConsumptionFor(_selectedDate);
  }

  DateTime getSelectedDate() {
    return _selectedDate;
  }

  void setSelectedDate(DateTime date) {
    _selectedDate = _normalizeDate(date);
    _ensureConsumptionFor(_selectedDate);
  }

  void goToPreviousDay() {
    setSelectedDate(_selectedDate.subtract(const Duration(days: 1)));
  }

  void goToNextDay() {
    setSelectedDate(_selectedDate.add(const Duration(days: 1)));
  }

  List<DayConsumption> getHistory({int? limit}) {
    final history = _dailyConsumption.values.toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    if (limit != null && history.length > limit) {
      return history.sublist(0, limit);
    }
    return history;
  }

  void dispose() {
    _profileController.removeListener(_handleProfileUpdated);
  }
}
