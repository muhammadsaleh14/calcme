// --- File: features\variables\presentation\bloc\variables_event.dart ---

import 'package:equatable/equatable.dart';

abstract class VariablesEvent extends Equatable {
  const VariablesEvent();
  @override
  List<Object?> get props => [];
}

class LoadVariables extends VariablesEvent {}

class AddVariable extends VariablesEvent {
  final String name;
  final double value;

  const AddVariable({required this.name, required this.value});
}

class DeleteVariable extends VariablesEvent {
  final String variableId;

  const DeleteVariable({required this.variableId});
}
