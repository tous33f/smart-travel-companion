class Place {
  final String id;
  final String name;
  final String country;
  final String imageUrl;
  final bool isFavorite;

  const Place({
    required this.id,
    required this.name,
    required this.country,
    required this.imageUrl,
    this.isFavorite = false,
  });

  Place copyWith({
    String? id,
    String? name,
    String? country,
    String? imageUrl,
    bool? isFavorite,
  }) {
    return Place(
      id: id ?? this.id,
      name: name ?? this.name,
      country: country ?? this.country,
      imageUrl: imageUrl ?? this.imageUrl,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  factory Place.fromTeleport({
    required String slug,
    required String name,
    required String country,
    required String imageUrl,
  }) {
    return Place(
      id: slug,
      name: name,
      country: country,
      imageUrl: imageUrl,
    );
  }
}
