import '../entities/service_category.dart';
import '../entities/service_item.dart';
import '../entities/service_variant.dart';

abstract class CatalogRepository {
  Future<List<ServiceCategory>> getCategories();

  Future<List<ServiceItem>> getPopularServices({int limit = 6});

  Future<List<ServiceItem>> searchServices({
    String? searchQuery,
    String? categoryId,
    int size = 20,
  });

  Future<ServiceItem> getServiceDetail(String serviceId);

  Future<List<ServiceVariant>> getServiceVariants(String serviceId);
}
