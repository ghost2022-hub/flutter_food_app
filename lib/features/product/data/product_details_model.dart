class ProductDetailsModel {
  final int id;
  final String name;
  final String image;

  ProductDetailsModel({
    required this.id,
    required this.name,
    required this.image,
  });

  factory ProductDetailsModel.fromJson(Map<String, dynamic> json) {
    return ProductDetailsModel(
      id: json['id'],
      name: json['name'],
      image: json['image'],
    );
  }

  Map<String, dynamic> toJson() {
    return {"id": id, "name": name, "image": image};
  }
}
