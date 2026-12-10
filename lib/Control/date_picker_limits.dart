/// Date range shared by every date picker in the app.
///
/// `showDatePicker` asserts that its initial date (today by default) lies
/// between `firstDate` and `lastDate`, so these must never be hard-coded to a
/// year that will eventually be in the past.
final DateTime kFirstPickableDate = DateTime(2000);
final DateTime kLastPickableDate = DateTime(2100, 12, 31);

/// Returns [date] if it is within the pickable range, otherwise today.
DateTime initialPickerDate(DateTime? date) {
  if (date == null ||
      date.isBefore(kFirstPickableDate) ||
      date.isAfter(kLastPickableDate)) {
    return DateTime.now();
  }
  return date;
}
