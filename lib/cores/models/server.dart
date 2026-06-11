class Server {
  const Server({
    required this.id,
    required this.name,
    required this.address,
    required this.port,
    required this.isActive,
    this.email,
    this.password,
  });

  final int id;
  final String name;
  final String address;
  final int port;
  final bool isActive;
  final String? email;
  final String? password;

  String get baseUrl => 'http://$address:$port/api';

  Map<String, dynamic> toMap() => {
    'name': name,
    'address': address,
    'port': port,
    'is_active': isActive ? 1 : 0,
    'email': email,
    'password': password,
  };

  factory Server.fromMap(Map<String, dynamic> map) => Server(
    id: map['id'] as int,
    name: map['name'] as String,
    address: map['address'] as String,
    port: map['port'] as int,
    isActive: map['is_active'] == 1,
    email: map['email'] as String?,
    password: map['password'] as String?,
  );

  Server copyWith({
    int? id,
    String? name,
    String? address,
    int? port,
    bool? isActive,
    String? email,
    String? password,
  }) => Server(
    id: id ?? this.id,
    name: name ?? this.name,
    address: address ?? this.address,
    port: port ?? this.port,
    isActive: isActive ?? this.isActive,
    email: email ?? this.email,
    password: password ?? this.password,
  );
}
