class JobModel {
  final String id;
  final String title;
  final String department;
  final String location;
  final String status;
  final String? atsId;

  const JobModel({
    required this.id,
    required this.title,
    required this.department,
    required this.location,
    required this.status,
    this.atsId,
  });

  factory JobModel.fromJson(Map<String, dynamic> json) {
    return JobModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Untitled').toString(),
      department: (json['department'] ?? 'N/A').toString(),
      location: (json['location'] ?? 'N/A').toString(),
      status: (json['status'] ?? 'open').toString(),
      atsId: json['atsId']?.toString(),
    );
  }
}
