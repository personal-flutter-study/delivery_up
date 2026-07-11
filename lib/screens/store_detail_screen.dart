import 'dart:convert';
import 'dart:math';

import 'package:delivery_up_poc_1/app_ctrl.dart';
import 'package:delivery_up_poc_1/models/order_model.dart';
import 'package:delivery_up_poc_1/models/store_detail_model.dart';
import 'package:delivery_up_poc_1/screens/buket_screen.dart';
import 'package:delivery_up_poc_1/utils.dart';
import 'package:delivery_up_poc_1/widgets/base_scaffold.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';

class StoreDetailScreen extends StatefulWidget {
  const StoreDetailScreen({
    super.key,
    required this.id,
    required this.name,
    required this.fav,
  });

  final int id;
  final String name;
  final bool fav;

  @override
  State<StoreDetailScreen> createState() => _StoreDetailScreenState();
}

class _StoreDetailScreenState extends State<StoreDetailScreen> {
  late bool favorite;

  @override
  void initState() {
    favorite = widget.fav;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            context.back();
          },
          icon: Icon(Icons.arrow_back_ios),
        ),
        title: Text(
          widget.name,
          style: TextStyle(fontSize: 24, fontWeight: .bold),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              await _fav(favorite);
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
        toolbarHeight: 80,
        backgroundColor: Colors.white,
        bottom: PreferredSize(preferredSize: .fromHeight(1), child: Divider()),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: FutureBuilder(
          future: _load(widget.id),
          builder: (context, snapshot) {
            if (snapshot.connectionState == .waiting) {
              return Center(child: CircularProgressIndicator());
            }

            final data = snapshot.data;
            if (data == null) return Center(child: Text('조회할 수 없습니다.'));

            return SingleChildScrollView(
              child: Column(
                spacing: 18,
                crossAxisAlignment: .start,
                children: [
                  Container(
                    width: .infinity,
                    height: 100,
                    clipBehavior: .hardEdge,
                    decoration: BoxDecoration(
                      borderRadius: .circular(12),
                      image: DecorationImage(
                        image: NetworkImage(data.imageUrl),
                        fit: .fill,
                      ),
                    ),
                  ),

                  Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        data.name,
                        style: TextStyle(fontWeight: .bold, fontSize: 24),
                      ),

                      Row(
                        spacing: 8,
                        children: [
                          Icon(Icons.star, color: yellow, size: 18),
                          Text(
                            '${data.rating}'.padLeft(2),
                            style: TextStyle(color: yellow),
                          ),
                          Text(
                            '최소 ${data.minOrderPrice}원'.padLeft(2),
                            style: TextStyle(),
                          ),
                          Text(
                            '배달팁 ${data.deliveryFee}원'.padLeft(2),
                            style: TextStyle(),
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
                    children: data.menus
                        .map(
                          (e) => Column(
                            spacing: 12,
                            children: [
                              GestureDetector(
                                behavior: .opaque,
                                onTap: () {
                                  _Bottom(model: e, store: data).show(context);
                                },
                                child: Row(
                                  spacing: 12,
                                  children: [
                                    ClipRRect(
                                      borderRadius: .circular(12),
                                      clipBehavior: .hardEdge,
                                      child: SizedBox.square(
                                        dimension: 80,
                                        child: Image.network(
                                          e.imageUrl,
                                          fit: .fill,
                                        ),
                                      ),
                                    ),

                                    Expanded(
                                      child: Column(
                                        spacing: 4,
                                        mainAxisAlignment: .spaceAround,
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
                                            style: TextStyle(),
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
                              ),

                              SizedBox(width: .infinity, child: Divider()),
                            ],
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Bottom extends StatefulWidget {
  const _Bottom({super.key, required this.model, required this.store});

  final Menu model;
  final StoreDetailModel store;

  show(context) => showModalBottomSheet(
    enableDrag: true,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    constraints: .tightFor(height: 600),
    showDragHandle: true,
    context: context,
    builder: (context) => this,
  );

  @override
  State<_Bottom> createState() => _BottomState();
}

class _BottomState extends State<_Bottom> {
  late OrderItem order;

  @override
  void initState() {
    order = OrderItem(menu: widget.model);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final model = widget.model;
    return Padding(
      padding: const EdgeInsets.all(18.0),
      child: Column(
        spacing: 24,
        crossAxisAlignment: .start,
        children: [
          Text(model.name, style: TextStyle(fontWeight: .bold, fontSize: 24)),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                spacing: 12,
                children: model.options.map((e) {
                  return Card(
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(18.0),
                      child: RadioGroup<Item>(
                        onChanged: (value) {},
                        groupValue: e.items
                            .where((element) => order.options.contains(element))
                            .firstOrNull,
                        child: Column(
                          crossAxisAlignment: .start,
                          spacing: 12,
                          children: [
                            Text(
                              e.group,
                              style: TextStyle(fontSize: 18, fontWeight: .bold),
                            ),

                            ...e.items.map(
                              (i) => Row(
                                children: [
                                  Radio<Item>(value: i),
                                  Text(i.name),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      mainAxisAlignment: .spaceAround,
                      children: [
                        IconButton(
                          onPressed: () {
                            setState(() {
                              order.quantity = max(1, order.quantity - 1);
                            });
                          },
                          icon: Icon(Icons.remove),
                        ),
                        Text(
                          '${order.quantity}',
                          style: TextStyle(fontSize: 18, fontWeight: .bold),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              order.quantity++;
                            });
                          },
                          icon: Icon(Icons.add),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      if (appCtrl.order != null &&
                          appCtrl.order?.store.id != widget.store.id) {
                        await showCupertinoDialog(
                          context: context,
                          builder: (context) => CupertinoAlertDialog(
                            title: Text('장바구니를 초기화 하시겠습니까?'),
                            actions: [
                              CupertinoButton(
                                onPressed: () {
                                  context.back();
                                },
                                child: Text('취소'),
                              ),
                              CupertinoButton(
                                onPressed: () {
                                  appCtrl.order = OrderModel(
                                    store: widget.store,
                                  );
                                  context.back();
                                },
                                child: Text('확인'),
                              ),
                            ],
                          ),
                        );

                        if (appCtrl.order != null &&
                            appCtrl.order?.store.id != widget.store.id) {
                          return;
                        }
                      }

                      appCtrl.order?.items.add(order);
                    },
                    child: Text('담기'),
                  ),
                ],
              ),
            ),
          ),

          Row(
            spacing: 12,
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    context.go(BuketScreen());
                  },
                  child: Text('장바구니 이동'),
                ),
              ),
              Text('가격 : ${order.quantity * model.price}원'),
            ],
          ),
        ],
      ),
    );
  }
}

Future _fav(bool fav) async {
  try {
    if (fav) {
      final res = await delete(
        Uri.parse('$baseUrl/stores/1/favorite'),
        headers: authHeader,
      );
    } else {
      final res = await post(
        Uri.parse('$baseUrl/stores/1/favorite'),
        headers: authHeader,
      );
    }
  } catch (e, s) {
    print(e);
    print(s);
  }
}

Future<StoreDetailModel?> _load(int id) async {
  try {
    final res = await get(
      Uri.parse('$baseUrl/stores/$id'),
      headers: authHeader,
    );

    final body = jsonDecode(res.body);

    if (res.statusCode == 200) {
      return StoreDetailModel.fromJson(body['data']);
    }
  } catch (e, s) {
    print(e);
    print(s);
  }
  return null;
}
