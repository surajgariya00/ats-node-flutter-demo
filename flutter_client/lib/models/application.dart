class ApplicationModel {
  final String id;
  final String jobId;
  final String candidateId;
  final String stage;
  final String createdAt;
  final String? jobTitle;
  final String? candidateName;
  final String? candidateEmail;

  const ApplicationModel({
    required this.id,
    required this.jobId,
    required this.candidateId,
    required this.stage,
    required this.createdAt,
    this.jobTitle,
    this.candidateName,
    this.candidateEmail,
  });

  factory ApplicationModel.fromJson(Map<String, dynamic> json) {
    return ApplicationModel(
      id: (json['id'] ?? '').toString(),
      jobId: (json['jobId'] ?? '').toString(),
      candidateId: (json['candidateId'] ?? '').toString(),
      stage: (json['stage'] ?? 'Applied').toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
      jobTitle: json['jobTitle']?.toString(),
      candidateName: json['candidateName']?.toString(),
      candidateEmail: json['candidateEmail']?.toString(),
    );
  }
}
