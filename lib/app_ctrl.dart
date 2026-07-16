import 'package:delivery_up_poc_2/models/address_model.dart';
import 'package:flutter/cupertino.dart';

final appCtrl = AppCtrl();

class AppCtrl {
  final ValueNotifier<int> page = ValueNotifier(0);
  final ValueNotifier<String> token = ValueNotifier('');
  AddressModel? address;



}
