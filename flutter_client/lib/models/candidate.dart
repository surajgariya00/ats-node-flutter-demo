class CandidateModel {
  final String id;
  final String name;
  final String email;
  final String stage;

  const CandidateModel({
    required this.id,
    required this.name,
    required this.email,
    required this.stage,
  });

  factory CandidateModel.fromJson(Map<String, dynamic> json) {
    return CandidateModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      stage: (json['stage'] ?? 'Applied').toString(),
    );
  }
}
