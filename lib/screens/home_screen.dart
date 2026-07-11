import 'dart:convert';
import 'dart:math';

import 'package:delivery_up_poc_1/models/store_model.dart';
import 'package:delivery_up_poc_1/screens/store_detail_screen.dart';
import 'package:delivery_up_poc_1/utils.dart';
import 'package:delivery_up_poc_1/widgets/base_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';

enum Sort {
  DEFAULT('DEFAULT', '기본순'),
  RATING('RATING', '별점 높은순'),
  MIN_ORDER('MIN_ORDER', '최소주문금액 낮은순'),
  DELIVERY_FEE('DELIVERY_FEE', '배달팁 낮은순');

  final String v;
  final String l;

  const Sort(this.v, this.l);
}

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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Sort sort = .DEFAULT;
  final List<Cate> cates = [];

  final word = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      appBar: AppBar(
        title: Row(
          spacing: 8,
          children: [
            Icon(Icons.location_on_outlined),
            Text('서울시 강남구', style: TextStyle(fontSize: 24, fontWeight: .bold)),
            Icon(Icons.arrow_forward_ios),
          ],
        ),
        toolbarHeight: 80,
        backgroundColor: Colors.white,
        bottom: PreferredSize(preferredSize: .fromHeight(1), child: Divider()),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18.0),
        child: Column(
          spacing: 12,
          children: [
            TextField(
              onSubmitted: (value) {
                setState(() {});
              },
              controller: word,
              decoration: InputDecoration(
                border: ShapedInputBorder(
                  shape: RoundedRectangleBorder(borderRadius: .circular(12)),
                ),
                filled: true,
                fillColor: Colors.black12,
                prefixIcon: Icon(Icons.search),
                hintText: '가게 메뉴를 검색해 보세요',
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: Cate.values
                        .map(
                          (e) => ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              foregroundColor: cates.contains(e)
                                  ? Colors.white
                                  : Colors.black54,
                              backgroundColor: cates.contains(e)
                                  ? yellow
                                  : Colors.white60,
                              iconColor: Colors.white,
                            ),
                            onPressed: () {
                              setState(() {
                                if (!cates.remove(e)) cates.add(e);
                              });
                            },
                            child: Row(
                              mainAxisSize: .min,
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

            Row(
              children: [
                PopupMenuButton(
                  onSelected: (value) {
                    setState(() {
                      sort = value;
                    });
                  },
                  itemBuilder: (context) => Sort.values
                      .map((e) => PopupMenuItem(child: Text(e.l), value: e))
                      .toList(),
                  child: Row(
                    spacing: 8,
                    children: [
                      Icon(Icons.description_outlined),
                      Text('${sort.l} •'),
                      Text(
                        '${cates.length}개 선택됨',
                        style: TextStyle(color: yellow, fontWeight: .bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            Expanded(
              child: SingleChildScrollView(
                child: FutureBuilder(
                  future: _load(
                    keyword: word.text,
                    sort: sort.v,
                    categories: cates.fold(
                      '',
                      (previousValue, element) => '$previousValue,${element.v}',
                    ),
                  ),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == .waiting) {
                      return Center(child: CircularProgressIndicator());
                    }

                    final data = snapshot.data;
                    if (data == null || data.isEmpty) {
                      return Center(child: Text('조회할 수 없습니다.'));
                    }

                    return Column(
                      spacing: 12,
                      children: data
                          .map(
                            (e) => GestureDetector(
                              onTap: () async {
                                await context.go(
                                  StoreDetailScreen(
                                    id: e.id,
                                    fav: e.favorite,
                                    name: e.name,
                                  ),
                                );
                                setState(() {});
                              },
                              child: Card(
                                color: Colors.white,
                                child: Padding(
                                  padding: const EdgeInsets.all(18.0),
                                  child: Row(
                                    crossAxisAlignment: .start,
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
                                            Row(
                                              spacing: 8,
                                              children: [
                                                Icon(
                                                  Icons.star,
                                                  color: yellow,
                                                  size: 18,
                                                ),
                                                Text(
                                                  '${e.rating}'.padLeft(2),
                                                  style: TextStyle(
                                                    color: yellow,
                                                  ),
                                                ),
                                                Text(
                                                  '최소 ${e.minOrderPrice}원'
                                                      .padLeft(2),
                                                  style: TextStyle(),
                                                ),
                                              ],
                                            ),
                                            Text(
                                              '${e.category}',
                                              style: TextStyle(),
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
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    );

                    //가게 카드에는 가게 이미지, 가게명, 별점, 최소주문금액, 배달팁, 카테고리가 표시되어야 한다
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<List<StoreModel>?> _load({categories, sort, keyword}) async {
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

  return null;
}
