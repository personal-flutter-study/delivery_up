import 'package:flutter/rendering.dart';

import '../screens/home_screen.dart';

class StoreModel {
  final int id;
  final String name;
  final String imageUrl;
  final double rating;
  final int minOrderPrice;
  final int deliveryFee;
  final Category category;
  final bool favorite;

  StoreModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.rating,
    required this.minOrderPrice,
    required this.deliveryFee,
    required this.category,
    required this.favorite,
  });

  factory StoreModel.fromJson(Map json) => StoreModel(
    id: json['id'],
    name: json['name'],
    imageUrl: json['imageUrl'],
    rating: json['rating'],
    minOrderPrice: json['minOrderPrice'],
    deliveryFee: json['deliveryFee'],
    category: Category.values
        .where((element) => element.v == json['category'])
        .first,
    favorite: json['favorite'],
  );
}

class Menu {
  final int id;
  final String name;
  final String description;
  final int price;
  final String imageUrl;
  final List<Options> options;

  Menu({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.options,
  });

  factory Menu.fromJson(Map json) => Menu(
    id: json['id'],
    name: json['name'],
    description: json['description'],
    price: json['price'],
    imageUrl: json['imageUrl'],
    options: (json['options'] as List).map((e) => Options.fromJson(e)).toList(),
  );
}

class Options {
  final String group;
  final bool required;
  final List<OptionItem> items;

  Options({required this.group, required this.required, required this.items});

  factory Options.fromJson(Map json) => Options(
    group: json['group'],
    required: json['required'],
    items: (json['items'] as List).map((e) => OptionItem.fromJson(e)).toList(),
  );
}

class OptionItem {
  final int id;
  final String name;
  final int price;

  OptionItem({required this.id, required this.name, required this.price});

  factory OptionItem.fromJson(Map json) =>
      OptionItem(id: json['id'], name: json['name'], price: json['price']);
}

/*
"success": true,
"data": {
"id": 1,
"name": "바삭치킨 강남점",
"imageUrl": "https://.../store1.jpg",
"rating": 4.8,
"minOrderPrice": 14000,
"deliveryFee": 3000,
"favorite": true,
"menus": [
{
"id": 10,
"name": "후라이드 치킨",
"description": "겉바속촉 오리지널",
"price": 18000,
"imageUrl": "https://.../menu10.jpg",
"options": [
{ "group": "부분육 선택", "required": true, "items": [
{ "id": 100, "name": "순살", "price": 2000 },
{ "id": 101, "name": "한마리", "price": 0 }
] },
{ "group": "추가 옵션", "required": false, "items": [
{ "id": 110, "name": "치즈볼", "price": 3000 }
] }
]
}
]
}
}*/

/*{
"id": 1,
"name": "바삭치킨 강남점",
"imageUrl": "https://.../store1.jpg",
"rating": 4.8,
"minOrderPrice": 14000,
"deliveryFee": 3000,
"category": "CHICKEN",
"favorite": false
}*/
