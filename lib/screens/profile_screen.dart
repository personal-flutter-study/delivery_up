import 'dart:convert';
import 'dart:io';

import 'package:delivery_up_poc_1/app_ctrl.dart';
import 'package:delivery_up_poc_1/screens/destination_screen.dart';
import 'package:delivery_up_poc_1/utils.dart';
import 'package:delivery_up_poc_1/widgets/base_scaffold.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  XFile? image;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: appCtrl.token,
      builder: (context, value, child) {
        print(value);
        if (value.isEmpty) {
          return LoginPage();
        }

        ImageProvider? profile;

        if (image != null) {
          profile = FileImage(File(image!.path));
        }

        return BaseScaffold(
          appBar: AppBar(
            title: Text(
              '프로필',
              style: TextStyle(fontSize: 24, fontWeight: .bold),
            ),
            toolbarHeight: 80,
            backgroundColor: Colors.white,
            bottom: PreferredSize(
              preferredSize: .fromHeight(1),
              child: Divider(),
            ),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                spacing: 38,
                children: [
                  Column(
                    spacing: 12,
                    children: [
                      PopupMenuButton(
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            child: Text('카메라로 촬영'),
                            onTap: () async {
                              image = await ImagePicker().pickImage(
                                source: .camera,
                              );
                              setState(() {});
                            },
                          ),
                          PopupMenuItem(
                            child: Text('갤러리에서 선택'),
                            onTap: () async {
                              image = await ImagePicker().pickImage(
                                source: .gallery,
                              );
                              setState(() {});
                            },
                          ),

                          //PopupMenuItem(child: Text('프로필 사진 삭제'), onTap: () {}),
                          /*
                          – "카메라로 촬영" 옵션
                          – "갤러리에서 선택" 옵션
                          – "프로필 사진 삭제" 옵션 (등록된 사진이 있는 경우)*/
                        ],
                        child: CircleAvatar(
                          radius: 48,
                          backgroundImage: profile,
                          backgroundColor: Colors.grey,
                        ),
                      ),

                      Row(
                        mainAxisAlignment: .center,
                        children: [
                          Text(
                            '${appCtrl.user?.name}',
                            style: TextStyle(fontWeight: .bold, fontSize: 20),
                          ),
                          Card(
                            surfaceTintColor: Colors.grey,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                '${appCtrl.user?.grade}',
                                style: TextStyle(
                                  fontWeight: .bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${appCtrl.user?.email}',
                        style: TextStyle(fontWeight: .bold, fontSize: 14),
                      ),
                    ],
                  ),

                  Card(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: .circular(12),
                      side: BorderSide(color: Colors.grey),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18.0),
                      child: FutureBuilder(
                        future: _load(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == .waiting) {
                            return Center(child: CircularProgressIndicator());
                          }

                          final data = snapshot.data;
                          if (data == null) {
                            return Center(child: Text('조회할 수 없습니다.'));
                          }

                          return Row(
                            children: [
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: .center,
                                  spacing: 12,
                                  children: [
                                    Text(
                                      '${data['orderCount']}',
                                      style: TextStyle(
                                        fontWeight: .bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                    Text(
                                      '주문',
                                      style: TextStyle(
                                        fontWeight: .bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              SizedBox(height: 88, child: VerticalDivider()),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: .center,
                                  spacing: 12,
                                  children: [
                                    Text(
                                      '${data['favoriteCount']}',
                                      style: TextStyle(
                                        fontWeight: .bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                    Text(
                                      '찜',
                                      style: TextStyle(
                                        fontWeight: .bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              SizedBox(height: 88, child: VerticalDivider()),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: .center,
                                  spacing: 12,
                                  children: [
                                    Text(
                                      '${data['reviewCount']}',
                                      style: TextStyle(
                                        fontWeight: .bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                    Text(
                                      '리뷰',
                                      style: TextStyle(
                                        fontWeight: .bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            /*
                                  "orderCount": 12,
                                  "favoriteCount": 5,
                                  "reviewCount": 8*/
                          );
                        },
                      ),
                    ),
                  ),

                  Column(
                    spacing: 12,
                    children: [
                      GestureDetector(
                        onTap: () {
                          context.go(DestinationScreen());
                        },
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              color: Colors.grey,
                            ),

                            Text(
                              '배송지 관리',
                              style: TextStyle(fontWeight: .bold, fontSize: 20),
                            ),

                            Spacer(),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.grey,
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: .infinity, child: Divider()),
                      GestureDetector(
                        onTap: () {
                          appCtrl.page.value = 2;
                        },
                        child: Row(
                          children: [
                            Icon(
                              Icons.description_outlined,
                              color: Colors.grey,
                            ),

                            Text(
                              '주문 내역',
                              style: TextStyle(fontWeight: .bold, fontSize: 20),
                            ),

                            Spacer(),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.grey,
                              size: 24,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(width: .infinity, child: Divider()),
                      GestureDetector(
                        onTap: () {
                          launchUrl(Uri.parse('http://support.deliveryup.com'));
                        },
                        child: Row(
                          children: [
                            Icon(Icons.headphones, color: Colors.grey),

                            Text(
                              '고객센터',
                              style: TextStyle(fontWeight: .bold, fontSize: 20),
                            ),

                            Spacer(),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.grey,
                              size: 24,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(width: .infinity, child: Divider()),
                      GestureDetector(
                        onTap: () {
                          '준비중 입니다.'.toast();
                        },
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: Colors.grey),

                            Text(
                              '앱 정보',
                              style: TextStyle(fontWeight: .bold, fontSize: 20),
                            ),

                            Spacer(),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.grey,
                              size: 24,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(width: .infinity, child: Divider()),

                      /*"배송지 관리" 클릭 시 배송지 관리 화면으로 이동한다.
                      "주문 내역" 클릭 시 주문 내역 화면으로 이동한다.
                      "고객센터" 클릭 시 "http://support.deliveryup.com" 페이지를 연다.
                      "앱 정보" 클릭 시 준비 중임을 알리는 토스트 메시지를 표시한다.*/
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final em = TextEditingController();
  final pw = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      appBar: AppBar(
        title: Text('로그인', style: TextStyle(fontSize: 24, fontWeight: .bold)),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                mainAxisSize: .min,
                mainAxisAlignment: .center,
                crossAxisAlignment: .start,
                spacing: 24,
                children: [
                  TextField(
                    controller: em,
                    decoration: InputDecoration(
                      border: .none,
                      fillColor: Colors.white,
                      filled: true,
                      hintText: '이메일',
                    ),
                  ),
                  TextField(
                    controller: pw,
                    decoration: InputDecoration(
                      border: .none,
                      fillColor: Colors.white,
                      filled: true,
                      hintText: '비밀번호',
                    ),
                  ),

                  ElevatedButton(
                    onPressed: () async {
                      await appCtrl.login(
                        context,
                        email: em.text,
                        password: pw.text,
                      );
                    },
                    child: Text('로그인'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<Map?> _load() async {
  try {
    final res = await get(
      Uri.parse('$baseUrl/profile/stats'),
      headers: authHeader,
    );

    final body = jsonDecode(res.body);

    if (res.statusCode == 200) {
      return body['data'];
    }
  } catch (e, s) {
    print(e);
    print(s);
  }

  return null;
}
