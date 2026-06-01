import 'package:equatable/equatable.dart';

class SafetySettings extends Equatable {
  final bool isCrashDetectionEnabled;
  final double sensitivity; // 1.0 to 10.0 (G-force threshold)

  const SafetySettings({
    this.isCrashDetectionEnabled = true,
    this.sensitivity = 5.0,
  });

  SafetySettings copyWith({
    bool? isCrashDetectionEnabled,
    double? sensitivity,
  }) {
    return SafetySettings(
      isCrashDetectionEnabled: isCrashDetectionEnabled ?? this.isCrashDetectionEnabled,
      sensitivity: sensitivity ?? this.sensitivity,
    );
  }

  @override
  List<Object?> get props => [isCrashDetectionEnabled, sensitivity];
}
