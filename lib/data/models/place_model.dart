class Place {
  final String id;
  final String name;
  final String country;
  final String imageUrl;
  final String description;
  final bool isFavorite;

  const Place({
    required this.id,
    required this.name,
    required this.country,
    required this.imageUrl,
    this.description = '',
    this.isFavorite = false,
  });

  Place copyWith({
    String? id,
    String? name,
    String? country,
    String? imageUrl,
    String? description,
    bool? isFavorite,
  }) {
    return Place(
      id: id ?? this.id,
      name: name ?? this.name,
      country: country ?? this.country,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  factory Place.fromTeleport({
    required String slug,
    required String name,
    required String country,
    required String imageUrl,
    String description = '',
  }) {
    return Place(
      id: slug,
      name: name,
      country: country,
      imageUrl: imageUrl,
      description: description,
    );
  }
}
