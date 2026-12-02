import '../../domain/entities/data_quality_entity.dart';

class SuggestionModel extends SuggestionEntity {
  const SuggestionModel({
    required super.section,
    required super.action,
    required super.messageAr,
  });

  factory SuggestionModel.fromJson(Map<String, dynamic> json) {
    return SuggestionModel(
      section: json['section'] ?? '',
      action: json['action'] ?? '',
      messageAr: json['message_ar'] ?? json['action'] ?? '',
    );
  }
}

class DataQualityModel extends DataQualityEntity {
  const DataQualityModel({
    required super.score,
    required super.sections,
    required super.suggestions,
    required super.numbersUnknown,
  });

  factory DataQualityModel.fromJson(Map<String, dynamic> json) {
    final rawData = (json['data'] as Map<String, dynamic>?) ?? json;
    final secMap = (rawData['sections'] as Map<String, dynamic>?) ?? {};
    final sections = secMap.map((k, v) => MapEntry(k, (v as num).toInt()));
    final suggList = (rawData['suggestions'] as List<dynamic>?) ?? [];
    return DataQualityModel(
      score: (rawData['score'] as num?)?.toInt() ?? 55,
      sections: sections,
      suggestions: suggList.map((e) => SuggestionModel.fromJson(e as Map<String, dynamic>)).toList(),
      numbersUnknown: rawData['numbers_unknown'] ?? false,
    );
  }
}
