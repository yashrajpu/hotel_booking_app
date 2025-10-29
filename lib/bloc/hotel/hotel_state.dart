import 'package:equatable/equatable.dart';
import 'package:hotel_booking/models/hotel_model.dart';

abstract class HotelState extends Equatable {
  const HotelState();

  @override
  List<Object?> get props => [];
}

class HotelInitial extends HotelState {}

class HotelLoading extends HotelState {}

class HotelLoaded extends HotelState {
  final List<Hotel> hotels;
  final PaginationMeta pagination;
  final bool isLoadingMore;

  const HotelLoaded({
    required this.hotels,
    required this.pagination,
    this.isLoadingMore = false,
  });

  HotelLoaded copyWith({
    List<Hotel>? hotels,
    PaginationMeta? pagination,
    bool? isLoadingMore,
  }) {
    return HotelLoaded(
      hotels: hotels ?? this.hotels,
      pagination: pagination ?? this.pagination,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [hotels, pagination, isLoadingMore];
}

class HotelSearchLoaded extends HotelState {
  final List<Hotel> hotels;
  final PaginationMeta pagination;
  final String query;
  final bool isLoadingMore;

  const HotelSearchLoaded({
    required this.hotels,
    required this.pagination,
    required this.query,
    this.isLoadingMore = false,
  });

  HotelSearchLoaded copyWith({
    List<Hotel>? hotels,
    PaginationMeta? pagination,
    String? query,
    bool? isLoadingMore,
  }) {
    return HotelSearchLoaded(
      hotels: hotels ?? this.hotels,
      pagination: pagination ?? this.pagination,
      query: query ?? this.query,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [hotels, pagination, query, isLoadingMore];
}

class HotelError extends HotelState {
  final String message;

  const HotelError({required this.message});

  @override
  List<Object?> get props => [message];
}

class HotelEmpty extends HotelState {
  final String message;

  const HotelEmpty({this.message = 'No hotels found'});

  @override
  List<Object?> get props => [message];
}
