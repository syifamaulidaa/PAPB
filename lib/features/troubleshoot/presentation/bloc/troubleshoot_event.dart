// lib/features/troubleshoot/presentation/bloc/troubleshoot_event.dart
part of 'troubleshoot_bloc.dart';

abstract class TroubleshootEvent extends Equatable {
  const TroubleshootEvent();
  @override
  List<Object> get props => [];
}

class TroubleshootLoadAll extends TroubleshootEvent {}

class TroubleshootSearch extends TroubleshootEvent {
  final String query;
  const TroubleshootSearch({required this.query});
  @override
  List<Object> get props => [query];
}

class TroubleshootConsultAi extends TroubleshootEvent {
  final String symptomDescription;
  const TroubleshootConsultAi({required this.symptomDescription});
  @override
  List<Object> get props => [symptomDescription];
}

class TroubleshootResetChat extends TroubleshootEvent {}