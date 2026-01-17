class EventModel {
  final String id;
  final String type;
  final String createdAt;

  const EventModel({
    required this.id,
    required this.type,
    required this.createdAt,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: (json['id'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
    );
  }
}
