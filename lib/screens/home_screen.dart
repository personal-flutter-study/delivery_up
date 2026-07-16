import 'dart:convert';

import 'package:delivery_up_poc_2/app_ctrl.dart';
import 'package:delivery_up_poc_2/models/store_model.dart';
import 'package:delivery_up_poc_2/screens/store_detail_screen.dart';
import 'package:delivery_up_poc_2/utils.dart';
import 'package:delivery_up_poc_2/widgets/base_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';

enum Category {
  WH('', '전체'),
  CHICKEN('CHICKEN', '치킨'),
  BUNSIK('BUNSIK', '분식'),
  CAFE('CAFE', '카페'),
  KOREAN('KOREAN', '한식');

  final String v;
  final String l;

  const Category(this.v, this.l);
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

Sort sort = .DEFAULT;
List<Category> categories = [];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final search = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      appBar: AppBar(
        toolbarHeight: 80,
        backgroundColor: Colors.white,
        title: Row(
          spacing: 8,
          children: [
            Icon(Icons.location_on_outlined, size: 38),
            Text(
              '${appCtrl.address?.address}',
              style: TextStyle(fontWeight: .bold),
            ),
            Icon(Icons.arrow_forward_ios, size: 24),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          spacing: 12,
          children: [
            TextField(
              onSubmitted: (value) {
                setState(() {});
              },
              controller: search,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white70,
                prefixIcon: Icon(Icons.search, color: Colors.white60),
                hintText: '가게 메뉴를 검색해보세요',
              ),
            ),

            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: Category.values.map((e) {
                      final act = categories.contains(e);
                      return ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: act ? yellow : Colors.white70,
                        ),
                        onPressed: () {
                          setState(() {
                            if (!categories.remove(e)) categories.add(e);
                          });
                        },
                        child: Text(
                          e.l,
                          style: TextStyle(
                            color: act ? Colors.white : Colors.black87,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),

            TextButton(
              onPressed: () async {
                await _Bottom().show(context);
                setState(() {});
              },
              child: Row(
                spacing: 8,
                children: [
                  Icon(Icons.description_outlined, color: Colors.black54),

                  Text(
                    '${sort.l} - 필터',
                    style: TextStyle(color: Colors.black54, fontWeight: .bold),
                  ),
                ],
              ),
            ),

            Expanded(
              child: FutureBuilder(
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
                      spacing: 12,
                      children: data
                          .map(
                            (e) => GestureDetector(
                              onTap: () async {
                                await context.go(StoreDetailScreen(store: e));
                                setState(() {});
                              },
                              behavior: .opaque,
                              child: Column(
                                spacing: 12,
                                children: [
                                  Row(
                                    spacing: 18,
                                    crossAxisAlignment: .start,
                                    children: [
                                      Image.network(
                                        e.imageUrl,
                                        width: 78,
                                        fit: .fitWidth,
                                      ),

                                      Expanded(
                                        child: Column(
                                          spacing: 8,
                                          crossAxisAlignment: .start,
                                          children: [
                                            Text(
                                              e.name,
                                              style: TextStyle(
                                                fontWeight: .bold,
                                                fontSize: 18,
                                              ),
                                            ),
                                            Row(
                                              spacing: 8,
                                              children: [
                                                Icon(Icons.star, color: yellow),
                                                Text(
                                                  e.rating.toString().padLeft(
                                                    2,
                                                  ),
                                                  style: TextStyle(
                                                    fontWeight: .bold,
                                                    color: yellow,
                                                  ),
                                                ),
                                                Text(
                                                  '최소 ${e.minOrderPrice}원',
                                                  style: TextStyle(
                                                    fontWeight: .bold,
                                                    color: Colors.black54,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Text(
                                              '배달 ${e.deliveryFee}원',
                                              style: TextStyle(
                                                fontWeight: .bold,
                                                color: Colors.black54,
                                              ),
                                            ),
                                            Text(
                                              e.category.l,
                                              style: TextStyle(
                                                fontWeight: .bold,
                                                color: Colors.black54,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      Icon(
                                        e.favorite
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: e.favorite
                                            ? Colors.red
                                            : Colors.grey,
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
                  );
                },
                future: _load(
                  categories: categories.map((e) => e.v).toList(),
                  sort: sort.v,
                  keyword: search.text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bottom extends StatefulWidget {
  const _Bottom({super.key});

  show(context) => showModalBottomSheet(
    isScrollControlled: true,
    enableDrag: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    context: context,
    builder: (context) => this,
  );

  @override
  State<_Bottom> createState() => _BottomState();
}

class _BottomState extends State<_Bottom> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28.0),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        spacing: 24,
        children: [
          Text('정렬', style: TextStyle(fontWeight: .bold, fontSize: 24)),

          RadioGroup<Sort>(
            groupValue: sort,
            onChanged: (value) {
              setState(() {
                sort = value ?? Sort.DEFAULT;
              });
            },
            child: Column(
              children: Sort.values
                  .map(
                    (e) => RadioListTile(
                      value: e,
                      title: Text(
                        e.l,
                        style: TextStyle(
                          fontWeight: .bold,
                          color: Colors.black54,
                        ),
                      ),
                      fillColor: .all(yellow),
                    ),
                  )
                  .toList(),
            ),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: yellow,
              padding: .symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: .circular(12)),
            ),
            onPressed: () {
              context.back();
            },
            child: Row(
              mainAxisAlignment: .center,
              children: [
                Text(
                  '적용하기',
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

Future<List<StoreModel>> _load({categories, sort, keyword}) async {
  try {
    final res = await get(
      Uri.parse('$baseUrl/stores').replace(
        queryParameters: {
          'categories': categories,
          'sort': sort,
          'keyword': keyword,
        }..removeWhere((key, value) => value == null),
      ),
      headers: authHeader,
    );

    final body = jsonDecode(res.body);

    if (res.statusCode == 200) {
      return (body['data'] as List).map((e) => StoreModel.fromJson(e)).toList();
    }
  } catch (e, s) {
    print(e);
    print(s);
  }

  return [];
}
