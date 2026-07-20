import 'package:delivery_up_poc_5/app_ctrl.dart';
import 'package:delivery_up_poc_5/screens/home_screen.dart';
import 'package:delivery_up_poc_5/screens/order_screen.dart';
import 'package:delivery_up_poc_5/screens/profile_screen.dart';
import 'package:delivery_up_poc_5/widgets/base_scaffold.dart';
import 'package:flutter/material.dart';

class BaseScreen extends StatefulWidget {
  const BaseScreen({super.key});

  @override
  State<BaseScreen> createState() => _BaseScreenState();
}

class _BaseScreenState extends State<BaseScreen> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: appCtrl.page,
      builder: (context, value, child) {
        final pages = [
          HomeScreen(),
          SizedBox(),
          OrderScreen(),
          ProfileScreen(),
        ];
        return BaseScaffold(
          bottomNavigationBar: BottomNavigationBar(
            type: .fixed,
            currentIndex: appCtrl.page.value,
            onTap: (value) {
              setState(() {
                appCtrl.page.value = value;
              });
            },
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
                icon: Icon(Icons.person_2_outlined),
                label: '프로필',
              ),
            ],
          ),
          child: pages[value],
        );
      },
    );
  }
}
