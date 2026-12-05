import 'package:calorie_count_app/calorie_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses the Mifflin-St Jeor equation and activity factor', () {
    expect(
      estimateMaintenanceCalories(
        weightKg: 70,
        heightCm: 175,
        age: 30,
        sex: FormulaSex.male,
        activity: ActivityLevel.moderate,
      ),
      2556,
    );
    expect(
      estimateMaintenanceCalories(
        weightKg: 70,
        heightCm: 175,
        age: 30,
        sex: FormulaSex.female,
        activity: ActivityLevel.sedentary,
      ),
      1779,
    );
  });

  test('rejects invalid and unsupported measurements', () {
    for (final weight in [double.nan, double.infinity, 0.0, 301.0]) {
      expect(
        () => estimateMaintenanceCalories(
          weightKg: weight,
          heightCm: 175,
          age: 30,
          sex: FormulaSex.female,
          activity: ActivityLevel.light,
        ),
        throwsArgumentError,
      );
    }
    expect(
      () => estimateMaintenanceCalories(
        weightKg: 70,
        heightCm: 175,
        age: 17,
        sex: FormulaSex.male,
        activity: ActivityLevel.light,
      ),
      throwsArgumentError,
    );
  });
}
