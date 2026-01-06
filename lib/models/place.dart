class Place {
  final String id;
  final String name;
  final String? imageUrl;
  final String? modelUrl;
  final String? localPath;
  final String? soundUrl;
  final String? description; // optional for cached file

  Place({
    required this.id,
    required this.name,
    this.imageUrl,
    this.modelUrl,
    this.localPath,
    this.soundUrl,
    this.description,
  });

  factory Place.fromMap(Map<String, dynamic> map) {
    return Place(
      id: map['id'] as String,
      name: map['name'] as String,
      imageUrl: map['image_url'] as String?, // snake_case
      modelUrl: map['model_url'] as String?,
      soundUrl: map['audioUrl'], // snake_case
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'image_url': imageUrl,
      'model_url': modelUrl,
      'audioUrl': soundUrl,
    };
  }
}
