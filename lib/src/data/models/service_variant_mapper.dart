import '../../domain/entities/service_variant.dart';
import 'mapper_utils.dart';

class ServiceVariantMapper {
  static ServiceVariant fromJson(Map<String, dynamic> json) {
    return ServiceVariant(
      id: readString(json['id']),
      serviceId: readString(json['serviceId']),
      name: readString(json['name']),
      description: readString(json['description']),
      price: readDouble(json['price']),
      attributes: readStringMap(json['attributes']),
      imageUrls: readStringList(json['imageUrls']),
      isActive: json['isActive'] == null ? true : readBool(json['isActive']),
      sortOrder: readInt(json['sortOrder']),
    );
  }

  static List<ServiceVariant> fromList(dynamic raw) {
    if (raw is! List) {
      return const [];
    }
    return raw
        .whereType<Map>()
        .map((item) => fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}
