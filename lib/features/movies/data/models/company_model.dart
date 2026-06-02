class CompanyModel {
  final int id;
  final String name;
  final String logoPath;

  CompanyModel({
    required this.id,
    required this.name,
    required this.logoPath,
  });

  factory CompanyModel.fromJson(Map<String, dynamic> json) {
    return CompanyModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      logoPath: json['logo_path'] ?? '',
    );
  }
}
