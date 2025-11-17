import 'package:equatable/equatable.dart';

class Variable extends Equatable {
  final String id;
  final String name;
  final double currentValue;

  const Variable({
    required this.id,
    required this.name,
    required this.currentValue,
  });

  @override
  List<Object?> get props => [id, name, currentValue];
}
