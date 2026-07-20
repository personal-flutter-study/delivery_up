import 'package:delivery_up_poc_5/app_ctrl.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const String baseUrl = 'http://madkr.tplinkdns.com:8080';

get baseHeader => {'Content-Type': 'application/json'};

get authHeader => {'Authorization': 'Bearer ${appCtrl.token.value}'};

final channelM = MethodChannel('com.example.delivery_up_poc_5_m');

extension QB on BuildContext {
  Future<dynamic> go(Widget page) =>
      Navigator.push(this, MaterialPageRoute(builder: (context) => page));

  void back() => Navigator.pop(this);
}

extension QS on String {
  Future snack() => channelM.invokeMethod('t', {'m': this});
}
