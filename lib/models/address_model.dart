import 'package:delivery_up_poc_2/screens/address_screen.dart';

class AddressModel {
  final int id;
  final Address label;
  final String address;
  final String addressDetail;
  final bool isDefault;

  AddressModel({
    required this.id,
    required this.label,
    required this.address,
    required this.addressDetail,
    required this.isDefault,
  });

  factory AddressModel.fromJson(Map json) => AddressModel(
    id: json['id'],
    label: Address.values.where((element) => element.v == json['label']).first,
    address: json['address'],
    addressDetail: json['addressDetail'],
    isDefault: json['isDefault'],
  );
}

/*
"data": [
{
"id": 1,
"label": "HOME",
"address": "서울시 강남구 테헤란로 123",
"addressDetail": "101동 1001호",
"isDefault": true
}
]*/
