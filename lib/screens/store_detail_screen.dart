import 'dart:convert';
import 'dart:math';

import 'package:delivery_up_poc_5/app_ctrl.dart';
import 'package:delivery_up_poc_5/models/order_model.dart';
import 'package:delivery_up_poc_5/models/store_model.dart';
import 'package:delivery_up_poc_5/screens/buket_screen.dart';
import 'package:delivery_up_poc_5/widgets/base_scaffold.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';

import '../models/menu.dart';
import '../utils.dart';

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
    super.initState();
    favorite = widget.store.favorite;

    menus =
        get(
          Uri.parse('$baseUrl/stores/${widget.store.id}'),
          headers: authHeader,
        ).then((value) {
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
        });
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;

    return BaseScaffold(
      appBar: AppBar(
        title: Text(store.name),
        actions: [
          IconButton(
            key: Key('Wla'),
            onPressed: () {
              if (favorite) {
                post(
                  Uri.parse('$baseUrl/stores/${store.id}/favorite'),
                  headers: authHeader,
                ).then((value) {
                  try {
                    final body = jsonDecode(value.body);
                    print(body);

                    if (value.statusCode == 200) {}
                  } catch (e, s) {
                    print(e);
                    print(s);
                  }
                });
              } else {
                delete(
                  Uri.parse('$baseUrl/stores/${store.id}/favorite'),
                  headers: authHeader,
                ).then((value) {
                  try {
                    final body = jsonDecode(value.body);
                    print(body);

                    if (value.statusCode == 200) {}
                  } catch (e, s) {
                    print(e);
                    print(s);
                  }
                });
              }
              setState(() {
                favorite = !favorite;
              });
            },
            icon: Icon(
              favorite ? Icons.favorite : Icons.favorite_border,
              color: favorite ? Colors.red : Colors.black,
            ),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: .infinity,
            height: 120,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(store.imageUrl),
                fit: .fill,
              ),
            ),
          ),

          Row(
            spacing: 12,
            children: [
              Text(store.name),
              Icon(Icons.star),
              Text(store.rating.toString().padLeft(2)),
              Text('최소 ${store.minOrderPrice}'),
              Text('배달 팁 ${store.deliveryFee}'),
            ],
          ),

          Expanded(
            child: FutureBuilder(
              future: menus,
              builder: (context, asyncSnapshot) {
                if (asyncSnapshot.connectionState == .waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                final data = asyncSnapshot.data;

                if (data == null || data.isEmpty) {
                  return Center(child: Text('조회할 수 없습니다.'));
                }

                return SingleChildScrollView(
                  child: Column(
                    children: data
                        .map(
                          (e) => GestureDetector(
                            onTap: () async {
                              await _Bottom(
                                menu: e,
                                store: store,
                              ).show(context);

                              setState(() {});
                            },

                            child: Column(
                              children: [
                                Image.network(e.imageUrl),
                                Text(e.name),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                );
              },
            ),
          ),

          /*
      게 상세 화면에는 가게 정보(이미지, 가게명, 별점, 최소주문금액, 배달팁)가 표시되어야 한다*/
          Row(
            spacing: 12,
            children: [
              if (appCtrl.order != null) Text('담은 금액 ${appCtrl.price}'),
              ElevatedButton(
                onPressed: () {
                  context.go(BuketScreen());
                },
                child: Text('장바구니 이동'),
              ),
            ],
          ),

          /*
          하단에 장바구니 이동 버튼과 담긴 금액이 표시되어야 한다*/
        ],
      ),
    );
  }
}

class _Bottom extends StatefulWidget {
  const _Bottom({super.key, required this.menu, required this.store});

  show(context) => showModalBottomSheet(
    isScrollControlled: true,
    enableDrag: true,
    constraints: .tightFor(height: 600),
    showDragHandle: true,
    context: context,
    builder: (context) => this,
  );

  final Menu menu;
  final StoreModel store;

  @override
  State<_Bottom> createState() => _BottomState();
}

class _BottomState extends State<_Bottom> {
  List<MenuItem> selects = [];

  int count = 1;

  @override
  Widget build(BuildContext context) {
    final menu = widget.menu;
    final store = widget.store;

    return Column(
      mainAxisSize: .min,
      spacing: 12,
      children: [
        Text(menu.name),
        Text("가격 ${menu.price}"),

        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: menu.options
                  .map(
                    (e) => Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: .start,
                        children: [
                          Text(e.group),

                          if (e.required) ...{
                            RadioGroup(
                              onChanged: (value) {
                                if (value == null) return;

                                setState(() {
                                  selects.removeWhere(
                                    (element) => e.items.contains(element),
                                  );

                                  selects.add(value);
                                });
                              },
                              groupValue: selects
                                  .where((element) => e.items.contains(element))
                                  .firstOrNull,
                              child: Column(
                                children: e.items
                                    .map(
                                      (i) => RadioListTile(
                                        value: i,
                                        title: Text(i.name),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                          } else ...{
                            Column(
                              children: e.items
                                  .map(
                                    (i) => CheckboxListTile(
                                      value: selects.contains(i),
                                      title: Text(i.name),
                                      onChanged: (bool? value) {
                                        setState(() {
                                          if (!selects.remove(i))
                                            selects.add(i);
                                        });
                                      },
                                    ),
                                  )
                                  .toList(),
                            ),
                          },
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),

        Row(
          mainAxisAlignment: .spaceEvenly,
          children: [
            IconButton(
              onPressed: () {
                setState(() {
                  count = max(1, count - 1);
                });
              },
              icon: Icon(Icons.remove),
            ),

            Text(count.toString()),

            IconButton(
              onPressed: () {
                setState(() {
                  count++;
                });
              },
              icon: Icon(Icons.add),
            ),
          ],
        ),

        ElevatedButton(
          onPressed: () async {
            appCtrl.order ??= OrderModel(store: store, items: []);

            print(appCtrl.order?.store.id);
            print(store.id);

            if ((appCtrl.order!.store.id != store.id)) {
              await showCupertinoDialog(
                context: context,
                builder: (context) => CupertinoAlertDialog(
                  title: Text('장바구니 초기화 확인'),
                  actions: [
                    CupertinoButton(
                      child: Text('확인'),
                      onPressed: () {
                        appCtrl.order = OrderModel(store: store, items: []);
                        context.back();
                      },
                    ),
                  ],
                ),
              );
            }

            appCtrl.order!.items.add(
              OrderItem(menu: menu, items: selects, quantity: count),
            );

            context.back();
          },
          child: Text('담기'),
        ),

        /*
    "담기" 버튼 클릭 시 선택한 옵션과 수량으로 장바구니에 추가되어야 한다.
    다른 가게의 메뉴를 담으려 할 경우 장바구니 초기화 확인 다이얼로그가 표시되어야 한다.*/
      ],
    );
  }

  /*
  옵션 선택 바텀시트는 메뉴명, 가격, 옵션(라디오/체크박스), 수량 조절로 구성되어야 한다.*/
}
