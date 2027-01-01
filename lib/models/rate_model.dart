class RateModel {
  const RateModel({required this.limit, required this.remaining, this.reset});

  final int limit;
  final int remaining;

  /// Unix time, in seconds, when the limit resets.
  final int? reset;

  factory RateModel.fromJson(Map<String, dynamic> json) => RateModel(
    limit: json['limit'] as int? ?? 60,
    remaining: json['remaining'] as int? ?? 0,
    reset: json['reset'] as int?,
  );
}
