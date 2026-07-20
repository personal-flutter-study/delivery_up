import 'dart:io';

import 'package:delivery_up_poc_5/screens/base_scrreen.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  prefs = await SharedPreferences.getInstance();
  dir = await getApplicationDocumentsDirectory();

  runApp(MaterialApp(home: BaseScreen()));
}

late final SharedPreferences prefs;
late final Directory dir;
