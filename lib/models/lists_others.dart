final List<double> gramWeightList = [
  50.00,
  100.0,
  200.0,
  300.0,
  400.0,
  500.0,
  600.0,
  700.0,
  800.0,
  900.0,
];
final List<double> kiloWeightList = [
  1.0,
  1.5,
  2.0,
  2.5,
  3,
  3.5,
  4.0,
  4.5,
  5.0,
  6.0,
  7.0,
  8.0,
  9.0,
  10.0,
];
final List<String> weightBasedList = ['g', 'kg'];

String formatWeight(double value) {
  if (value == value.truncateToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value.toString();
}
