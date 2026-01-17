class AtsProviderModel {
  final String id;
  final String name;
  final String authType;

  const AtsProviderModel({
    required this.id,
    required this.name,
    required this.authType,
  });

  factory AtsProviderModel.fromJson(Map<String, dynamic> json) {
    return AtsProviderModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      authType: (json['authType'] ?? 'oauth').toString(),
    );
  }
}
