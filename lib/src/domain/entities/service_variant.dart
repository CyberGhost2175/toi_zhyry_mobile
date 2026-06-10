class ServiceVariant {
  const ServiceVariant({
    required this.id,
    required this.serviceId,
    required this.name,
    required this.description,
    required this.price,
    this.attributes = const {},
    this.imageUrls = const [],
    this.isActive = true,
    this.sortOrder = 0,
  });

  final String id;
  final String serviceId;
  final String name;
  final String description;
  final double price;
  final Map<String, String> attributes;
  final List<String> imageUrls;
  final bool isActive;
  final int sortOrder;
}
