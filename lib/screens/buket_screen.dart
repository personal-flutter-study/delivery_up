import 'dart:convert';
import 'dart:math';

import 'package:delivery_up_poc_2/app_ctrl.dart';
import 'package:delivery_up_poc_2/screens/base_screen.dart';
import 'package:delivery_up_poc_2/screens/home_screen.dart';
import 'package:delivery_up_poc_2/screens/order_screen.dart';
import 'package:delivery_up_poc_2/utils.dart';
import 'package:delivery_up_poc_2/widgets/base_scaffold.dart';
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
    return BaseScaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            context.back();
          },
          icon: Icon(Icons.arrow_back_ios, size: 32),
        ),
        toolbarHeight: 80,
        title: Row(
          children: [Text('장바구니', style: TextStyle(fontWeight: .bold))],
        ),

        bottom: PreferredSize(preferredSize: .fromHeight(1), child: Divider()),
      ),
      child: orderModel == null
          ? Center(child: Text('장바구니 내역이 없습니다.'))
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                spacing: 24,
                crossAxisAlignment: .start,
                children: [
                  Text(
                    orderModel!.store.name,
                    style: TextStyle(fontWeight: .bold, fontSize: 18),
                  ),

                  if (orderModel!.items.isEmpty)
                    Center(child: Text('메뉴를 추가해보세요'))
                  else
                    Column(
                      spacing: 12,
                      children: orderModel!.items
                          .map(
                            (e) => Row(
                              crossAxisAlignment: .start,
                              spacing: 12,
                              children: [
                                ClipRRect(
                                  borderRadius: .circular(12),
                                  clipBehavior: .hardEdge,
                                  child: Image.network(
                                    e.menu.imageUrl,
                                    fit: .fill,
                                    width: 80,
                                    height: 80,
                                  ),
                                ),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: .start,
                                    spacing: 4,
                                    children: [
                                      Text(
                                        e.menu.name,
                                        style: TextStyle(
                                          fontWeight: .bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      Text(
                                        e.options
                                            .fold(
                                              '',
                                              (previousValue, element) =>
                                                  '$previousValue/${element.name}',
                                            )
                                            .replaceFirst('/', ''),
                                        style: TextStyle(
                                          fontWeight: .bold,
                                          fontSize: 14,
                                          color: Colors.black54,
                                        ),
                                      ),

                                      Row(
                                        spacing: 16,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${e.menu.price * e.quantity + e.options.fold(0, (previousValue, element) => previousValue + element.price)}원',
                                              style: TextStyle(
                                                fontWeight: .bold,
                                                fontSize: 18,
                                              ),
                                            ),
                                          ),
                                          Card(
                                            color: Colors.white,
                                            child: Row(
                                              spacing: 12,
                                              children: [
                                                ElevatedButton(
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: .lerp(
                                                      yellow,
                                                      Colors.white,
                                                      .8,
                                                    ),
                                                    foregroundColor: yellow,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                          borderRadius:
                                                              .circular(12),
                                                        ),
                                                    padding: .all(12),
                                                    minimumSize: .zero,
                                                  ),
                                                  onPressed: () {
                                                    setState(() {
                                                      e.quantity = max(
                                                        e.quantity - 1,
                                                        1,
                                                      );
                                                    });
                                                  },
                                                  child: Icon(Icons.remove),
                                                ),

                                                Text(
                                                  e.quantity.toString(),
                                                  style: TextStyle(
                                                    fontWeight: .bold,
                                                    fontSize: 18,
                                                  ),
                                                ),

                                                ElevatedButton(
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: .lerp(
                                                      yellow,
                                                      Colors.white,
                                                      .8,
                                                    ),
                                                    foregroundColor: yellow,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                          borderRadius:
                                                              .circular(12),
                                                        ),
                                                    padding: .all(12),
                                                    minimumSize: .zero,
                                                  ),
                                                  onPressed: () {
                                                    setState(() {
                                                      e.quantity++;
                                                    });
                                                  },
                                                  child: Icon(Icons.add),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      orderModel!.items.remove(e);
                                    });
                                  },
                                  icon: Icon(Icons.delete_outline),
                                ),
                              ],
                            ),
                          )
                          .toList(),
                    ),

                  SizedBox(width: .infinity, child: Divider()),

                  Column(
                    children: [
                      Row(
                        children: [
                          Text(
                            '주문금액',
                            style: TextStyle(
                              color: Colors.black54,
                              fontWeight: .bold,
                              fontSize: 16,
                            ),
                          ),

                          Spacer(),

                          Text(
                            '${orderModel!.items.fold(0, (previousValue, element) => previousValue + element.quantity * element.menu.price + element.options.fold(0, (previousValue, element) => previousValue + element.price))}원',
                            style: TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            '배달팁',
                            style: TextStyle(
                              color: Colors.black54,
                              fontWeight: .bold,
                              fontSize: 16,
                            ),
                          ),

                          Spacer(),

                          Text(
                            '${orderModel!.store.deliveryFee}원',
                            style: TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            '총 결재금액',
                            style: TextStyle(fontWeight: .bold, fontSize: 18),
                          ),

                          Spacer(),

                          Text(
                            '${orderModel!.store.deliveryFee + orderModel!.items.fold(0, (previousValue, element) => previousValue + element.quantity * element.menu.price + element.options.fold(0, (previousValue, element) => previousValue + element.price))}원',
                            style: TextStyle(fontSize: 18, fontWeight: .bold),
                          ),
                        ],
                      ),
                    ],
                  ),

                  Expanded(
                    child: Align(
                      alignment: .bottomCenter,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: yellow,
                          foregroundColor: Colors.white,
                          padding: .symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: .circular(12),
                          ),
                        ),
                        onPressed:
                            orderModel!.store.deliveryFee +
                                    orderModel!.items.fold(
                                      0,
                                      (previousValue, element) =>
                                          previousValue +
                                          element.quantity *
                                              element.menu.price +
                                          element.options.fold(
                                            0,
                                            (previousValue, element) =>
                                                previousValue + element.price,
                                          ),
                                    ) <=
                                orderModel!.store.minOrderPrice
                            ? () {
                                '최소주문 금액을 넘지 않습니다.'.toast();
                              }
                            : () async {
                                post(
                                  Uri.parse('$baseUrl/orders'),
                                  headers: {...authHeader, ...baseHeader},
                                  body: jsonEncode(orderModel!.toJson()),
                                ).then(
                                  (value) {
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
                                  },
                                  onError: (e, s) {
                                    print(e);
                                    print(s);
                                  },
                                );
                              },
                        child: Row(
                          mainAxisAlignment: .center,
                          children: [
                            Text(
                              '${orderModel!.store.deliveryFee + orderModel!.items.fold(0, (previousValue, element) => previousValue + element.quantity * element.menu.price + element.options.fold(0, (previousValue, element) => previousValue + element.price))}원 주문하기',
                              style: TextStyle(fontWeight: .bold, fontSize: 20),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
