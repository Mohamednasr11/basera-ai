import '../../domain/entities/field_catalog_entity.dart';

class FieldItemModel extends FieldItemEntity {
  const FieldItemModel({
    required super.id,
    required super.arabicLabel,
    required super.mappedCategory,
    required super.mappingNote,
  });

  factory FieldItemModel.fromJson(Map<String, dynamic> json) {
    return FieldItemModel(
      id: json['id'] ?? '',
      arabicLabel: json['arabic_label'] ?? '',
      mappedCategory: json['mapped_category'] ?? '',
      mappingNote: json['mapping_note'] ?? '',
    );
  }
}

class FieldCatalogModel extends FieldCatalogEntity {
  const FieldCatalogModel({required super.fields});

  factory FieldCatalogModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'] as Map<String, dynamic>?;
    final list = (rawData?['fields'] as List<dynamic>?) ?? [];
    return FieldCatalogModel(
      fields: list.map((e) => FieldItemModel.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}
