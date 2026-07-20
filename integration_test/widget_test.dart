import 'package:delivery_up_poc_5/main.dart' as app;
import 'package:delivery_up_poc_5/screens/home_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';

class _MockImage extends ImagePickerPlatform with MockPlatformInterfaceMixin {
  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    return XFile('assets/review_img.png');
  }
}

void main() async {
  int index = 0;

  Future section(m, Future Function() action, WidgetTester tester) async {
    index++;
    print('[STEP No.$index] $m');
    await action();
    await tester.pumpAndSettle();
    await Future.delayed(Duration(seconds: 5));
  }

  testWidgets('app', (tester) async {
    ImagePickerPlatform.instance = _MockImage();

    await section('애플리케이션 실행', () async {
      app.main();
    }, tester);
    await section('하단 네비게이션의 "프로필" 탭 클릭', () async {
      await tester.tap(find.byIcon(Icons.person_2_outlined).first);
    }, tester);
    await section('"로그인" 버튼 클릭', () async {
      await tester.tap(find.text('로그인').first);
    }, tester);
    await section('정상 값으로 로그인 시도', () async {
      await tester.enterText(find.byType(TextField).at(0), 'user104@mad.co.kr');
      await tester.enterText(find.byType(TextField).at(1), 'Mobile104!');
      await tester.tap(find.text('로그인').at(1));
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));
      await tester.pumpAndSettle();
    }, tester);
    await section('하단 네비게이션의 "홈" 탭 클릭 ', () async {
      await tester.tap(find.byIcon(Icons.home_outlined));
    }, tester);
    await section('카테고리 필터 "치킨" 선택 ', () async {
      await tester.tap(find.textContaining('치킨').first);
    }, tester);
    await section('카테고리 필터 "분식" 추가 선택(중복 선택)', () async {
      await tester.tap(find.textContaining('분식').first);
    }, tester);
    await section('정렬에서 "별점 높은순" 선택', () async {
      await tester.tap(find.byType(PopupMenuButton<Sort>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('별점 높은순').first);
    }, tester);
    await section('첫 번째 가게 카드 클릭', () async {
      await tester.tap(find.byType(Card).first);
    }, tester);
    await section('찜(하트) 아이콘 클릭', () async {
      await tester.tap(find.byKey(Key('Wla')));
    }, tester);
    await section('찜(하트) 아이콘 재클릭', () async {
      await tester.tap(find.byKey(Key('Wla')));
    }, tester);
    await section('찜(하트) 아이콘 클릭', () async {
      await tester.tap(find.byKey(Key('Wla')));
    }, tester);
    await section('메뉴 클릭', () async {
      await tester.tap(find.byType(GestureDetector).first);
    }, tester);
    await section('옵션 선택, 수량 2로 변경 후 "담기" 버튼 클릭', () async {
      await tester.tap(find.textContaining('순살').first);
      await tester.tap(find.byIcon(Icons.add).first);
      await tester.tap(find.byIcon(Icons.add).first);
      await tester.tap(find.textContaining('담기'));
    }, tester);
    await section('하단 장바구니 이동 버튼 클릭', () async {
      final button = find.textContaining('장바구니 이동');
      await tester.ensureVisible(button);
      await tester.tap(button);
    }, tester);
    await section('수량 "+" 버튼 클릭', () async {
      await tester.tap(find.byIcon(Icons.add));
    }, tester);
    await section('수량 "−" 버튼 클릭', () async {
      await tester.tap(find.byIcon(Icons.remove));
    }, tester);
    await section('"주문하기" 버튼 클릭', () async {
      await tester.tap(find.textContaining('주문하기'));
    }, tester);
    await section('방금 접수된 주문 카드 확인', () async {}, tester);
    await section('"리뷰 작성" 버튼 클릭', () async {
      await tester.tap(find.textContaining('리뷰 작성').first);
    }, tester);
    await section('"사진 첨부" 영역 클릭 후 이미지 선택', () async {
      await tester.tap(find.byType(Container).first);
    }, tester);
    await section('별점 선택, 리뷰 내용 입력 후 "등록" 버튼 클릭', () async {
      await tester.tap(find.byIcon(Icons.star).last);
      await tester.enterText(find.byType(TextField), '맛있게 잘 먹었습니다');
      await tester.tap(find.textContaining('등록'));
      await Future.delayed(Duration(seconds: 2));
    }, tester);
    await section('하단 네비게이션의 "프로필" 탭 클릭', () async {
      await tester.tap(find.byIcon(Icons.person_2_outlined));
    }, tester);
    await section('"배송지 관리" 클릭', () async {
      final button = find.textContaining('배송지 관리');
      await tester.ensureVisible(button);
      await tester.tap(button);
    }, tester);
    await section('"배송지 추가" 버튼 클릭', () async {
      final button = find.textContaining('배송지 추가');
      await tester.ensureVisible(button);
      await tester.tap(button);
    }, tester);
    await section('주소 입력, 라벨 선택 후 "저장" 버튼 클릭', () async {
      await tester.enterText(find.byType(TextField).first, '서울시 강남구 테헤란로 123');
      await tester.tap(find.textContaining('집').last);
      await tester.tap(find.textContaining('저장'));
    }, tester);
    await section('"로그아웃" 텍스트 버튼 클릭', () async {
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      final button = find.textContaining('로그아웃');
      await tester.ensureVisible(button);
      await tester.tap(button);
    }, tester);
    await section('로그아웃 확인 다이얼로그의 "확인" 버튼 클릭', () async {
      await tester.tap(find.text('확인'));
    }, tester);
  });
}
