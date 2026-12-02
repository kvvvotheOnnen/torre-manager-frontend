import 'package:equatable/equatable.dart';

class ResumenAlicuotas extends Equatable {
  const ResumenAlicuotas({required this.total, required this.valido});

  final double total;
  final bool valido;

  @override
  List<Object?> get props => [total, valido];
}
