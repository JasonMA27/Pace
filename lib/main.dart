import 'package:flutter/material.dart';
// Flutter의 화면 부품 상자를 가져와요. 이게 없으면 Text, Scaffold 같은 부품을 못 써요.

import 'screens/focus_screen.dart';
// 내가 만든 FocusScreen 화면 파일을 가져와요. 아래에서 FocusScreen이라는 이름을 쓰려고요.

import 'Pages/widgets/nav_bar.dart';

void main() {
// 모든 Dart 앱은 main 함수부터 시작해요. void는 "결과를 돌려주지 않아요"예요.
  runApp(const PaceApp());
// runApp: 앱을 실제로 켜요. 괄호 안의 PaceApp이 앱의 맨 위 부품이에요.
}
// main 끝이에요.

class PaceApp extends StatelessWidget {
// PaceApp이라는 부품을 만들어요. StatelessWidget은 "중간에 안 변하는 부품"이라는 뜻이에요.

  const PaceApp({super.key});
// 부품을 만드는 방법이에요. key는 Flutter가 부품을 구별하려고 붙이는 이름표인데, 부모(super)에게 그냥 넘겨요.
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const GoogleBottomBar(),
    );
  }
}

  @override
// "부모가 정해 둔 build 함수를 내 방식으로 다시 쓸게요"라는 표시예요.

  Widget build(BuildContext context) {
// build는 "이 부품이 화면에 어떻게 보일지"를 돌려주는 함수예요. context는 "지금 내가 화면 트리의 어디 있는지" 알려 주는 정보예요.

    return MaterialApp(
// MaterialApp: 앱 전체 틀이에요. 화면 이동, 테마(색 설정) 같은 걸 관리해요.

      title: 'Pace',
// 앱 이름이에요. (브라우저 탭 제목 등에 쓰여요)

      debugShowCheckedModeBanner: false,
// 오른쪽 위에 뜨는 빨간 "DEBUG" 띠를 숨겨요.

      theme: ThemeData(
// 앱 전체 기본 디자인 설정이에요.

        useMaterial3: true,
// 최신 Material 3 디자인을 써요.

        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8A9A86)),
// sage green(0xFF8A9A86) 한 색을 씨앗으로 삼아서 어울리는 색들을 자동으로 만들어요.
// 0xFF = 완전 불투명, 8A=빨강, 9A=초록, 86=파랑 (16진수).
      ),
// ThemeData 끝.

      home: const FocusScreen(),
// 앱을 켰을 때 처음 보여줄 화면이 FocusScreen이에요.
    );
// MaterialApp 끝.
  }
// build 끝.
}
// PaceApp 끝.
