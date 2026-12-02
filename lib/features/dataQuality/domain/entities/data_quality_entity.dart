import 'package:equatable/equatable.dart';

class SuggestionEntity extends Equatable {
  final String section;
  final String action;
  final String messageAr;

  const SuggestionEntity({
    required this.section,
    required this.action,
    required this.messageAr,
  });

  @override
  List<Object?> get props => [section, action, messageAr];
}

class DataQualityEntity extends Equatable {
  final int score;
  final Map<String, int> sections;
  final List<SuggestionEntity> suggestions;
  final bool numbersUnknown;

  const DataQualityEntity({
    required this.score,
    required this.sections,
    required this.suggestions,
    required this.numbersUnknown,
  });

  @override
  List<Object?> get props => [score, sections, suggestions, numbersUnknown];
}
