import 'dart:convert';
import 'dart:math';

import 'package:delivery_up_poc_5/app_ctrl.dart';
import 'package:delivery_up_poc_5/screens/base_scrreen.dart';
import 'package:delivery_up_poc_5/utils.dart';
import 'package:delivery_up_poc_5/widgets/base_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';

class BuketScreen extends StatefulWidget {
  const BuketScreen({super.key});

  @override
  State<BuketScreen> createState() => _BuketScreenState();
}

class _BuketScreenState extends State<BuketScreen> {
  @override
  Widget build(BuildContext context) {
    final order = appCtrl.order;
    return BaseScaffold(
      appBar: AppBar(title: Text('장바구니')),
      child: Column(
        children: [
          if (order != null) Text(order.store.name),

          if (order == null || order.items.isEmpty)
            Center(child: Text('조회할 수 없습니다.'))
          else
            Column(
              children: order.items
                  .map(
                    (e) => Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              Text(e.menu.name),
                              Text(
                                e.items.fold(
                                  '',
                                  (previousValue, element) =>
                                      '$previousValue / ${element.name}',
                                )..replaceFirst(' / ', ''),
                              ),

                              Text("${e.price}원"),

                              Row(
                                mainAxisAlignment: .spaceEvenly,
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        e.quantity = max(1, e.quantity - 1);
                                      });
                                    },
                                    icon: Icon(Icons.remove),
                                  ),

                                  Text(e.quantity.toString()),

                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        e.quantity++;
                                      });
                                    },
                                    icon: Icon(Icons.add),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        IconButton(
                          onPressed: () {
                            setState(() {
                              appCtrl.order!.items.remove(e);
                            });
                          },
                          icon: Icon(Icons.delete),
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ),

          /*
    각 항목에는 메뉴명, 옵션, 수량, 금액이 표시되어야 한다*/
          if (appCtrl.order != null)
            Column(
              children: [
                Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [Text('주문금액'), Text('${appCtrl.price}원')],
                ),
                Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Text('배달팁'),
                    Text("${appCtrl.order!.store.deliveryFee}원"),
                  ],
                ),
                Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Text('총 결제금액'),
                    Text(
                      "${appCtrl.price + appCtrl.order!.store.deliveryFee}원",
                    ),
                  ],
                ),
              ],
            ),

          Spacer(),

          if (appCtrl.order != null)
            ElevatedButton(
              onPressed: appCtrl.price <= appCtrl.order!.store.minOrderPrice
                  ? () {
                      '총 주문금액이 최소주문금액 미만입니다.'.snack();
                    }
                  : () {
                      post(
                        Uri.parse('$baseUrl/orders'),
                        headers: {...authHeader, ...baseHeader},
                        body: jsonEncode(appCtrl.order!.toJson()),
                      ).then((value) {
                        try {
                          final body = jsonDecode(value.body);

                          print(body);
                          if (value.statusCode == 201) {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BaseScreen(),
                              ),
                              (route) => false,
                            );

                            appCtrl.page.value = 2;
                          }
                        } catch (e, s) {
                          print(e);
                          print(s);
                        }
                      });
                    },
              child: Text('주문하기'),
            ),

          /*
    주문금액, 배달팁, 총 결제금액이 표시되어야 한다.*/
        ],
      ),
    );
  }
}
