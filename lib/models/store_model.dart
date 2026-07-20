import 'package:delivery_up_poc_5/screens/home_screen.dart';

class StoreModel {
  final int id;
  final String name;
  final String imageUrl;
  final double rating;
  final int minOrderPrice;
  final int deliveryFee;
  final Cate category;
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
    category: Cate.values
        .where((element) => element.v == json['category'])
        .first,
    favorite: json['favorite'],
  );
}

/*
"data": [
{
"id": 1,
"name": "바삭치킨 강남점",
"imageUrl": "https://.../store1.jpg",
"rating": 4.8,
"minOrderPrice": 14000,
"deliveryFee": 3000,
"category": "CHICKEN",
"favorite": false
}
]*/
