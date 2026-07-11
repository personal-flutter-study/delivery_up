import 'package:delivery_up_poc_1/screens/base_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() async {
  runApp(MaterialApp(home: BaseScreen()));
}

final channelM = MethodChannel('com.example.delivery_up_poc_1_m');
