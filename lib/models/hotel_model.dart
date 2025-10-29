import 'package:equatable/equatable.dart';

class Hotel extends Equatable {
  final String id;
  final String name;
  final String city;
  final String state;
  final String country;
  final String address;
  final double rating;
  final double price;
  final String currency;
  final String imageUrl;
  final String description;
  final List<String> amenities;

  const Hotel({
    required this.id,
    required this.name,
    required this.city,
    required this.state,
    required this.country,
    required this.address,
    required this.rating,
    required this.price,
    this.currency = 'INR',
    required this.imageUrl,
    required this.description,
    this.amenities = const [],
  });

  factory Hotel.fromJson(Map<String, dynamic> json) {
    // Extract nested address
    final addressJson = json['propertyAddress'] ?? {};
    
    // Extract price
    final priceJson = json['staticPrice'] ?? {};
    
    // Extract rating from Google reviews
    final reviewJson = json['googleReview'] ?? {};
    final reviewData = reviewJson['data'] ?? {};
    
    // Extract amenities from policies
    List<String> amenities = [];
    final policiesData = json['propertyPoliciesAndAmmenities']?['data'] ?? {};
    if (policiesData['freeWifi'] == true) amenities.add('Free WiFi');
    if (policiesData['freeCancellation'] == true) amenities.add('Free Cancellation');
    if (policiesData['payAtHotel'] == true) amenities.add('Pay at Hotel');
    if (policiesData['payNow'] == true) amenities.add('Pay Now');
    if (policiesData['coupleFriendly'] == true) amenities.add('Couple Friendly');
    if (policiesData['suitableForChildren'] == true) amenities.add('Child Friendly');
    if (policiesData['bachularsAllowed'] == true) amenities.add('Bachelors Allowed');
    if (policiesData['petsAllowed'] == true) amenities.add('Pets Allowed');

    return Hotel(
      id: json['propertyCode'] ?? '',
      name: json['propertyName'] ?? '',
      city: addressJson['city'] ?? '',
      state: addressJson['state'] ?? '',
      country: addressJson['country'] ?? '',
      address: addressJson['street'] ?? '',
      rating: (reviewJson['reviewPresent'] == true)
          ? (reviewData['overallRating'] ?? 0).toDouble()
          : 0.0,
      price: (priceJson['amount'] ?? 0).toDouble(),
      currency: priceJson['currencySymbol'] ?? 'INR',
      imageUrl: json['propertyImage'] ?? '',
      description: json['propertyType'] ?? '',
      amenities: amenities,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'city': city,
      'state': state,
      'country': country,
      'address': address,
      'rating': rating,
      'price': price,
      'currency': currency,
      'image_url': imageUrl,
      'description': description,
      'amenities': amenities,
    };
  }

  @override
  List<Object?> get props => [
        id, name, city, state, country, address,
        rating, price, currency, imageUrl, description, amenities,
      ];
}

class PaginationMeta extends Equatable {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;
  final bool hasNextPage;
  final bool hasPreviousPage;

  const PaginationMeta({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
    required this.hasNextPage,
    required this.hasPreviousPage,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    final currentPage = json['current_page'] ?? json['currentPage'] ?? 1;
    final totalPages = json['total_pages'] ?? json['totalPages'] ?? 1;

    return PaginationMeta(
      currentPage: currentPage,
      totalPages: totalPages,
      totalItems: json['total_items'] ?? json['totalItems'] ?? 0,
      itemsPerPage: json['items_per_page'] ?? json['itemsPerPage'] ?? 10,
      hasNextPage: currentPage < totalPages,
      hasPreviousPage: currentPage > 1,
    );
  }

  @override
  List<Object?> get props => [
        currentPage, totalPages, totalItems, itemsPerPage, hasNextPage, hasPreviousPage,
      ];
}
