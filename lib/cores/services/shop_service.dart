class ShopService {
  String? _shopId;
  String? _shopName;

  String? get shopId => _shopId;
  String? get shopName => _shopName;

  void setShop(String id, String name) {
    _shopId = id;
    _shopName = name;
  }

  void clear() {
    _shopId = null;
    _shopName = null;
  }
}
