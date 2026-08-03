class ReadingProgressModel {
  const ReadingProgressModel({
    required this.progressId,
    required this.loanId,
    required this.progressPercentage,
    required this.lastPosition,
    required this.updatedAt,
  });

  final String progressId;
  final String loanId;
  final double progressPercentage;
  final String lastPosition;
  final DateTime updatedAt;

  factory ReadingProgressModel.fromJson(Map<String, dynamic> json) {
    return ReadingProgressModel(
      progressId: json['progress_id'].toString(),
      loanId: json['loan_id'].toString(),
      progressPercentage: (json['progress_percentage'] as num).toDouble(),
      lastPosition: json['last_position'].toString(),
      updatedAt: DateTime.parse(json['updated_at'].toString()),
    );
  }

  Map<String, dynamic> toJson() => {
    'progress_id': progressId,
    'loan_id': loanId,
    'progress_percentage': progressPercentage,
    'last_position': lastPosition,
    'updated_at': updatedAt.toIso8601String(),
  };
}
