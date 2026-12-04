abstract final class FieldCatalogHelper {
  static const Map<String, String> _fieldTitles = {
    'supplements': 'المكملات والتغذية',
    'sportswear': 'الملابس الرياضية',
    'gym_equipment': 'معدات الجيم',
    'fitness_accessories': 'إكسسوارات اللياقة',
    'fitness_store': 'متجر لياقة بدنية',
    'new_idea': 'فكرة مشروع جديدة',
  };

  static String getFieldTitle(String? fieldId) {
    if (fieldId == null || fieldId.isEmpty) {
      return 'مشروع بدون مجال';
    }
    return _fieldTitles[fieldId] ?? fieldId;
  }
}
