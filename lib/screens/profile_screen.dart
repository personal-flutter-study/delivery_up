import 'dart:convert';
import 'dart:io';

import 'package:delivery_up_poc_5/app_ctrl.dart';
import 'package:delivery_up_poc_5/screens/address_screen.dart';
import 'package:delivery_up_poc_5/utils.dart';
import 'package:delivery_up_poc_5/widgets/base_scaffold.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:path/path.dart' as p;

import '../main.dart';

const String imageKey = 'imageKey';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  XFile? image;

  @override
  void initState() {
    final path = prefs.getString(imageKey);
    if (path != null) image = XFile(path);

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    ImageProvider? provider;

    if (image != null) {
      final file = File(image!.path);

      if (file.existsSync()) {
        provider = FileImage(file);
      } else {}
    }

    return BaseScaffold(
      appBar: AppBar(title: Text('프로필')),
      child: ValueListenableBuilder(
        valueListenable: appCtrl.token,
        builder: (context, value, child) {
          if (value.isEmpty) {
            return Column(
              children: [
                ElevatedButton(
                  onPressed: () {
                    _Bottom().show(context);
                  },
                  child: Text('로그인'),
                ),
              ],
            );
          }

          return SingleChildScrollView(
            child: Column(
              spacing: 24,
              children: [
                PopupMenuButton(
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      onTap: () async {
                        image = await ImagePicker().pickImage(source: .camera);

                        if (image != null) {
                          final name = p.basename(image!.path);
                          final save = p.join(dir.path, name);
                          await File(image!.path).copy(save);
                          await prefs.setString(imageKey, save);
                        }

                        setState(() {});
                      },
                      child: Text('카메라로 촬영'),
                    ),
                    PopupMenuItem(
                      onTap: () async {
                        image = await ImagePicker().pickImage(source: .gallery);

                        final name = p.basename(image!.path);
                        final save = p.join(dir.path, name);
                        await File(image!.path).copy(save);
                        await prefs.setString(imageKey, save);
                        setState(() {});
                      },
                      child: Text('갤러리에서 선택'),
                    ),
                    if (image != null)
                      PopupMenuItem(onTap: () {}, child: Text('프로필 사진 삭제')),

                    /* "카메라로 촬영" 옵션
                  – "갤러리에서 선택" 옵션
                  – "프로필 사진 삭제" 옵션*/
                  ],
                  child: CircleAvatar(backgroundImage: provider, radius: 32),
                ),
                Row(
                  spacing: 12,
                  children: [
                    Text(appCtrl.user?['name']),
                    Text(appCtrl.user?['grade']),
                  ],
                ),

                Text(appCtrl.user?['email']),

                FutureBuilder<Map?>(
                  future:
                      get(
                        Uri.parse('$baseUrl/profile/stats'),
                        headers: authHeader,
                      ).then((value) {
                        try {
                          final body = jsonDecode(value.body);
                          if (value.statusCode == 200) {
                            return body['data'];
                          }
                        } catch (e, s) {
                          print(e);
                          print(s);
                        }

                        return null;
                      }),
                  builder: (context, asyncSnapshot) {
                    if (asyncSnapshot.connectionState == .waiting) {
                      return Center(child: CircularProgressIndicator());
                    }

                    final data = asyncSnapshot.data;

                    if (data == null) return Center(child: Text('조회할 수 없습니다.'));

                    return Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              Text(data['orderCount'].toString()),
                              Text('주문'),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(data['favoriteCount'].toString()),
                              Text('찜'),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(data['reviewCount'].toString()),
                              Text('리뷰'),
                            ],
                          ),
                        ),

                        /*
                    주문, 찜, 리뷰 개수 통계가 표시되어야 한다*/
                      ],
                    );
                  },
                ),

                Column(
                  spacing: 12,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        context.go(AddressScreen());
                      },
                      child: Text('배송지 관리'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        appCtrl.page.value = 2;
                      },
                      child: Text('주문 내역'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        launch('http://support.deliveryup.com');
                      },
                      child: Text('고객센터'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        '준비중 입니다.'.snack();
                      },
                      child: Text('앱 정보'),
                    ),

                    /*
          "배송지 관리" 클릭 시 배송지 관리 화면으로 이동한다.
          "주문 내역" 클릭 시 주문 내역 화면으로 이동한다.
          "고객센터" 클릭 시 "http://support.deliveryup.com" 페이지를 연다.
          "앱 정보" 클릭 시 준비 중임을 알리는 토스트 메시지를 표시한다.
          "로그아웃" 클릭 시 확인 다이얼로그가 표시되어야 한다.
*/
                  ],
                ),

                ElevatedButton(
                  onPressed: () {
                    showCupertinoDialog(
                      context: context,
                      builder: (context) => CupertinoAlertDialog(
                        title: Text('로그아웃'),

                        actions: [
                          CupertinoButton(
                            child: Text('확인'),
                            onPressed: () {
                              appCtrl.token.value = '';
                              '로그아웃 되었습니다'.snack();
                              context.back();
                            },
                          ),
                        ],
                      ),
                    );
                  },
                  child: Text('로그아웃'),
                ),
              ],
            ),
          );
        },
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
  final email = TextEditingController();
  final pw = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: email,
          decoration: InputDecoration(hintText: '이메일'),
        ),
        TextField(
          controller: pw,
          decoration: InputDecoration(hintText: '비밀번호'),
        ),

        ElevatedButton(
          onPressed: () {
            post(
              Uri.parse('$baseUrl/auth/login'),
              headers: baseHeader,
              body: jsonEncode({"email": email.text, "password": pw.text}),
            ).then((value) {
              try {
                final body = jsonDecode(value.body);
                print(body);
                if (value.statusCode == 200) {
                  appCtrl.user = body['data']['user'];
                  appCtrl.token.value = body['data']['token'];

                  context.back();

                  appCtrl.loadAddress.then((value) {
                    appCtrl.address = value
                        .where((element) => element.isDefault)
                        .firstOrNull
                        ?.id;
                  });
                }
              } catch (e, s) {
                print(e);
                print(s);
              }
            });
          },
          child: Text('로그인'),
        ),
      ],
    );
  }
}
