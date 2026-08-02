enum RecurrencePeriod {
  daily,
  weekly,
  monthly,
  annual;

  String get label {
    switch (this) {
      case RecurrencePeriod.daily:   return 'Daily';
      case RecurrencePeriod.weekly:  return 'Weekly';
      case RecurrencePeriod.monthly: return 'Monthly';
      case RecurrencePeriod.annual:  return 'Annual';
    }
  }

  String get shortLabel {
    switch (this) {
      case RecurrencePeriod.daily:   return 'Day';
      case RecurrencePeriod.weekly:  return 'Week';
      case RecurrencePeriod.monthly: return 'Month';
      case RecurrencePeriod.annual:  return 'Year';
    }
  }
}
