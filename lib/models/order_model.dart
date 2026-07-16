import 'package:delivery_up_poc_2/app_ctrl.dart';
import 'package:delivery_up_poc_2/models/store_model.dart';
import 'package:delivery_up_poc_2/screens/order_screen.dart';

class OrderModel {
  final StoreModel store;
  List<OrderItem> items;

  OrderModel({required this.items, required this.store});

  Map<String, Object?> toJson() => {
    'storeId': store.id,
    'addressId': appCtrl.address?.id,
    'items': items.map((e) => e.toJson()).toList(),
  };
}

class OrderItem {
  final Menu menu;
  final List<OptionItem> options;
  int quantity;

  OrderItem({
    required this.quantity,
    required this.menu,
    required this.options,
  });

  Map<String, Object> toJson() => {
    'menuId': menu.id,
    'optionIds': options.map((e) => e.id).toList(),
    'quantity': quantity,
  };
}

class OrderResModel {
  final int orderId;
  final String storeName;
  final String summary;
  final String orderedAt;
  final int totalPrice;
  final OrderStatus status;
  final bool reviewed;

  OrderResModel({
    required this.orderId,
    required this.storeName,
    required this.summary,
    required this.orderedAt,
    required this.totalPrice,
    required this.status,
    required this.reviewed,
  });

  factory OrderResModel.fromJson(Map json) => OrderResModel(
    orderId: json['orderId'],
    storeName: json['storeName'],
    summary: json['summary'],
    orderedAt: json['orderedAt'],
    totalPrice: json['totalPrice'],
    status: OrderStatus.values
        .where((element) => element.v == json['status'])
        .first,
    reviewed: json['reviewed'],
  );
}

/*"data": [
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

/*
{
"storeId": 1,
"addressId": 1,
"items": [
{ "menuId": 10, "optionIds": [100, 110], "quantity": 2 }
]
}*/
