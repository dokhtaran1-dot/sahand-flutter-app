import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'dart:ui' as ui;
import 'package:sahand_consortium/src/heritage_page.dart';

void main(){
 testWidgets('SC portraits fit compact and open Fold screens',(tester)async{
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  tester.view.devicePixelRatio=2;
  await tester.runAsync(()async{
    for(final item in {'Review':'/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf','serif':'/usr/share/fonts/truetype/dejavu/DejaVuSerif.ttf','MaterialIcons':'build/unit_test_assets/fonts/MaterialIcons-Regular.otf'}.entries){
      final file=File(item.value);
      if(file.existsSync())await (FontLoader(item.key)..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())))).load();
    }
  });
  const key=Key('review');
  for(final size in [const Size(486,710), const Size(360,780),const Size(760,850)]){
    tester.view.physicalSize=size*2;
    await tester.pumpWidget(RepaintBoundary(key:key,child:MaterialApp(debugShowCheckedModeBanner:false,theme:ThemeData(fontFamily:'Review'),home:const HeritagePage())));
    await tester.runAsync(()async{
      final context=tester.element(find.byType(HeritagePage));
      for(final path in ['R1_sc_owner_logo.webp','heritage_president_original.webp','heritage_founder_original.webp']){
        await precacheImage(AssetImage('assets/image/$path'),context);
      }
    });
    await tester.pumpAndSettle();
    final rect=tester.getRect(find.byKey(const Key('sc:president-photo')));
    expect(rect.width/rect.height,lessThanOrEqualTo(1.221));
    await tester.runAsync(()async{
      final boundary=tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
      final image=await boundary.toImage(pixelRatio:2);
      final bytes=await image.toByteData(format:ui.ImageByteFormat.png);
      Directory('build/royal_visual_review').createSync(recursive:true);
      File('build/royal_visual_review/portrait_${size.width.toInt()}.png').writeAsBytesSync(bytes!.buffer.asUint8List());
      image.dispose();
    });
    if(size.width==486){
     for(final page in ['profile','book']){
      await tester.tap(page=='book'?find.byKey(const Key('sc:book')):find.text('تحصیلات و سوابق'));
      await tester.pumpAndSettle();
    await tester.runAsync(()async{
      final boundary=tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
      final image=await boundary.toImage(pixelRatio:2);
      final bytes=await image.toByteData(format:ui.ImageByteFormat.png);
      Directory('build/royal_visual_review').createSync(recursive:true);
      File('build/royal_visual_review/$page.png').writeAsBytesSync(bytes!.buffer.asUint8List());
      image.dispose();
    });
      await tester.pageBack();
      await tester.pumpAndSettle();
     }
    }
    expect(tester.takeException(),isNull);
  }
 });
}
