import 'dart:convert';
import 'dart:io';

import 'package:delivery_up_poc_2/app_ctrl.dart';
import 'package:delivery_up_poc_2/models/user_model.dart';
import 'package:delivery_up_poc_2/screens/address_screen.dart';
import 'package:delivery_up_poc_2/utils.dart';
import 'package:delivery_up_poc_2/widgets/base_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

const String keyProfile = 'keyProfile';

late UserModel user;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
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

    return BaseScaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        toolbarHeight: 80,
        title: Text('프로필', style: TextStyle(fontWeight: .bold)),
        bottom: PreferredSize(preferredSize: .fromHeight(1), child: Divider()),
      ),
      child: ValueListenableBuilder(
        valueListenable: appCtrl.token,
        builder: (context, value, child) {
          if (value.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: .center,
                spacing: 12,
                children: [
                  CircleAvatar(
                    radius: 38,
                    backgroundColor: grey,
                    child: Icon(
                      Icons.person_outline,
                      size: 42,
                      color: Colors.black45,
                    ),
                  ),

                  Column(
                    children: [
                      Text(
                        '로그인이 필요합니다.',
                        style: TextStyle(
                          color: Colors.black54,
                          fontWeight: .w900,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        '로그인 후 배달 서비스를 이용할 수 있어요',
                        style: TextStyle(
                          color: Colors.black54,
                          fontWeight: .bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: yellow,
                      padding: .symmetric(vertical: 14, horizontal: 68),
                      shape: RoundedRectangleBorder(
                        borderRadius: .circular(12),
                      ),
                    ),
                    onPressed: () {
                      _Bottom().show(context);
                    },
                    child: Row(
                      mainAxisSize: .min,
                      mainAxisAlignment: .center,
                      children: [
                        Text(
                          '로그인',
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

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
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
                              if (image != null) {
                                setState(() {});
                              }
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
                          if (provider != null)
                            PopupMenuItem(
                              child: Text('프로필 사진 삭제'),
                              onTap: () async {
                                image = null;
                                if (image != null) {
                                  setState(() {});
                                }
                              },
                            ),
                        ],
                        child: CircleAvatar(
                          backgroundColor: Colors.black45,
                          backgroundImage: provider,
                          radius: 38,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: .center,
                        spacing: 12,
                        children: [
                          Text(
                            user.name,
                            style: TextStyle(fontWeight: .bold, fontSize: 24),
                          ),
                          Card(
                            color: Colors.white70,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                user.grade,
                                style: TextStyle(
                                  fontWeight: .bold,
                                  fontSize: 14,
                                  color: Colors.black45,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      Text(
                        user.email,
                        style: TextStyle(
                          color: Colors.black54,
                          fontWeight: .bold,
                        ),
                      ),
                    ],
                  ),

                  Card(
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: FutureBuilder(
                        future: _load(),
                        builder: (context, asyncSnapshot) {
                          if (asyncSnapshot.connectionState == .waiting) {
                            return Center(child: CircularProgressIndicator());
                          }

                          final data = asyncSnapshot.data;

                          if (data == null) {
                            return Center(child: Text('조회할 수 없어요'));
                          }

                          return Row(
                            children: [
                              Expanded(
                                child: Column(
                                  children: [
                                    Text(
                                      data['orderCount'].toString(),
                                      style: TextStyle(
                                        fontWeight: .bold,
                                        fontSize: 22,
                                      ),
                                    ),
                                    Text(
                                      '주문',
                                      style: TextStyle(
                                        fontWeight: .bold,
                                        fontSize: 14,
                                        color: Colors.black45,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              SizedBox(height: 54, child: VerticalDivider()),
                              Expanded(
                                child: Column(
                                  children: [
                                    Text(
                                      data['favoriteCount'].toString(),
                                      style: TextStyle(
                                        fontWeight: .bold,
                                        fontSize: 22,
                                      ),
                                    ),
                                    Text(
                                      '찜',
                                      style: TextStyle(
                                        fontWeight: .bold,
                                        fontSize: 14,
                                        color: Colors.black45,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              SizedBox(height: 54, child: VerticalDivider()),
                              Expanded(
                                child: Column(
                                  children: [
                                    Text(
                                      data['reviewCount'].toString(),
                                      style: TextStyle(
                                        fontWeight: .bold,
                                        fontSize: 22,
                                      ),
                                    ),
                                    Text(
                                      '리뷰',
                                      style: TextStyle(
                                        fontWeight: .bold,
                                        fontSize: 14,
                                        color: Colors.black45,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),

                  Column(
                    spacing: 12,
                    children: [
                      GestureDetector(
                        behavior: .opaque,
                        onTap: () {
                          context.go(AddressScreen());
                        },
                        child: Row(
                          spacing: 12,
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              color: Colors.black54,
                              size: 32,
                            ),
                            Expanded(
                              child: Text(
                                '배송지 관리',
                                style: TextStyle(
                                  fontWeight: .bold,
                                  fontSize: 18,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.black54,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(child: Divider()),

                      GestureDetector(
                        behavior: .opaque,
                        onTap: () {
                          appCtrl.page.value = 2;
                        },
                        child: Row(
                          spacing: 12,
                          children: [
                            Icon(
                              Icons.description_outlined,
                              color: Colors.black54,
                              size: 32,
                            ),
                            Expanded(
                              child: Text(
                                '주문 내역',
                                style: TextStyle(
                                  fontWeight: .bold,
                                  fontSize: 18,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.black54,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(child: Divider()),
                      GestureDetector(
                        behavior: .opaque,
                        onTap: () {
                          launch('http://support.deliveryup.com');
                        },
                        child: Row(
                          spacing: 12,
                          children: [
                            Icon(
                              Icons.headphones,
                              color: Colors.black54,
                              size: 32,
                            ),
                            Expanded(
                              child: Text(
                                '고객센터',
                                style: TextStyle(
                                  fontWeight: .bold,
                                  fontSize: 18,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.black54,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(child: Divider()),
                      GestureDetector(
                        behavior: .opaque,
                        onTap: () {
                          '준비중 입니다.'.toast();
                        },
                        child: Row(
                          spacing: 12,
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Colors.black54,
                              size: 32,
                            ),
                            Expanded(
                              child: Text(
                                '앱 정보',
                                style: TextStyle(
                                  fontWeight: .bold,
                                  fontSize: 18,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.black54,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(child: Divider()),
                    ],
                  ),

                  TextButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => Dialog(
                          backgroundColor: Colors.white,
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              spacing: 12,
                              mainAxisSize: .min,
                              children: [
                                Text(
                                  '로그아웃',
                                  style: TextStyle(
                                    fontWeight: .bold,
                                    fontSize: 24,
                                  ),
                                ),
                                Text('정말 로그아웃 하시겠어요?'),

                                Row(
                                  spacing: 12,
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          padding: .symmetric(vertical: 14),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: .circular(12),
                                          ),
                                        ),
                                        onPressed: () {
                                          context.back();
                                        },
                                        child: Row(
                                          mainAxisAlignment: .center,
                                          children: [
                                            Text(
                                              '취소',
                                              style: TextStyle(
                                                color: Colors.black87,
                                                fontWeight: .bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: yellow,
                                          padding: .symmetric(vertical: 14),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: .circular(12),
                                          ),
                                        ),
                                        onPressed: () {
                                          appCtrl.token.value = '';
                                          '로그아웃 되었습니다.'.toast();
                                          context.back();
                                        },
                                        child: Row(
                                          mainAxisAlignment: .center,
                                          children: [
                                            Text(
                                              '확인',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: .bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                    child: Text(
                      '로그아웃',
                      style: TextStyle(
                        color: Colors.black54,
                        fontWeight: .bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Bottom extends StatefulWidget {
  const _Bottom({super.key});

  show(context) => showModalBottomSheet(
    backgroundColor: Colors.white,
    isScrollControlled: true,
    enableDrag: true,
    showDragHandle: true,
    context: context,
    builder: (context) => this,
  );

  @override
  State<_Bottom> createState() => _BottomState();
}

class _BottomState extends State<_Bottom> {
  final email = TextEditingController();
  final password = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        spacing: 24,
        children: [
          Text('로그인', style: TextStyle(fontWeight: .bold, fontSize: 24)),

          Column(
            crossAxisAlignment: .start,
            spacing: 4,
            children: [
              Text('이메일', style: TextStyle(fontWeight: .bold, fontSize: 14)),
              TextField(
                controller: email,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  fillColor: Colors.white,
                  filled: true,
                  hintText: 'user@mad.co.kr',
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: .start,
            spacing: 4,
            children: [
              Text('비밀번호', style: TextStyle(fontWeight: .bold, fontSize: 14)),
              TextField(
                controller: password,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  fillColor: Colors.white,
                  filled: true,
                ),
              ),
            ],
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: yellow,
              padding: .symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: .circular(12)),
            ),
            onPressed: () async {
              await _login(context, email: email.text, password: password.text);
            },
            child: Row(
              mainAxisAlignment: .center,
              children: [
                Text(
                  '로그인',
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

Future _login(BuildContext context, {email, password}) async {
  try {
    final res = await post(
      Uri.parse('$baseUrl/auth/login'),
      headers: baseHeader,
      body: jsonEncode({"email": email, "password": password}),
    );

    final body = jsonDecode(res.body);

    if (res.statusCode == 200) {
      appCtrl.token.value = body['data']['token'];
      user = UserModel.fromJson(body['data']['user']);

      context.back();
      final list = await loadAddress();
      appCtrl.address = list.where((element) => element.isDefault).first;
    }
  } catch (e, s) {
    print(e);
    print(s);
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
}
