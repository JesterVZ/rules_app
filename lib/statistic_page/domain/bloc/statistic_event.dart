part of 'statistic_bloc.dart';

@immutable
sealed class StatisticsEvent {}

class LoadStatisticsEvent extends StatisticsEvent {}