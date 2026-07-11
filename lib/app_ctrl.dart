import 'dart:convert';

import 'package:delivery_up_poc_1/models/order_model.dart';
import 'package:delivery_up_poc_1/models/store_detail_model.dart';
import 'package:delivery_up_poc_1/models/user_model.dart';
import 'package:delivery_up_poc_1/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart';

final appCtrl = AppCtrl();

class AppCtrl {
  UserModel? user;

  OrderModel? order;

  final ValueNotifier<String> token = ValueNotifier('');
  final ValueNotifier<int> page = ValueNotifier(0);

  Future<bool> login(BuildContext context, {email, password}) async {
    try {
      final res = await post(
        Uri.parse('$baseUrl/auth/login'),
        body: jsonEncode({"email": email, "password": password}),
        headers: baseHeader,
      );

      final body = jsonDecode(res.body);

      if (res.statusCode == 200) {
        user = UserModel.fromJson(body['data']['user']);
        token.value = body['data']['token'];
        return true;
      } else {
        (body['errors'] as List?)?.map(
          (e) => (e['message'] as String?)?.toast(),
        );
      }
    } catch (e, s) {
      print(e);
      print(s);
    }

    return false;
  }
}
