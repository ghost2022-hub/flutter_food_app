class UserModel {
  final String name;
  final String email;
  String? image;
  final String? token;
  String? visa;
  final String? address;
  final String? errorMsg;

  UserModel({
    required this.name,
    required this.email,
    this.image,
    this.token,
    this.visa,
    this.address,
    this.errorMsg,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      name: json["name"],
      email: json["email"],
      image: json["image"],
      token: json["token"],
      address: json["address"],
      visa: json["Visa"] ?? "",
      errorMsg: json["message"],
    );
  }
}
