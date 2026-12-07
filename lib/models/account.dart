class Account {
  const Account({
    required this.name,
    required this.email,
    required this.password,
    required this.address,
  });

  final String name;
  final String email;
  final String password;
  final String address;

  Map<String, Object> toJson() => {
    'name': name,
    'email': email,
    'password': password,
    'address': address,
  };

  factory Account.fromJson(Map<String, dynamic> json) => Account(
    name: json['name'] as String,
    email: json['email'] as String,
    password: json['password'] as String,
    address: json['address'] as String,
  );
}
