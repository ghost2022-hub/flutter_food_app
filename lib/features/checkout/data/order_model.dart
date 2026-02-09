import 'dart:convert';

class SaveOrderRequest {
  final List<OrderItemRequest> items;

  SaveOrderRequest({required this.items});

  Map<String, dynamic> toJson() {
    return {"items": items.map((item) => item.toJson()).toList()};
  }

  String toJsonString() => json.encode(toJson);
}

class OrderItemRequest {
  final int productId;
  final int quantity;
  final double spicy;
  final List<int> toppings;
  final List<int> sideOptions;

  OrderItemRequest({
    required this.productId,
    required this.quantity,
    required this.sideOptions,
    required this.spicy,
    required this.toppings,
  });

  Map<String, dynamic> toJson() {
    return {
      "product_id": productId,
      "quantity": quantity,
      "spicy": spicy,
      "toppings": toppings,
      "side_options": sideOptions,
    };
  }
}

// getting order items response
class OrderResponse {
  final int code;
  final String message;
  final List<OrderItemResponse> data;
  OrderResponse({
    required this.code,
    required this.data,
    required this.message,
  });

  factory OrderResponse.fromJson(Map<String, dynamic> json) {
    return OrderResponse(
      code: json['code'] ?? 0,
      message: json['message'] ?? "",
      data:
          (json['data'] as List<dynamic>?)
              ?.map((order) => OrderItemResponse.fromJson(order))
              .toList() ??
          [],
    );
  }
}

class OrderItemResponse {
  final int id;
  final String status;
  final String totalPrice;
  final String createdAt;
  final String productImage;

  OrderItemResponse({
    required this.id,
    required this.status,
    required this.totalPrice,
    required this.createdAt,
    required this.productImage,
  });

  factory OrderItemResponse.fromJson(Map<String, dynamic> json) {
    return OrderItemResponse(
      id: json['id'] ?? 0,
      status: json['status'] ?? "",
      totalPrice: json['total_price'] ?? 0.00,
      createdAt: json['created_at'] ?? "",
      productImage: json['product_image'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "status": status,
      "total_price": totalPrice,
      "created_at": createdAt,
      "product_image": productImage,
    };
  }
}
