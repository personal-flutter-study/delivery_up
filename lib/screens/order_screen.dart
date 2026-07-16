import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:delivery_up_poc_2/models/order_model.dart';
import 'package:delivery_up_poc_2/utils.dart';
import 'package:delivery_up_poc_2/widgets/base_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:image_picker/image_picker.dart';

OrderModel? orderModel;

enum OrderStatus {
  ACCEPTED('ACCEPTED', '접수완료'),
  COOKING('COOKING', '조리중'),
  DELIVERING('DELIVERING', '배달중'),
  DELIVERED('DELIVERED', '배달완료'),
  CANCELLED('CANCELLED', '취소완료');

  final String v;
  final String l;

  const OrderStatus(this.v, this.l);
}

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      appBar: AppBar(
        toolbarHeight: 80,
        title: Text('주문 내역', style: TextStyle(fontWeight: .bold)),
        backgroundColor: Colors.white70,
        bottom: PreferredSize(preferredSize: .fromHeight(1), child: Divider()),
      ),
      child: FutureBuilder<List<OrderResModel>>(
        future: get(Uri.parse('$baseUrl/orders'), headers: authHeader).then((
          value,
        ) {
          try {
            final body = jsonDecode(value.body);

            if (value.statusCode == 200) {
              return (body['data'] as List)
                  .map((e) => OrderResModel.fromJson(e))
                  .toList();
            }
          } catch (e, s) {
            print(e);
            print(s);
          }

          return [];
        }),
        builder: (context, asyncSnapshot) {
          if (asyncSnapshot.connectionState == .waiting) {
            return Center(child: CircularProgressIndicator());
          }

          final data = asyncSnapshot.data;

          if (data == null || data.isEmpty) {
            return Center(child: Text('조회할 수 없습니다.'));
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(28.0),
              child: Column(
                spacing: 18,
                children: data
                    .map(
                      (e) => Card(
                        color: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(22.0),
                          child: Column(
                            crossAxisAlignment: .start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      e.storeName,
                                      style: TextStyle(
                                        fontWeight: .bold,
                                        fontSize: 20,
                                      ),
                                    ),
                                  ),

                                  Card(
                                    color: .lerp(
                                      Colors.green,
                                      Colors.white,
                                      .8,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 4.0,
                                        horizontal: 12,
                                      ),
                                      child: Text(
                                        e.status.l,
                                        style: TextStyle(
                                          color: Colors.green,
                                          fontWeight: .bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              Text(
                                '${e.summary} - ${e.orderedAt}',
                                style: TextStyle(color: Colors.black54),
                              ),
                              Text(
                                '결재금액 ${e.totalPrice}',
                                style: TextStyle(color: Colors.black54),
                              ),

                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  minimumSize: .zero,
                                  padding: .symmetric(
                                    vertical: 2,
                                    horizontal: 24,
                                  ),
                                  backgroundColor: yellow,
                                ),
                                onPressed: e.reviewed
                                    ? null
                                    : () {
                                        _Bottom(model: e).show(context);
                                      },
                                child: Text(
                                  e.reviewed ? '리뷰 완료' : '리뷰 작성',
                                  style: TextStyle(
                                    fontWeight: .bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Bottom extends StatefulWidget {
  const _Bottom({super.key, required this.model});

  final OrderResModel model;

  show(context) => showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    enableDrag: true,
    showDragHandle: true,
    builder: (context) => this,
  );

  @override
  State<_Bottom> createState() => _BottomState();
}

int star = 0;

XFile? image;

final review = TextEditingController();

class _BottomState extends State<_Bottom> {
  @override
  Widget build(BuildContext context) {
    final model = widget.model;

    ImageProvider? provider;

    if (image != null) {
      final file = File(image!.path);
      if (file.existsSync()) {
        provider = FileImage(file);
      } else {
        provider = AssetImage(file.path);
      }
    }

    return Padding(
      padding: const EdgeInsets.all(28.0),
      child: Column(
        spacing: 18,
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: [
          Column(
            crossAxisAlignment: .start,
            spacing: 4,
            children: [
              Text('리뷰 작성', style: TextStyle(fontWeight: .bold, fontSize: 24)),
              Text(model.storeName, style: TextStyle(color: Colors.black54)),
            ],
          ),

          Column(
            crossAxisAlignment: .start,
            children: [
              Text('별점', style: TextStyle(fontWeight: .bold, fontSize: 18)),
              Row(
                spacing: 18,
                children: List.generate(
                  5,
                  (index) => IconButton(
                    onPressed: () {
                      setState(() {
                        star = index + 1;
                      });
                    },
                    icon: Icon(
                      Icons.star,
                      color: index < star ? yellow : Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),

          Column(
            crossAxisAlignment: .start,
            children: [
              Text('사진 첨부', style: TextStyle(fontWeight: .bold, fontSize: 18)),
              GestureDetector(
                onTap: () async {
                  image = await ImagePicker().pickImage(source: .gallery);
                  setState(() {});
                },
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    border: .all(color: Colors.black54),
                    image: provider == null
                        ? null
                        : DecorationImage(image: provider),
                  ),
                ),
              ),
            ],
          ),

          Column(
            crossAxisAlignment: .start,
            spacing: 4,
            children: [
              Text('리뷰 내용', style: TextStyle(fontWeight: .bold, fontSize: 18)),
              TextField(
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white70,
                  hintText: '맛과 배달에 대한 후기를 남겨주세요 (최대 300자)',
                ),
              ),
            ],
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: yellow),
            onPressed: () {
              if (star <= 0) {
                '별점을 선택해 주세요'.toast();
              }
              post(
                Uri.parse('$baseUrl/reviews'),
                headers: {...authHeader, ...baseHeader},
                body: jsonEncode({
                  "orderId": model.orderId,
                  "rating": star,
                  "content": review.text,
                }),
              ).then((value) async {
                try {
                  final body = jsonDecode(value.body);

                  if (value.statusCode == 201) {
                    final id = body['data']['reviewId'];

                    '리뷰가 등록되었습니다.'.toast();
                    context.back();

                    if (id != null && image != null) {
                      final req = MultipartRequest(
                        'POST',
                        Uri.parse('$baseUrl/reviews$id'),
                      );

                      req.headers.addAll(authHeader);

                      req.files.add(
                        await MultipartFile.fromPath(image!.path, 'image/*'),
                      );

                      final res = await Response.fromStream(await req.send());
                    }
                  }
                } catch (e, s) {
                  print(e);
                  print(s);
                }
              });
            },
            child: Row(
              mainAxisAlignment: .center,
              children: [
                Text(
                  '등록',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: .bold,
                    fontSize: 16,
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
