import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    this.id,
    required this.institution,
    this.program = '',
    required this.startYear,
    this.endYear,
    this.website = '',
    this.description = '',
    this.starCount = 0,
    this.isStarred = false,
  });

  @JsonKey(includeToJson: false)
  final String? id;
  final String institution;
  @JsonKey(defaultValue: '')
  final String program;
  final int startYear;
  final int? endYear;
  @JsonKey(defaultValue: '')
  final String website;
  @JsonKey(defaultValue: '')
  final String description;
  @JsonKey(includeToJson: false, defaultValue: 0)
  final int starCount;
  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isStarred;

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}
