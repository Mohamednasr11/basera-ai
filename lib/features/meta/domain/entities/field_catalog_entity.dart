import 'package:equatable/equatable.dart';

class FieldItemEntity extends Equatable {
  final String id;
  final String arabicLabel;
  final String mappedCategory;
  final String mappingNote;

  const FieldItemEntity({
    required this.id,
    required this.arabicLabel,
    required this.mappedCategory,
    required this.mappingNote,
  });

  @override
  List<Object?> get props => [id, arabicLabel, mappedCategory, mappingNote];
}

class FieldCatalogEntity extends Equatable {
  final List<FieldItemEntity> fields;
  final String modelName;
  final String modelVersion;
  final List<String> limitations;
  final Map<String, dynamic> disclaimer;

  const FieldCatalogEntity({
    required this.fields,
    this.modelName = 'logistic_regression',
    this.modelVersion = '2.0.0',
    this.limitations = const [],
    this.disclaimer = const {},
  });

  @override
  List<Object?> get props => [fields, modelName, modelVersion, limitations, disclaimer];
}
