import 'dart:convert';

import 'package:delivery_up_poc_5/app_ctrl.dart';
import 'package:delivery_up_poc_5/models/address_model.dart';
import 'package:delivery_up_poc_5/widgets/base_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';

import '../utils.dart';

enum AddLabel {
  HOME('HOME', '집'),
  COMPANY('COMPANY', '회사'),
  ETC('ETC', '기타');

  final String v;
  final String l;

  const AddLabel(this.v, this.l);
} /*
배송지 추가 폼은 주소, 상세주소, 라벨(집/회사/기타) 입력으로 구성되어야 한다.*/

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      appBar: AppBar(title: Text('배송지 관리')),
      child: SingleChildScrollView(
        child: Column(
          children: [
            FutureBuilder<List<AddressModel>>(
              future: appCtrl.loadAddress,
              builder: (context, asyncSnapshot) {
                if (asyncSnapshot.connectionState == .waiting) {
                  return Center(child: CircularProgressIndicator());
                }
        
                final data = asyncSnapshot.data
                  ?..removeWhere(
                    (element) => appCtrl.remove.contains(element.id),
                  );
        
                if (data == null || data.isEmpty) {
                  return Center(child: Text('조회할 수 없습니다.'));
                }
        
                print('변경 값 : ${appCtrl.address}');
        
                return Column(
                  children: data
                      .map(
                        (e) => GestureDetector(
                          onTap: () {
                            setState(() {
                              appCtrl.address = e.id;
                              print(appCtrl.address);
                            });
                          },
                          child: Card(
                            child: Column(
                              spacing: 12,
                              children: [
                                Row(
                                  spacing: 12,
                                  children: [
                                    Text(e.address),
        
                                    if (appCtrl.address == e.id) Text('대표'),
                                  ],
                                ),
                                Text(e.addressDetail ?? '미정'),
                                Text(e.label.l),
        
                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      appCtrl.remove.add(e.id);
                                    });
                                  },
                                  icon: Icon(Icons.delete),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),
                );
        
                /*
                배송지 항목에는 라벨, 주소, 상세주소가 표시되어야 한다.
        */
              },
            ),
            ElevatedButton(
              onPressed: () async {
                await _Bottom().show(context);
                setState(() {});
              },
              child: Text('배송지 추가'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bottom extends StatefulWidget {
  const _Bottom({super.key});

  show(context) =>
      showModalBottomSheet(context: context, builder: (context) => this);

  @override
  State<_Bottom> createState() => _BottomState();
}

class _BottomState extends State<_Bottom> {
  final address = TextEditingController();
  final addressDetail = TextEditingController();

  AddLabel? addLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: address,
          decoration: InputDecoration(hintText: '주소'),
        ),
        TextField(
          controller: addressDetail,
          maxLength: 50,
          decoration: InputDecoration(hintText: '상세주소'),
        ),

        Row(
          children: AddLabel.values
              .map(
                (e) => ElevatedButton(
                  onPressed: () {
                    setState(() {
                      addLabel = e;
                    });
                  },
                  child: Row(
                    children: [Text(e.l), if (addLabel == e) Icon(Icons.check)],
                  ),
                ),
              )
              .toList(),
        ),

        ElevatedButton(
          onPressed: () {
            if (addLabel == null || address.text.isEmpty) {
              '필수 값을 입력해 주세요'.snack();
              return;
            }
            post(
              Uri.parse('$baseUrl/addresses'),
              headers: {...baseHeader, ...authHeader},
              body: jsonEncode({
                "address": address.text,
                "addressDetail": addressDetail.text,
                "label": addLabel!.v,
              }),
            ).then((value) {
              try {
                final body = jsonDecode(value.body);
                print(body);

                if (value.statusCode == 201) {
                  context.back();
                }
              } catch (e, s) {
                print(e);
                print(s);
              }
            });
          },
          child: Text('저장'),
        ),
      ],
    );
  }

  /*
  송지 추가 폼은 주소, 상세주소, 라벨(집/회사/기타) 입력으로 구성되어야 한다.
*/
}
