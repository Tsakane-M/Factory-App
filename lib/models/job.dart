class JobModel {
  const JobModel({
    required this.id,
    required this.name,
    this.description,
  });

  final String id;
  final String name;
  final String? description;
}

JobModel jobModelFromJson(Map<String, Object?> json) {
  final String id = (json['id'] ?? '') as String;
  final String name = (json['name'] ?? '') as String;
  final String? description = json['description'] as String?;
  return JobModel(
    id: id,
    name: name,
    description: description,
  );
}

