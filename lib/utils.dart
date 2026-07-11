import 'package:delivery_up_poc_1/app_ctrl.dart';
import 'package:delivery_up_poc_1/main.dart';
import 'package:flutter/material.dart';

const Color yellow = Color(0xffFEB002);

const String baseUrl = 'http://10.0.2.2:8080';

Map<String, String> get baseHeader => {'Content-Type': 'application/json'};

Map<String, String> get authHeader => {
  'Authorization': 'Bearer ${appCtrl.token.value}',
};

extension QB on BuildContext {
  go(Widget page) =>
      Navigator.push(this, MaterialPageRoute(builder: (context) => page));

  back() => Navigator.pop(this);
}

extension QS on String {
  Future<dynamic> toast() => channelM.invokeMethod('toast', {'m': this});
}
