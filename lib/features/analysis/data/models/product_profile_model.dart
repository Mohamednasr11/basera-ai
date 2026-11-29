class ProductProfileModel {
  final String productDescription;
  final String targetAudience;
  final String problemSolved;
  final String prototypeStatus;

  ProductProfileModel({
    required this.productDescription,
    required this.targetAudience,
    required this.problemSolved,
    required this.prototypeStatus,
  });

  Map<String, dynamic> toJson() => {
        'product_description': productDescription,
        'target_audience': targetAudience,
        'problem_solved': problemSolved,
        'prototype_status': prototypeStatus,
      };
}
