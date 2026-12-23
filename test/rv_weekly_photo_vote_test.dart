import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/src/rv_weekly_photo_vote.dart';

class FakeWeeklyApi extends RvWeeklyPhotoApi {
  String? selected;
  int submissions = 0;
  bool empty = false;
  bool eligible = true;
  @override
  Future<Map<String,dynamic>> status() async => {
    'photos': empty ? [] : [{'id':'one', 'label':'Photo One', 'path':'rv-weekly/one.jpg', 'votes':selected == null ? 0 : 1}],
    'my_vote':selected, 'eligible':eligible,
    'wallet_tickets':5000, 'my_awards':5000,
    'ends_at': '2099-12-25T20:30:00Z',
  };
  @override
  Future<Map<String,dynamic>> vote(String id) async {
    submissions++;
    selected = id;
    return status();
  }
  @override
  String imageUrl(String path) => 'https://example.invalid/photo.jpg';
}
Widget page(FakeWeeklyApi api) => MaterialApp(home:Scaffold(
  body: ListView(children:[RvWeeklyPhotoVote(api:api)]),
));
void main() {
  testWidgets('empty weekly vote has reward and no fabricated candidates',(tester) async {
    final api=FakeWeeklyApi()..empty=true;
    await tester.pumpWidget(page(api));
    await tester.pumpAndSettle();
    expect(find.text('۵٬۰۰۰'),findsOneWidget);
    expect(find.byKey(const Key('rv:weekly-empty')),findsOneWidget);
    expect(find.byKey(const ValueKey('rv:vote:one')),findsNothing);
  });
  testWidgets('confirmed vote locks the selection and sends once',(tester) async {
    final api=FakeWeeklyApi();
    await tester.pumpWidget(page(api));
    await tester.pumpAndSettle();
    final vote=find.byKey(const ValueKey('rv:vote:one'));
    await tester.ensureVisible(vote);
    await tester.pumpAndSettle();
    await tester.tap(vote);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ثبت رأی'));
    await tester.pumpAndSettle();
    expect(api.submissions,1);
    expect(tester.widget<OutlinedButton>(vote).onPressed,isNull);
    expect(find.text('رأی شما'),findsOneWidget);
  });
  testWidgets('unverified members cannot vote',(tester) async {
    final api=FakeWeeklyApi()..eligible=false;
    await tester.pumpWidget(page(api));
    await tester.pumpAndSettle();
    final vote=find.byKey(const ValueKey('rv:vote:one'));
    await tester.ensureVisible(vote);
    expect(tester.widget<OutlinedButton>(vote).onPressed,isNull);
    expect(api.submissions,0);
  });
}
