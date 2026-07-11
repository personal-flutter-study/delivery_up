import 'package:delivery_up_poc_1/utils.dart';
import 'package:delivery_up_poc_1/widgets/base_scaffold.dart';
import 'package:flutter/material.dart';

class BuketScreen extends StatefulWidget {
  const BuketScreen({super.key});

  @override
  State<BuketScreen> createState() => _BuketScreenState();
}

class _BuketScreenState extends State<BuketScreen> {
  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            context.back();
          },
          icon: Icon(Icons.arrow_back_ios),
        ),
        title: Text('장바구니', style: TextStyle(fontSize: 24, fontWeight: .bold)),
        toolbarHeight: 80,
        backgroundColor: Colors.white,
        bottom: PreferredSize(preferredSize: .fromHeight(1), child: Divider()),
      ),
      child: Column(children: [










      ]),
    );
  }
}
