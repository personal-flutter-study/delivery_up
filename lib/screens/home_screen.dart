import 'dart:convert';

import 'package:delivery_up_poc_5/models/store_model.dart';
import 'package:delivery_up_poc_5/screens/store_detail_screen.dart';
import 'package:delivery_up_poc_5/widgets/base_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';

import '../utils.dart';

enum Cate {
  WH('', '전체'),
  CHICKEN('CHICKEN', '치킨'),
  BUNSIK('BUNSIK', '분식'),
  CAFE('CAFE', '카페'),
  KOREAN('KOREAN', '한식');

  final String v;
  final String l;

  const Cate(this.v, this.l);
}

enum Sort {
  DEFAULT('DEFAULT', '기본순'),
  RATING('RATING', '별점 높은순'),
  MIN_ORDER('MIN_ORDER', '최소주문금액 낮은순'),
  DELIVERY_FEE('DELIVERY_FEE', '배달팁 낮은순');

  final String v;
  final String l;

  const Sort(this.v, this.l);
}

/*
상단 카테고리 필터는 다중 선택이 가능하다. (예: 치킨, 분식, 카페, 한식 등)
카테고리를 선택하면 선택한 카테고리에 해당하는 가게만 목록에 표시되어야 한다.
정렬 옵션(기본순, 별점 높은순, 최소주문금액 낮은순, 배달팁 낮은순)을 선택할 수 있어야 한다.
*/

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final keyword = TextEditingController();

  List<Cate> cates = [];
  Sort sort = .DEFAULT;

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      appBar: AppBar(title: Text('홈')),
      child: Column(
        children: [
          TextField(
            controller: keyword,
            onSubmitted: (value) {
              setState(() {});
            },
          ),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  children: Cate.values
                      .map(
                        (e) => ElevatedButton(
                          onPressed: () {
                            setState(() {
                              setState(() {
                                if (!cates.remove(e)) cates.add(e);
                              });
                            });
                          },
                          child: Row(
                            mainAxisSize: .min,
                            spacing: 8,
                            children: [
                              Text(e.l),
                              if (cates.contains(e)) Icon(Icons.check),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
          PopupMenuButton<Sort>(
            onSelected: (value) {
              setState(() {
                sort = value;
              });
            },
            itemBuilder: (context) => Sort.values
                .map((e) => PopupMenuItem(value: e, child: Text(e.l)))
                .toList(),
            child: Text(sort.l),
          ),

          Expanded(
            child: FutureBuilder<List<StoreModel>>(
              future:
                  get(
                    Uri.parse('$baseUrl/stores').replace(
                      queryParameters: {
                        'categories': cates.fold(
                          '',
                          (previousValue, element) =>
                              '$previousValue,${element.v}',
                        ),
                        'sort': sort.v,
                        'keyword': keyword.text,
                      },
                    ),
                    headers: authHeader,
                  ).then(
                    (value) {
                      try {
                        final body = jsonDecode(value.body);
                        if (value.statusCode == 200) {
                          return (body['data'] as List)
                              .map((e) => StoreModel.fromJson(e))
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
                    },
                  ),
              builder: (context, asyncSnapshot) {
                if (asyncSnapshot.connectionState == .waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                final data = asyncSnapshot.data;

                if (data == null || data.isEmpty)
                  return Center(child: Text('조회할 수 없습니다.'));

                return SingleChildScrollView(
                  child: Column(
                    children: data
                        .map(
                          (e) => GestureDetector(
                            onTap: () async {
                              await context.go(StoreDetailScreen(store: e));
                              setState(() {});
                            },
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(28.0),
                                child: Column(
                                  spacing: 12,
                                  children: [
                                    Image.network(e.imageUrl),

                                    Text(e.name),
                                    Row(
                                      spacing: 8,
                                      children: [
                                        Icon(Icons.star),
                                        Text(e.rating.toString().padLeft(2)),
                                        Text('최소 ${e.minOrderPrice}'),
                                      ],
                                    ),
                                    Text('배달팁 ${e.deliveryFee}'),

                                    Text(e.category.l),
                                    /*

                                                        가게 카드에는 가게 이미지, 가게명, 별점, 최소주문금액, 배달팁, 카테고리가 표시되어야 한다.
                                                  */
                                  ],
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
