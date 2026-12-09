class SavedPlace {
  const SavedPlace({
    this.id,
    required this.placeId,
    required this.name,
    required this.country,
    required this.category,
    this.visitDate = '',
    this.budget = 0,
    this.status = 'wishlist',
    this.rating = 0,
    this.notes = '',
    this.imageUrl = '',
  });

  final String? id;
  final String placeId;
  final String name;
  final String country;
  final String category;
  final String visitDate;
  final double budget;
  final String status;
  final int rating;
  final String notes;
  final String imageUrl;

  static num _number(Object? value) {
    if (value is num) return value;
    if (value is String) {
      return num.tryParse(value) ?? 0;
    }
    return 0;
  }

  factory SavedPlace.fromJson(Map<String, dynamic> json) {
    return SavedPlace(
      id: json['id']?.toString(),
      placeId: json['placeId']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      country: json['country'] as String? ?? '',
      category: json['category'] as String? ?? '',
      visitDate: json['visitDate'] as String? ?? '',
      budget: _number(json['budget']).toDouble(),
      status: json['status'] as String? ?? 'wishlist',
      rating: _number(json['rating']).toInt(),
      notes: json['notes'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toRequestJson() {
    return {
      'placeId': placeId,
      'name': name,
      'country': country,
      'category': category,
      'visitDate': visitDate,
      'budget': budget,
      'status': status,
      'rating': rating,
      'notes': notes,
      'imageUrl': imageUrl,
    };
  }
}
