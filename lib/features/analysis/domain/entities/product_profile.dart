import 'package:equatable/equatable.dart';

class ProductProfileEntity extends Equatable {
  final String productDescription;
  final String targetAudience;
  final String problemSolved;
  final String prototypeStatus;

  const ProductProfileEntity({
    required this.productDescription,
    required this.targetAudience,
    required this.problemSolved,
    required this.prototypeStatus,
  });

  @override
  List<Object?> get props => [productDescription, targetAudience, problemSolved, prototypeStatus];
}
