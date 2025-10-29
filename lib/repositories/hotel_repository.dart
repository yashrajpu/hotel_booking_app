import 'package:hotel_booking/models/hotel_model.dart';
import 'package:hotel_booking/services/api_service.dart';

class HotelRepository {
  final ApiService apiService;

  HotelRepository({required this.apiService});

  Future<Map<String, dynamic>> getHotels({int page = 1, int limit = 10}) async {
    try {
      final response = await apiService.getHotels(limit: limit);

      // MyTravaly returns hotel list inside data array directly
      final data = response.data;

      List<Hotel> hotels = [];
      PaginationMeta? pagination;

      if (data is Map<String, dynamic>) {
        final hotelsData = data['data'] ?? data['hotels'] ?? data['results'] ?? [];
        hotels = (hotelsData as List).map((json) => Hotel.fromJson(json)).toList();

        // MyTravaly doesn't provide pagination meta, so default values
        pagination = PaginationMeta(
          currentPage: page,
          totalPages: 1,
          totalItems: hotels.length,
          itemsPerPage: limit,
          hasNextPage: false,
          hasPreviousPage: false,
        );
      } else if (data is List) {
        hotels = data.map((json) => Hotel.fromJson(json)).toList();
        pagination = PaginationMeta(
          currentPage: page,
          totalPages: 1,
          totalItems: hotels.length,
          itemsPerPage: limit,
          hasNextPage: false,
          hasPreviousPage: false,
        );
      }

      return {
        'hotels': hotels,
        'pagination': pagination,
      };
    } catch (e) {
      throw Exception('Failed to load hotels: $e');
    }
  }

  Future<Map<String, dynamic>> searchHotels({
    required String query,
    int page = 1,
    int limit = 10,
    String? city,
    String? state,
    String? country,
  }) async {
    try {
      final response = await apiService.searchHotels(
        query: query,
        // page: page,
        limit: limit,
        // city: city,
        // state: state,
        // country: country,
      );

      final data = response.data;

      List<Hotel> hotels = [];
      PaginationMeta? pagination;

      if (data is Map<String, dynamic>) {
        final hotelsData = data['data'] ?? data['hotels'] ?? data['results'] ?? [];
        hotels = (hotelsData as List).map((json) => Hotel.fromJson(json)).toList();

        pagination = PaginationMeta(
          currentPage: page,
          totalPages: (hotels.length / limit).ceil(),
          totalItems: hotels.length,
          itemsPerPage: limit,
          hasNextPage: hotels.length >= limit,
          hasPreviousPage: page > 1,
        );
      } else if (data is List) {
        hotels = data.map((json) => Hotel.fromJson(json)).toList();
        pagination = PaginationMeta(
          currentPage: page,
          totalPages: (hotels.length / limit).ceil(),
          totalItems: hotels.length,
          itemsPerPage: limit,
          hasNextPage: hotels.length >= limit,
          hasPreviousPage: page > 1,
        );
      }

      return {
        'hotels': hotels,
        'pagination': pagination,
      };
    } catch (e) {
      throw Exception('Failed to search hotels: $e');
    }
  }
}
