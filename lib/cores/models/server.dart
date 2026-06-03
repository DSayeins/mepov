class Server {
  const Server({
    required this.id,
    required this.name,
    required this.address,
    required this.port,
    required this.isActive,
  });

  final int id;
  final String name;
  final String address;
  final int port;
  final bool isActive;

  String get baseUrl => 'http://$address:$port/api';

  Map<String, dynamic> toMap() => {'name': name, 'address': address, 'port': port, 'is_active': isActive ? 1 : 0};

  factory Server.fromMap(Map<String, dynamic> map) => Server(
    id: map['id'] as int,
    name: map['name'] as String,
    address: map['address'] as String,
    port: map['port'] as int,
    isActive: map['is_active'] == 1,
  );

  Server copyWith({int? id, String? name, String? address, int? port, bool? isActive}) => Server(
    id: id ?? this.id,
    name: name ?? this.name,
    address: address ?? this.address,
    port: port ?? this.port,
    isActive: isActive ?? this.isActive,
  );
}
