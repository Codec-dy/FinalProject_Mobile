class VehicleVisualization {
  final bool success;
  final String make;
  final String model;
  final int year;
  final String? generation;
  final String? modelUrl;
  final bool watermarked;
  final bool fallback;

  VehicleVisualization({
    required this.success,
    required this.make,
    required this.model,
    required this.year,
    this.generation,
    this.modelUrl,
    this.watermarked = false,
    this.fallback = false,
  });

  factory VehicleVisualization.fromJson(Map<String, dynamic> json) {
    return VehicleVisualization(
      success: json['success'] ?? false,
      make: json['make'] ?? '',
      model: json['model'] ?? '',
      year: json['year'] ?? 0,
      generation: json['generation'],
      modelUrl: json['model_url'],
      watermarked: json['watermarked'] ?? false,
      fallback: json['fallback'] ?? false,
    );
  }
}