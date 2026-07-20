import 'dart:convert';
import 'dart:io';

import 'package:delivery_up_poc_5/models/order_model.dart';
import 'package:delivery_up_poc_5/widgets/base_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart';
import 'package:image_picker/image_picker.dart';

import 'package:path/path.dart' as p;

import '../utils.dart';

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
      appBar: AppBar(title: Text('주문내역')),
      child: SingleChildScrollView(
        child: FutureBuilder<List<OrderHisModel>>(
          future: get(Uri.parse('$baseUrl/orders'), headers: authHeader).then((
            value,
          ) {
            try {
              final body = jsonDecode(value.body);
              if (value.statusCode == 200) {
                return (body['data'] as List)
                    .map((e) => OrderHisModel.fromJson(e))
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

            if (data == null || data.isEmpty)
              return Center(child: Text('조회할 수 없습니다.'));

            return Column(
              children: data
                  .map(
                    (e) => Card(
                      child: Column(
                        spacing: 12,
                        children: [
                          Text(e.storeName),
                          Text(e.summary),
                          Text(
                            '${e.orderedAt.year}-${e.orderedAt.month}-${e.orderedAt.day}/${e.orderedAt.hour}:${e.orderedAt.minute}',
                          ),
                          Text(e.status.l),

                          ElevatedButton(
                            onPressed: e.reviewed
                                ? null
                                : () async {
                                    await _Bottom(order: e).show(context);
                                    setState(() {});
                                  },
                            child: Text(e.reviewed ? '리뷰 완료' : '리뷰 작성'),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ),

      /*
        주문 내역 화면에는 주문 목록이 표시되어야 한다.
        주문 목록은 REST API로 표시한다.
    주문 카드에는 가게명, 주문 메뉴 요약, 주문일시, 결제금액, 주문상태가 표시되어야 한다.
*/
    );
  }
}

class _Bottom extends StatefulWidget {
  const _Bottom({super.key, required this.order});

  final OrderHisModel order;

  show(context) =>
      showModalBottomSheet(context: context, builder: (context) => this);

  @override
  State<_Bottom> createState() => _BottomState();
}

class _BottomState extends State<_Bottom> {
  int star = 0;

  final review = TextEditingController();

  XFile? image;

  @override
  Widget build(BuildContext context) {
    ImageProvider? provider;

    if (image != null) {
      final file = File(image!.path);

      if (file.existsSync()) {
        provider = FileImage(file);
      } else {
        provider = AssetImage(file.path);
      }
    }
    return Column(
      children: [
        Row(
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
                color: index < star ? Colors.yellow : Colors.black,
              ),
            ),
          ),
        ),

        GestureDetector(
          onTap: () async {
            image = await ImagePicker().pickImage(source: .gallery);
            setState(() {});
          },
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.grey,
              image: provider == null ? null : DecorationImage(image: provider),
            ),
          ),
        ),

        TextField(
          maxLength: 300,
          controller: review,
          decoration: InputDecoration(hintText: '리뷰 내용'),
        ),

        ElevatedButton(
          onPressed: () {
            if (star <= 0) {
              '별점은 필수 입력 값 입니다.'.snack();
              return;
            }

            post(
              Uri.parse('$baseUrl/reviews'),
              headers: {...baseHeader, ...authHeader},
              body: jsonEncode({
                "orderId": widget.order.orderId,
                "rating": star,
                "content": review.text,
              }),
            ).then((value) async {
              try {
                final body = jsonDecode(value.body);

                print(body);
                if (value.statusCode == 201) {
                  '리뷰가 등록되었습니다'.snack();
                  final id = body['data']['reviewId'];
                  if (image != null) {
                    final req = MultipartRequest(
                      'POST',
                      Uri.parse('$baseUrl/reviews/$id/image'),
                    );

                    req.headers.addAll(authHeader);

                    final file = File(image!.path);
                    req.files.add(
                      file.existsSync()
                          ? await .fromPath(
                              'image',
                              image!.path,
                              contentType: MediaType.parse('image/*'),
                            )
                          : .fromBytes(
                              'image',
                              filename: p.basename(file.path),
                              (await rootBundle.load(
                                file.path,
                              )).buffer.asUint8List(),
                              contentType: MediaType.parse('image/*'),
                            ),
                    );
                    final res = await Response.fromStream(await req.send());
                    final body = jsonDecode(res.body);
                    print(body);
                  }

                  context.back();
                }
              } catch (e, s) {
                print(e);
                print(s);
              }
            });
          },
          child: Text('등록'),
        ),
      ],
    );
  }

  /*
  리뷰 작성 폼은 별점(1~5), 사진 첨부, 리뷰 내용 입력으로 구성되어야 한다*/
}
