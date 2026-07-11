import 'package:delivery_up_poc_1/models/store_detail_model.dart';
import 'package:delivery_up_poc_1/models/store_model.dart';

class OrderModel {
  final StoreModel store;
  int addressId;
  List<OrderItem> items;

  OrderModel({
    required this.store,
    this.addressId = -1,
    this.items = const [],
  });

  Map<String, Object> toJson() => {
    'storeId': store.id,
    'addressId': addressId,
    'items': items.map((e) => e.toJson()).toList(),
  };
}

class OrderItem {
  final Menu menu;
  List<Item> options;
  int quantity;

  OrderItem({required this.menu, this.options = const [], this.quantity = 1});

  Map<String, Object> toJson() => {
    'menuId': menu.id,
    'optionIds': options.map((e) => e.id).toList(),
    'quantity': quantity,
  };
}

/*
"storeId": 1,
"addressId": 1,
"items": [
{ "menuId": 10, "optionIds": [100, 110], "quantity": 2 }
]*/
