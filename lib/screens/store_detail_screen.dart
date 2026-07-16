import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:delivery_up_poc_2/models/order_model.dart';
import 'package:delivery_up_poc_2/models/store_model.dart';
import 'package:delivery_up_poc_2/screens/buket_screen.dart';
import 'package:delivery_up_poc_2/screens/order_screen.dart';
import 'package:delivery_up_poc_2/utils.dart';
import 'package:delivery_up_poc_2/widgets/base_scaffold.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';

class StoreDetailScreen extends StatefulWidget {
  const StoreDetailScreen({super.key, required this.store});

  final StoreModel store;

  @override
  State<StoreDetailScreen> createState() => _StoreDetailScreenState();
}

class _StoreDetailScreenState extends State<StoreDetailScreen> {
  late bool favorite;

  Future<List<Menu>>? menus;

  @override
  void initState() {
    favorite = widget.store.favorite;

    menus =
        get(
          Uri.parse('$baseUrl/stores/${widget.store.id}'),
          headers: authHeader,
        ).then(
          (value) {
            try {
              final body = jsonDecode(value.body);

              if (value.statusCode == 200) {
                return (body['data']['menus'] as List)
                    .map((e) => Menu.fromJson(e))
                    .toList();
              }
            } catch (e, s) {
              print(e);
              print(s);
            }

            return [];
          },
          onError: (e, s) {
            print(e);
            print(s);
            return [];
          },
        );

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return BaseScaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            context.back();
          },
          icon: Icon(Icons.arrow_back_ios, size: 28),
        ),
        title: Row(
          children: [Text(store.name, style: TextStyle(fontWeight: .bold))],
        ),
        actions: [
          IconButton(
            onPressed: () async {
              try {
                if (!favorite) {
                  print(
                    (await post(
                      Uri.parse('$baseUrl/stores/${store.id}/favorite'),
                      headers: authHeader,
                    )).body,
                  );
                } else {
                  print(
                    (await delete(
                      Uri.parse('$baseUrl/stores/${store.id}/favorite'),
                      headers: authHeader,
                    )).body,
                  );
                }
              } catch (e, s) {
                print(e);
                print(s);
              }
              setState(() {
                favorite = !favorite;
              });
            },
            icon: Icon(
              favorite ? Icons.favorite : Icons.favorite_border,
              color: favorite ? Colors.red : Colors.grey,
            ),
          ),
        ],
      ),
      child: FutureBuilder(
        future: menus,
        builder: (context, snapshot) {
          if (snapshot.connectionState == .waiting) {
            return Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data;

          print(data);

          if (data == null || data.isEmpty) {
            return Center(child: Text('조회할 수 없습니다.'));
          }

          return Padding(
            padding: const EdgeInsets.all(28.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: .start,
                spacing: 24,
                children: [
                  Container(
                    height: 100,
                    width: .infinity,
                    clipBehavior: .hardEdge,
                    decoration: BoxDecoration(
                      borderRadius: .circular(32),
                      image: DecorationImage(
                        image: NetworkImage(store.imageUrl),
                        fit: .fill,
                      ),
                    ),
                  ),

                  Column(
                    spacing: 8,
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        store.name,
                        style: TextStyle(fontWeight: .bold, fontSize: 18),
                      ),
                      Row(
                        spacing: 8,
                        children: [
                          Icon(Icons.star, color: yellow, size: 24),
                          Text(
                            store.rating.toString().padLeft(2),
                            style: TextStyle(color: yellow, fontSize: 16),
                          ),
                          Text(
                            '최소 ${store.minOrderPrice}원 배달팁 ${store.deliveryFee}원',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  Text(
                    '인기 메뉴',
                    style: TextStyle(fontWeight: .bold, fontSize: 20),
                  ),

                  Column(
                    spacing: 12,
                    children: data
                        .map(
                          (e) => GestureDetector(
                            onTap: () async {
                              await _Bottom(
                                model: store,
                                menu: e,
                              ).show(context);

                              setState(() {});
                            },
                            behavior: .opaque,
                            child: Column(
                              spacing: 12,
                              crossAxisAlignment: .start,
                              children: [
                                Row(
                                  crossAxisAlignment: .start,
                                  spacing: 18,
                                  children: [
                                    ClipRRect(
                                      borderRadius: .circular(12),
                                      child: Image.network(
                                        e.imageUrl,
                                        fit: .fill,
                                        width: 100,
                                        height: 100,
                                      ),
                                    ),

                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: .start,
                                        children: [
                                          Text(
                                            e.name,
                                            style: TextStyle(
                                              fontWeight: .bold,
                                              fontSize: 18,
                                            ),
                                          ),

                                          Text(
                                            e.description,
                                            style: TextStyle(
                                              color: Colors.black54,
                                            ),
                                          ),
                                          Text(
                                            '${e.price}원',
                                            style: TextStyle(
                                              fontWeight: .bold,
                                              fontSize: 18,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(width: .infinity, child: Divider()),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),

                  if (orderModel?.store.id == store.id)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: yellow,
                        shape: RoundedRectangleBorder(
                          borderRadius: .circular(12),
                        ),
                        padding: .symmetric(vertical: 16),
                      ),
                      onPressed: () {
                        context.go(BuketScreen());
                      },
                      child: Row(
                        spacing: 12,
                        mainAxisAlignment: .center,
                        children: [
                          Icon(Icons.description_outlined, size: 28),
                          Text(
                            '장바구니 보기 - ${orderModel?.items.fold(0, (previousValue, element) => previousValue + (element.quantity * element.menu.price) + element.options.fold(0, (previousValue, element) => previousValue + element.price))}원',
                            style: TextStyle(fontWeight: .bold, fontSize: 18),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Bottom extends StatefulWidget {
  const _Bottom({super.key, required this.model, required this.menu});

  final StoreModel model;
  final Menu menu;

  show(context) => showModalBottomSheet(
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    enableDrag: true,
    context: context,
    builder: (context) => this,
  );

  @override
  State<_Bottom> createState() => _BottomState();
}

class _BottomState extends State<_Bottom> {
  int count = 1;

  List<OptionItem> selectOptions = [];

  int get price =>
      selectOptions.fold(
        0,
        (previousValue, element) => previousValue + element.price,
      ) +
      widget.menu.price * count;

  bool get same =>
      orderModel != null && orderModel!.store.id != widget.model.id;

  @override
  Widget build(BuildContext context) {
    final model = widget.model;
    final menu = widget.menu;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        spacing: 18,
        children: [
          Column(
            crossAxisAlignment: .start,
            spacing: 4,
            children: [
              Text(
                model.name,
                style: TextStyle(fontWeight: .w900, fontSize: 20),
              ),
              Text(
                '${menu.price}원',
                style: TextStyle(
                  fontWeight: .bold,
                  fontSize: 20,
                  color: yellow,
                ),
              ),
            ],
          ),

          Column(
            children: menu.options.map((e) {
              return Column(
                children: [
                  Row(
                    children: [
                      Text(e.group, style: TextStyle(fontWeight: .bold)),
                      if (e.required)
                        Text(
                          '*',
                          style: TextStyle(
                            fontWeight: .bold,
                            color: Colors.red,
                          ),
                        ),
                    ],
                  ),

                  if (e.required)
                    RadioGroup<OptionItem>(
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          selectOptions.removeWhere(
                            (element) => e.items.contains(element),
                          );
                          selectOptions.add(value);
                        });
                      },
                      groupValue: selectOptions
                          .where((element) => selectOptions.contains(element))
                          .firstOrNull,
                      child: Column(
                        children: e.items
                            .map(
                              (e) => RadioListTile(
                                contentPadding: .symmetric(horizontal: 0),
                                activeColor: yellow,
                                value: e,
                                title: Text(
                                  '${e.name} (+${e.price}원)',
                                  style: TextStyle(
                                    color: Colors.black54,
                                    fontWeight: .bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    )
                  else
                    Column(
                      children: e.items
                          .map(
                            (e) => CheckboxListTile(
                              contentPadding: .zero,
                              activeColor: yellow,
                              controlAffinity: .leading,
                              value: selectOptions.contains(e),
                              title: Text(
                                '${e.name} (+${e.price}원)',
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontWeight: .bold,
                                  fontSize: 18,
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  if (!selectOptions.remove(e)) {
                                    selectOptions.add(e);
                                  }
                                });
                              },
                            ),
                          )
                          .toList(),
                    ),
                ],
              );
            }).toList(),
          ),

          SizedBox(width: .infinity, child: Divider()),

          Row(
            children: [
              Text('수량', style: TextStyle(fontWeight: .w900)),

              Spacer(),

              Card(
                color: Colors.white,
                child: Row(
                  spacing: 16,
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: .all(16),
                        minimumSize: .zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: .circular(12),
                        ),
                        iconColor: yellow,
                        backgroundColor: .lerp(yellow, Colors.white, .8),
                      ),
                      onPressed: () {
                        count = max(count - 1, 1);
                      },
                      child: Icon(Icons.remove),
                    ),

                    Text(
                      count.toString(),
                      style: TextStyle(fontWeight: .bold, fontSize: 18),
                    ),

                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: .all(16),
                        minimumSize: .zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: .circular(12),
                        ),
                        iconColor: yellow,
                        backgroundColor: .lerp(yellow, Colors.white, .8),
                      ),
                      onPressed: () {
                        setState(() {
                          count++;
                        });
                      },
                      child: Icon(Icons.add),
                    ),
                  ],
                ),
              ),
            ],
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: .circular(12)),
              backgroundColor: yellow,
              padding: .symmetric(vertical: 16),
            ),
            onPressed: () {
              if (same) {
                showCupertinoDialog(
                  context: context,
                  builder: (context) => CupertinoAlertDialog(
                    title: Text('장바구니를 초기화 하겠어요?'),
                    actions: [
                      CupertinoButton(
                        child: Text('취소'),
                        onPressed: () {
                          context.back();
                        },
                      ),
                      CupertinoButton(
                        child: Text('확인'),
                        onPressed: () {
                          orderModel = OrderModel(items: [], store: model);
                          context.back();
                        },
                      ),
                    ],
                  ),
                );
              }
              orderModel ??= OrderModel(items: [], store: model);
              orderModel!.items.add(
                OrderItem(quantity: count, menu: menu, options: selectOptions),
              );

              context.back();
            },
            child: Row(
              mainAxisAlignment: .center,
              children: [
                Text(
                  '$price원 담기',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: .w900,
                    fontSize: 22,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
