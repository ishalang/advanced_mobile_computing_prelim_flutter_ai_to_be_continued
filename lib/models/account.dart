class Account {
  final String id;
  String name;
  String email;
  String? password;

  Account(
      {required this.id,
      required this.name,
      required this.email,
      this.password});

  factory Account.fromJson(Map<String, dynamic> json) => Account(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        password: json['password'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'password': password,
      };
}
