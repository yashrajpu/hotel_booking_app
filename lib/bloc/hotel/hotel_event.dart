import 'package:equatable/equatable.dart';

abstract class HotelEvent extends Equatable {
  const HotelEvent();

  @override
  List<Object?> get props => [];
}

class LoadHotelsEvent extends HotelEvent {}

class LoadMoreHotelsEvent extends HotelEvent {}

class SearchHotelsEvent extends HotelEvent {
  final String query;
  final String? city;
  final String? state;
  final String? country;

  const SearchHotelsEvent({
    required this.query,
    this.city,
    this.state,
    this.country,
  });

  @override
  List<Object?> get props => [query, city, state, country];
}

class LoadMoreSearchResultsEvent extends HotelEvent {
  final String query;
  final String? city;
  final String? state;
  final String? country;

  const LoadMoreSearchResultsEvent({
    required this.query,
    this.city,
    this.state,
    this.country,
  });

  @override
  List<Object?> get props => [query, city, state, country];
}

class RefreshHotelsEvent extends HotelEvent {}

class ClearSearchEvent extends HotelEvent {}
