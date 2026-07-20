import 'dart:convert';

import 'package:delivery_up_poc_5/models/order_model.dart';
import 'package:delivery_up_poc_5/screens/address_screen.dart';
import 'package:delivery_up_poc_5/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';

import 'models/address_model.dart';

final appCtrl = AppCtrl();

class AppCtrl {
  final ValueNotifier<int> page = ValueNotifier(0);
  final ValueNotifier<String> token = ValueNotifier('');

  Map? user;

  int? address;

  OrderModel? order;

  get price => order?.items.fold(
    0,
    (previousValue, element) =>
        previousValue +
        (element.menu.price * element.quantity) +
        element.items.fold(
          0,
          (previousValue, element) => previousValue + element.price,
        ),
  );

  Future<List<AddressModel>> get loadAddress =>
      get(Uri.parse('$baseUrl/addresses'), headers: authHeader).then((value) {
        try {
          final body = jsonDecode(value.body);
          if (value.statusCode == 200) {
            final list = (body['data'] as List)
                .map((e) => AddressModel.fromJson(e))
                .toList();

            address = list
                .where((element) => element.isDefault)
                .firstOrNull
                ?.id;

            return list;
          }
        } catch (e, s) {
          print(e);
          print(s);
        }

        return [];
      });
}
