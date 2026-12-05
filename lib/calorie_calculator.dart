enum FormulaSex { female, male }

enum ActivityLevel {
  sedentary('Sedentary', 'Little or no exercise', 1.2),
  light('Lightly active', 'Exercise 1-3 days a week', 1.375),
  moderate('Moderately active', 'Exercise 3-5 days a week', 1.55),
  active('Very active', 'Exercise 6-7 days a week', 1.725),
  extraActive('Extra active', 'Physical job or intense daily exercise', 1.9);

  const ActivityLevel(this.label, this.description, this.multiplier);
  final String label;
  final String description;
  final double multiplier;
}

int estimateMaintenanceCalories({
  required double weightKg,
  required double heightCm,
  required int age,
  required FormulaSex sex,
  required ActivityLevel activity,
}) {
  if (!weightKg.isFinite ||
      weightKg < 30 ||
      weightKg > 300 ||
      !heightCm.isFinite ||
      heightCm < 100 ||
      heightCm > 250 ||
      age < 18 ||
      age > 120) {
    throw ArgumentError('Measurements are outside the supported adult ranges.');
  }
  final basal =
      10 * weightKg +
      6.25 * heightCm -
      5 * age +
      (sex == FormulaSex.male ? 5 : -161);
  return (basal * activity.multiplier).round();
}
