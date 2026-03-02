class UserModel {
  final int id;
  final String fullName;
  final String email;
  final String token; // Token'ı da kullanıcının bir parçası olarak tutalım

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.token,
  });

  // Backend'den gelen JSON'ı Dart objesine çevir
  factory UserModel.fromJson(Map<String, dynamic> json, String token) {
    // Backend login cevabında "user" objesi ve "token" stringi ayrı geliyor.
    // Biz burada birleştiriyoruz.
    return UserModel(
      id: json['id'] ?? 0,
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
      token: token,
    );
  }
}