import 'package:delivery_up_poc_1/app_ctrl.dart';
import 'package:delivery_up_poc_1/screens/home_screen.dart';
import 'package:delivery_up_poc_1/screens/order_screen.dart';
import 'package:delivery_up_poc_1/screens/profile_screen.dart';
import 'package:delivery_up_poc_1/screens/search_screen.dart';
import 'package:delivery_up_poc_1/utils.dart';
import 'package:delivery_up_poc_1/widgets/base_scaffold.dart';
import 'package:flutter/material.dart';

class BaseScreen extends StatefulWidget {
  const BaseScreen({super.key});

  @override
  State<BaseScreen> createState() => _BaseScreenState();
}

class _BaseScreenState extends State<BaseScreen> {
  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(),
      SearchScreen(),
      OrderScreen(),
      ProfileScreen(),
    ];
    return ValueListenableBuilder(
      valueListenable: appCtrl.page,
      builder: (context, page, child) {
        return BaseScaffold(
          bottomNavigationBar: BottomNavigationBar(
            type: .fixed,
            onTap: (value) {
              setState(() {
                appCtrl.page.value = value;
              });
            },
            currentIndex: page,
            iconSize: 38,
            selectedItemColor: yellow,
            unselectedItemColor: Colors.grey,
            items: [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                label: '홈',
              ),
              BottomNavigationBarItem(icon: Icon(Icons.search), label: '검색'),
              BottomNavigationBarItem(
                icon: Icon(Icons.description_outlined),
                label: '주문내역',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                label: '프로필',
              ),
            ],
          ),
          child: pages[page],
        );
      },
    );
  }
}
