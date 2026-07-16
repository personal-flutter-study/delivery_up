import 'package:delivery_up_poc_2/app_ctrl.dart';
import 'package:delivery_up_poc_2/main.dart';
import 'package:flutter/material.dart';

const Color yellow = Color(0xffFF9500);
final Color? grey = Color.lerp(Colors.grey, Colors.white, .8);
const String baseUrl = 'http://10.0.2.2:8080';

Map<String, String> get baseHeader => {'Content-Type': 'application/json'};

Map<String, String> get authHeader => {
  'Authorization': 'Bearer ${appCtrl.token.value}',
};

extension QB on BuildContext {
  Future<dynamic> go(Widget page) =>
      Navigator.push(this, MaterialPageRoute(builder: (context) => page));

  void back() => Navigator.pop(this);
}

extension QS on String {
  toast() => channelM.invokeMethod('t', {'m': this});
}
