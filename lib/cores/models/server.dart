class Server {
  const Server({
    required this.id,
    required this.name,
    required this.address,
    required this.isActive,
  });

  final int    id;
  final String name;
  final String address;
  final bool   isActive;

  bool get _isDomain =>
      address.contains('.') && !RegExp(r'^\d+\.\d+\.\d+\.\d+$').hasMatch(address);

  String get baseUrl => _isDomain ? 'https://$address/api' : 'http://$address/api';

  Map<String, dynamic> toMap() => {
    'name':      name,
    'address':   address,
    'is_active': isActive ? 1 : 0,
  };

  factory Server.fromMap(Map<String, dynamic> map) => Server(
    id:       map['id']       as int,
    name:     map['name']     as String,
    address:  map['address']  as String,
    isActive: map['is_active'] == 1,
  );

  Server copyWith({
    int?    id,
    String? name,
    String? address,
    bool?   isActive,
  }) => Server(
    id:       id       ?? this.id,
    name:     name     ?? this.name,
    address:  address  ?? this.address,
    isActive: isActive ?? this.isActive,
  );
}
