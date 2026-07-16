import 'dart:convert';

import 'package:delivery_up_poc_2/app_ctrl.dart';
import 'package:delivery_up_poc_2/models/address_model.dart';
import 'package:delivery_up_poc_2/utils.dart';
import 'package:delivery_up_poc_2/widgets/base_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';

enum Address {
  HOME('HOME', '집', Icons.location_on_outlined),
  COMPANY('COMPANY', '회사', Icons.location_city_outlined),
  ETC('ETC', '기타', Icons.more_horiz_outlined);

  final String v;
  final String l;
  final IconData i;

  const Address(this.v, this.l, this.i);
}

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  List<int> remove = [];

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          onPressed: () {
            context.back();
          },
          icon: Icon(Icons.arrow_back_ios, size: 32),
        ),
        toolbarHeight: 80,
        title: Text('배송지 관리', style: TextStyle(fontWeight: .bold)),
        bottom: PreferredSize(preferredSize: .fromHeight(1), child: Divider()),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          spacing: 24,
          children: [
            FutureBuilder(
              future: loadAddress(),
              builder: (context, asyncSnapshot) {
                if (asyncSnapshot.connectionState == .waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                final data = asyncSnapshot.data
                  ?..removeWhere((element) => remove.contains(element.id));

                if (data == null) {
                  return Center(child: Text('조회할 수 없습니다.'));
                }

                return Column(
                  spacing: 24,
                  children: data
                      .map(
                        (e) => GestureDetector(
                          behavior: .opaque,
                          onTap: () {
                            setState(() {
                              appCtrl.address = e;
                            });
                          },
                          child: Row(
                            crossAxisAlignment: .start,
                            spacing: 12,
                            children: [
                              Icon(e.label.i, color: yellow, fontWeight: .bold),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: .start,
                                  spacing: 6,
                                  children: [
                                    Row(
                                      spacing: 12,
                                      children: [
                                        Text(
                                          e.label.l,
                                          style: TextStyle(
                                            color: yellow,
                                            fontWeight: .bold,
                                            fontSize: 18,
                                          ),
                                        ),

                                        if (appCtrl.address?.id == e.id)
                                          Card(
                                            color: .lerp(
                                              yellow,
                                              Colors.white,
                                              .8,
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 6.0,
                                                    horizontal: 12,
                                                  ),
                                              child: Text(
                                                '대표',
                                                style: TextStyle(
                                                  fontWeight: .bold,
                                                  fontSize: 14,
                                                  color: yellow,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),

                                    Text(
                                      e.address,
                                      style: TextStyle(
                                        fontWeight: .bold,
                                        fontSize: 15,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    Text(
                                      e.addressDetail,
                                      style: TextStyle(
                                        fontWeight: .bold,
                                        fontSize: 14,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    remove.add(e.id);
                                  });
                                },
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: .circular(12),
                  side: BorderSide(color: yellow),
                ),
                padding: .symmetric(vertical: 16),
                backgroundColor: Colors.white,
              ),
              onPressed: () async {
                await _Bottom().show(context);
                setState(() {});
              },
              child: Row(
                spacing: 12,
                mainAxisAlignment: .center,
                children: [
                  Icon(Icons.add, color: yellow, size: 32),

                  Text(
                    '배송지 추가',
                    style: TextStyle(
                      fontWeight: .bold,
                      fontSize: 20,
                      color: yellow,
                    ),
                  ),
                ],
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
    context: context,
    builder: (context) => this,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    showDragHandle: true,
    enableDrag: true,
  );

  @override
  State<_Bottom> createState() => _BottomState();
}

class _BottomState extends State<_Bottom> {
  final address = TextEditingController();
  final addressDetail = TextEditingController();

  Address? label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        spacing: 24,
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: [
          Text('배송지 추가', style: TextStyle(fontWeight: .bold, fontSize: 22)),

          Column(
            spacing: 4,
            crossAxisAlignment: .start,
            children: [
              Row(
                spacing: 8,
                children: [
                  Text('주소', style: TextStyle(fontWeight: .bold, fontSize: 16)),
                  Text(
                    '*',
                    style: TextStyle(
                      fontWeight: .bold,
                      fontSize: 16,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
              TextField(
                controller: address,
                decoration: InputDecoration(
                  fillColor: Colors.white,
                  filled: true,
                  border: OutlineInputBorder(),
                  hintText: '예) 서울시 강남구 테혜란로 123',
                ),
              ),
            ],
          ),

          Column(
            spacing: 4,
            crossAxisAlignment: .start,
            children: [
              Text('상세주소', style: TextStyle(fontWeight: .bold, fontSize: 16)),
              TextField(
                maxLength: 50,
                controller: addressDetail,
                decoration: InputDecoration(
                  fillColor: Colors.white,
                  filled: true,
                  border: OutlineInputBorder(),
                  hintText: '동-호수를 입력하세요 (최대 50자)',
                ),
              ),
            ],
          ),

          Column(
            spacing: 4,
            crossAxisAlignment: .start,
            children: [
              Text('라벨', style: TextStyle(fontWeight: .bold, fontSize: 22)),

              Row(
                spacing: 12,
                children: Address.values.map((e) {
                  final act = label == e;

                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: .zero,
                      backgroundColor: act ? yellow : Colors.white70,
                      padding: .symmetric(vertical: 8, horizontal: 18),
                    ),
                    onPressed: () {
                      setState(() {
                        label = e;
                      });
                    },
                    child: Text(
                      e.l,
                      style: TextStyle(
                        fontWeight: .bold,
                        color: act ? Colors.white : Colors.black87,
                        fontSize: 16,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: yellow,
              padding: .symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: .circular(12)),
            ),
            onPressed: () {
              if (label == null || address.text.trim().isEmpty) {
                '필수 값을 입력해 주세요'.toast();
                return;
              }

              post(
                Uri.parse('$baseUrl/addresses'),
                headers: {...authHeader, ...baseHeader},
                body: jsonEncode({
                  "address": address.text,
                  "addressDetail": addressDetail.text,
                  "label": label!.v,
                }),
              ).then((value) {
                try {
                  final body = jsonDecode(value.body);
                  print(body);
                  if (value.statusCode == 201) {
                    context.back();
                  }
                } catch (e, s) {
                  {
                    print(e);
                    print(s);
                  }
                }
              });
            },
            child: Row(
              mainAxisAlignment: .center,
              children: [
                Text(
                  '저장',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: .bold,
                    fontSize: 20,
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

Future<List<AddressModel>> loadAddress() async {
  try {
    final res = await get(Uri.parse('$baseUrl/addresses'), headers: authHeader);

    final body = jsonDecode(res.body);
    if (res.statusCode == 200) {
      return (body['data'] as List)
          .map((e) => AddressModel.fromJson(e))
          .toList();
    }
  } catch (e, s) {
    print(e);
    print(s);
  }

  return [];
}
