class ProductModel {
  int id;
  String name;
  String desc;
  String image;
  String rate;
  String price;

  ProductModel({
    required this.id,
    required this.name,
    required this.image,
    required this.desc,
    required this.price,
    required this.rate,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      name: json['name'],
      image: json['image'],
      desc: json['description'],
      price: json['price'],
      rate: json['rating'],
    );
  }
}
