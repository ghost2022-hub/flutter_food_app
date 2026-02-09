import 'dart:convert';
import 'package:hungry/features/product/data/product_details_model.dart';

// For adding to cart request
class AddToCartRequest {
  final List<CartItemRequest> items;

  AddToCartRequest({required this.items});

  Map<String, dynamic> toJson() {
    return {"items": items.map((item) => item.toJson()).toList()};
  }

  String toJsonString() => json.encode(toJson());
}

class CartItemRequest {
  final int productId;
  final int quantity;
  final double spicy;
  final List<int> toppings;
  final List<int> sideOptions;

  CartItemRequest({
    required this.productId,
    required this.quantity,
    required this.spicy,
    required this.toppings,
    required this.sideOptions,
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

// For getting cart items response
class CartResponse {
  final int code;
  final String message;
  final CartData data;

  CartResponse({required this.code, required this.message, required this.data});

  factory CartResponse.fromJson(Map<String, dynamic> json) {
    return CartResponse(
      code: json["code"] ?? 0,
      message: json["message"] ?? "",
      data: CartData.fromJson(json["data"] ?? {}),
    );
  }
}

class CartData {
  final int id;
  final String totalPrice;
  final List<CartItemResponse> items;

  CartData({required this.id, required this.totalPrice, required this.items});

  factory CartData.fromJson(Map<String, dynamic> json) {
    return CartData(
      id: json["id"] ?? 0,
      totalPrice: json["total_price"]?.toString() ?? "0.00",
      items:
          (json["items"] as List<dynamic>?)
              ?.map((item) => CartItemResponse.fromJson(item))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "total_price": totalPrice,
      "items": items.map((item) => item.toJson()).toList(),
    };
  }
}

class CartItemResponse {
  final int itemId;
  final int productId;
  final String name;
  final String image;
  final int quantity;
  final String price;
  final String spicy;
  final List<ProductDetailsModel> toppings;
  final List<ProductDetailsModel> sideOptions;

  CartItemResponse({
    required this.itemId,
    required this.productId,
    required this.name,
    required this.image,
    required this.quantity,
    required this.price,
    required this.spicy,
    required this.toppings,
    required this.sideOptions,
  });

  CartItemResponse copyWith({
    int? itemId,
    int? productId,
    String? name,
    String? image,
    String? price,
    String? spicy,
    List<ProductDetailsModel>? toppings,
    List<ProductDetailsModel>? sideOptions,
    int? quantity,
  }) {
    return CartItemResponse(
      price: price ?? this.price,
      image: image ?? this.image,
      name: name ?? this.name,
      itemId: itemId ?? this.itemId,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      spicy: spicy ?? this.spicy,
      toppings: toppings ?? this.toppings,
      sideOptions: sideOptions ?? this.sideOptions,
    );
  }

  factory CartItemResponse.fromJson(Map<String, dynamic> json) {
    return CartItemResponse(
      itemId: json["item_id"] ?? 0,
      productId: json["product_id"] ?? 0,
      name: json["name"] ?? "",
      image: json["image"] ?? "",
      quantity: json["quantity"] ?? 1,
      price: json["price"]?.toString() ?? "0.00",
      spicy: json["spicy"]?.toString() ?? "0",
      toppings:
          (json["toppings"] as List<dynamic>?)
              ?.map((topping) => ProductDetailsModel.fromJson(topping))
              .toList() ??
          [],
      sideOptions:
          (json["side_options"] as List<dynamic>?)
              ?.map((side) => ProductDetailsModel.fromJson(side))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "item_id": itemId,
      "product_id": productId,
      "name": name,
      "image": image,
      "quantity": quantity,
      "price": price,
      "spicy": spicy,
      "toppings": toppings.map((topping) => topping.toJson()).toList(),
      "side_options": sideOptions.map((side) => side.toJson()).toList(),
    };
  }

  // Helper getters
  double get priceAsDouble => double.tryParse(price) ?? 0.0;
  double get spicyAsDouble => double.tryParse(spicy) ?? 0.0;
  double get subtotal => priceAsDouble * quantity;
}

// Models for toppings and side options
// class ToppingModel {
//   final int id;
//   final String name;
//   final String image;

//   ToppingModel({required this.id, required this.name, required this.image});

//   factory ToppingModel.fromJson(Map<String, dynamic> json) {
//     return ToppingModel(
//       id: json["id"] ?? 0,
//       name: json["name"] ?? "",
//       image: json["image"] ?? "",
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {"id": id, "name": name, "image": image};
//   }
// }

// class SideOptionModel {
//   final int id;
//   final String name;
//   final String image;

//   SideOptionModel({required this.id, required this.name, required this.image});

//   factory SideOptionModel.fromJson(Map<String, dynamic> json) {
//     return SideOptionModel(
//       id: json["id"] ?? 0,
//       name: json["name"] ?? "",
//       image: json["image"] ?? "",
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {"id": id, "name": name, "image": image};
//   }
// }
