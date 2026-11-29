import 'package:equatable/equatable.dart';

class Campaign extends Equatable {
  final String projectName;
  final String mainCategory;
  final String projectStage;
  final String currency;
  final double unitPrice;
  final double unitCost;

  const Campaign({
    required this.projectName,
    required this.mainCategory,
    required this.projectStage,
    this.currency = 'EGP',
    this.unitPrice = 0.0,
    this.unitCost = 0.0,
  });

  @override
  List<Object?> get props => [projectName, mainCategory, projectStage, currency, unitPrice, unitCost];
}
