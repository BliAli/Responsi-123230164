class Product {
  final String id;
  final String strCategory;
  final String strMeal;
  final String strArea;
  final String strCountry;
  final String strInstructions;
  final String strMealThumb;
  final String strSource;

  Product({
    required this.id,
    required this.strCategory,
    required this.strMeal,
    required this.strArea,
    required this.strCountry,
    required this.strInstructions,
    required this.strMealThumb,
    required this.strSource,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      strCategory: json['title'] ?? '',
      strMeal: json['title'] ?? '',
      strArea: json['title'] ?? '',
      strCountry: json['title'] ?? '',
      strInstructions: json['title'] ?? '',
      strMealThumb: json['title'] ?? '',
      strSource: json['title'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': strCategory,
      'meal': strMeal,
      'area': strArea,
      'country': strCountry,
      'instructions': strInstructions,
      'mealThumb': strMealThumb,
      'source': strSource,
    };
  }
}

class ProductsResponse {
  final List<Product> products;
  final int total;
  final int skip;
  final int limit;

  ProductsResponse({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  factory ProductsResponse.fromJson(Map<String, dynamic> json) {
    return ProductsResponse(
      products: (json['products'] as List)
          .map((item) => Product.fromJson(item))
          .toList(),
      total: json['total'] ?? 0,
      skip: json['skip'] ?? 0,
      limit: json['limit'] ?? 0,
    );
  }
}