import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hotel_booking/bloc/hotel/hotel_event.dart';
import 'package:hotel_booking/bloc/hotel/hotel_state.dart';
import 'package:hotel_booking/models/hotel_model.dart';
import 'package:hotel_booking/repositories/hotel_repository.dart';

class HotelBloc extends Bloc<HotelEvent, HotelState> {
  final HotelRepository repository;

  HotelBloc({required this.repository}) : super(HotelInitial()) {
    on<LoadHotelsEvent>(_onLoadHotels);
    on<LoadMoreHotelsEvent>(_onLoadMoreHotels);
    on<SearchHotelsEvent>(_onSearchHotels);
    on<LoadMoreSearchResultsEvent>(_onLoadMoreSearchResults);
    on<RefreshHotelsEvent>(_onRefreshHotels);
    on<ClearSearchEvent>(_onClearSearch);
  }

  Future<void> _onLoadHotels(
    LoadHotelsEvent event,
    Emitter<HotelState> emit,
  ) async {
    emit(HotelLoading());
    try {
      final result = await repository.getHotels(page: 1, limit: 10);
      final hotels = result['hotels'] as List<Hotel>;
      final pagination = result['pagination'] as PaginationMeta;

      if (hotels.isEmpty) {
        emit(const HotelEmpty(message: 'No hotels available'));
      } else {
        emit(HotelLoaded(hotels: hotels, pagination: pagination));
      }
    } catch (e) {
      emit(HotelError(message: e.toString()));
    }
  }

  Future<void> _onLoadMoreHotels(
    LoadMoreHotelsEvent event,
    Emitter<HotelState> emit,
  ) async {
    if (state is HotelLoaded) {
      final currentState = state as HotelLoaded;
      
      if (!currentState.pagination.hasNextPage || currentState.isLoadingMore) {
        return;
      }

      emit(currentState.copyWith(isLoadingMore: true));

      try {
        final nextPage = currentState.pagination.currentPage + 1;
        final result = await repository.getHotels(page: nextPage, limit: 10);
        final newHotels = result['hotels'] as List<Hotel>;
        final newPagination = result['pagination'] as PaginationMeta;

        final allHotels = [...currentState.hotels, ...newHotels];
        emit(HotelLoaded(
          hotels: allHotels,
          pagination: newPagination,
          isLoadingMore: false,
        ));
      } catch (e) {
        emit(currentState.copyWith(isLoadingMore: false));
        emit(HotelError(message: e.toString()));
      }
    }
  }

  Future<void> _onSearchHotels(
    SearchHotelsEvent event,
    Emitter<HotelState> emit,
  ) async {
    if (event.query.isEmpty) {
      add(LoadHotelsEvent());
      return;
    }

    emit(HotelLoading());
    try {
      final result = await repository.searchHotels(
        query: event.query,
        page: 1,
        limit: 10,
        city: event.city,
        state: event.state,
        country: event.country,
      );

      final hotels = result['hotels'] as List<Hotel>;
      final pagination = result['pagination'] as PaginationMeta;

      if (hotels.isEmpty) {
        emit(HotelEmpty(message: 'No hotels found for "${event.query}"'));
      } else {
        emit(HotelSearchLoaded(
          hotels: hotels,
          pagination: pagination,
          query: event.query,
        ));
      }
    } catch (e) {
      emit(HotelError(message: e.toString()));
    }
  }

  Future<void> _onLoadMoreSearchResults(
    LoadMoreSearchResultsEvent event,
    Emitter<HotelState> emit,
  ) async {
    if (state is HotelSearchLoaded) {
      final currentState = state as HotelSearchLoaded;
      
      if (!currentState.pagination.hasNextPage || currentState.isLoadingMore) {
        return;
      }

      emit(currentState.copyWith(isLoadingMore: true));

      try {
        final nextPage = currentState.pagination.currentPage + 1;
        final result = await repository.searchHotels(
          query: event.query,
          page: nextPage,
          limit: 10,
          city: event.city,
          state: event.state,
          country: event.country,
        );

        final newHotels = result['hotels'] as List<Hotel>;
        final newPagination = result['pagination'] as PaginationMeta;

        final allHotels = [...currentState.hotels, ...newHotels];
        emit(HotelSearchLoaded(
          hotels: allHotels,
          pagination: newPagination,
          query: event.query,
          isLoadingMore: false,
        ));
      } catch (e) {
        emit(currentState.copyWith(isLoadingMore: false));
        emit(HotelError(message: e.toString()));
      }
    }
  }

  Future<void> _onRefreshHotels(
    RefreshHotelsEvent event,
    Emitter<HotelState> emit,
  ) async {
    add(LoadHotelsEvent());
  }

  Future<void> _onClearSearch(
    ClearSearchEvent event,
    Emitter<HotelState> emit,
  ) async {
    add(LoadHotelsEvent());
  }
}
