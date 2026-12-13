import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Accelerometer z readings. A provider so tests can fake the sensor.
final charadesTiltSourceProvider = Provider<Stream<double> Function()>(
  (ref) =>
      () => accelerometerEventStream(
        samplingPeriod: SensorInterval.gameInterval,
      ).map((event) => event.z),
);
