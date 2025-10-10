import 'package:flutter_test/flutter_test.dart';
import 'package:potion_master_game/app.dart';

void main() {
  testWidgets('主界面渲染资源栏和经营按钮', (tester) async {
    await tester.pumpWidget(const PotionMasterApp());
    await tester.pumpAndSettle();

    expect(find.text('Lv. 12 奥术商人'), findsOneWidget);
    expect(find.text('经营数据'), findsOneWidget);
  });
}
