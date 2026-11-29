class CampaignRequestModel {
  final String mainCategory;
  final String country;
  final String currency;
  final double unitPrice;
  final double unitCost;

  CampaignRequestModel({
    required this.mainCategory,
    this.country = 'EG',
    this.currency = 'EGP',
    required this.unitPrice,
    required this.unitCost,
  });

  Map<String, dynamic> toJson() => {
        'main_category': mainCategory,
        'country': country,
        'currency': currency,
        'unit_price': unitPrice,
        'unit_cost': unitCost,
      };
}
