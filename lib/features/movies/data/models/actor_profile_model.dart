class ActorProfileModel {
  final String biography;
  final String? birthday;
  final String? placeOfBirth;
  final String? knownForDepartment;
  final String? profilePath;
  final String? deathday;

  const ActorProfileModel({
    required this.biography,
    this.birthday,
    this.placeOfBirth,
    this.knownForDepartment,
    this.profilePath,
    this.deathday,
  });

  factory ActorProfileModel.fromJson(Map<String, dynamic> json) {
    return ActorProfileModel(
      biography: json['biography'] as String? ?? '',
      birthday: json['birthday'] as String?,
      placeOfBirth: json['place_of_birth'] as String?,
      knownForDepartment: json['known_for_department'] as String?,
      profilePath: json['profile_path'] as String?,
      deathday: json['deathday'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'biography': biography,
      'birthday': birthday,
      'place_of_birth': placeOfBirth,
      'known_for_department': knownForDepartment,
      'profile_path': profilePath,
      'deathday': deathday,
    };
  }
}
