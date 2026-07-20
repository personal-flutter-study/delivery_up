import 'package:delivery_up_poc_5/app_ctrl.dart';
import 'package:delivery_up_poc_5/models/menu.dart';
import 'package:delivery_up_poc_5/models/store_model.dart';
import 'package:delivery_up_poc_5/screens/order_screen.dart';

class OrderModel {
  final StoreModel store;
  List<OrderItem> items;

  OrderModel({required this.store, required this.items});

  Map<String, Object?> toJson() => {
    "storeId": store.id,
    "addressId": appCtrl.address,
    "items": items.map((e) => e.toJson()).toList(),
  };
}

class OrderItem {
  final Menu menu;
  List<MenuItem> items;
  int quantity;

  OrderItem({required this.menu, required this.items, required this.quantity});

  Map<String, Object> toJson() => {
    'menuId': menu.id,
    'optionIds': items.map((e) => e.id).toList(),
    'quantity': quantity,
  };

  num get price =>
      (menu.price * quantity) +
      items.fold(0, (previousValue, element) => previousValue + element.price);
}

/*
{
"storeId": 1,
"addressId": 1,
"items": [
{ "menuId": 10, "optionIds": [100, 110], "quantity": 2 }
]
}*/

class OrderHisModel {
  final int orderId;
  final String storeName;
  final String summary;
  final DateTime orderedAt;
  final int totalPrice;
  final OrderStatus status;
  final bool reviewed;

  OrderHisModel({
    required this.orderId,
    required this.storeName,
    required this.summary,
    required this.orderedAt,
    required this.totalPrice,
    required this.status,
    required this.reviewed,
  });

  factory OrderHisModel.fromJson(Map json) => OrderHisModel(
    orderId: json['orderId'],
    storeName: json['storeName'],
    summary: json['summary'],
    orderedAt: DateTime.parse(json['orderedAt']),
    totalPrice: json['totalPrice'],
    status: OrderStatus.values
        .where((element) => element.v == json['status'])
        .first,
    reviewed: json['reviewed'],
  );
}

/*
"data": [
{
"orderId": 1001,
"storeName": "바삭치킨 강남점",
"summary": "후라이드 치킨 외 1개",
"orderedAt": "2026-07-06T18:20:00",
"totalPrice": 48000,
"status": "DELIVERED",
"reviewed": false
}
]*/
