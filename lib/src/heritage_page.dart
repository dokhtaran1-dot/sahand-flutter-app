import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

const _gold = Color(0xFFE7C77D);
const _links = [
  (Icons.language, 'وب‌سایت کنسرسیوم سهند', 'sahand-consortium.com', 'https://sahand-consortium.com/'),
  (Icons.camera_alt_outlined, 'اینستاگرام رویال مال', '@the_royalmall', 'https://www.instagram.com/the_royalmall/'),
  (Icons.camera_alt_outlined, 'اینستاگرام رویال ویلاژ', '@royallvillage_official', 'https://www.instagram.com/royallvillage_official/'),
  (Icons.mail_outline, 'ایمیل', 'info@sahand-consortium.com', 'mailto:info@sahand-consortium.com'),
];

class HeritagePage extends StatelessWidget {
  const HeritagePage({super.key});

  Future<void> _open(BuildContext context, String address, String value) async {
    try {
      if (await launchUrl(Uri.parse(address), mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Offer a copy action on devices without a browser or mail client.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Text('آدرس باز نشد'),
      action: SnackBarAction(label: 'کپی', onPressed: () {
        Clipboard.setData(ClipboardData(text: value));
      }),
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF03150F),
    body: SizedBox.expand(
      key: const Key('heritage:full-viewport'),
      child: SafeArea(child: CustomPaint(painter: const _Jade(), child: Stack(children: [
        Positioned.fill(child: LayoutBuilder(builder: (context, box) {
          return SingleChildScrollView(child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Center(child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(padding: const EdgeInsets.fromLTRB(23, 110, 23, 42),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const CustomPaint(painter: _Halo(), child: Image(
                    image: AssetImage('assets/image/R1_sc_owner_logo.webp'),
                    width: 98, height: 98, semanticLabel: 'کنسرسیوم سهند')),
                  const SizedBox(height: 58),
                  const Text('CONTACT US', style: TextStyle(
                    color: Color(0xFFFFE6A6), fontFamily: 'serif', fontSize: 20, letterSpacing: 4.5)),
                  const SizedBox(height: 14),
                  const CustomPaint(size: Size(186,12), painter: _Divider()),
                  const SizedBox(height: 22),
                  Directionality(textDirection: TextDirection.rtl, child: Container(
                    decoration: BoxDecoration(gradient:_metal,borderRadius:BorderRadius.circular(23),
                      boxShadow:const [BoxShadow(color:Color(0x99000605),blurRadius:26,offset:Offset(0,12))]),
                    padding: const EdgeInsets.all(1),
                    child: DecoratedBox(decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),
                      gradient: const LinearGradient(begin: Alignment.topRight,end: Alignment.bottomLeft,
                      colors:[Color(0xFF12483B),Color(0xFF04251F),Color(0xFF021512)])),child: Material(
                    color: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22),
                      side: const BorderSide(color: Color(0x99DAB673), width: 0.8)),
                    clipBehavior: Clip.antiAlias,
                    child: Column(children: [
                      for (final item in _links) ...[
                        if (item != _links.first)
                          const Divider(height: 1, indent: 18, endIndent: 18, color: Color(0x44E7C77D)),
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          horizontalTitleGap: 10, minLeadingWidth: 24,
                          leading: Container(width:38,height:38,decoration:const BoxDecoration(
                            shape:BoxShape.circle,gradient:_metal),padding:const EdgeInsets.all(.8),
                            child:DecoratedBox(decoration:const BoxDecoration(shape:BoxShape.circle,
                              gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF145D49),Color(0xFF00130E)])),
                              child:Icon(item.$1,color:const Color(0xFFFFE4A0),size:21))),
                          title: FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerRight,child:Text(item.$2, style: const TextStyle(color: Color(0xFFFFE1A0), fontSize: 16,fontWeight: FontWeight.w600))),
                          subtitle: Padding(padding: const EdgeInsets.only(top: 5),
                            child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight,
                              child: Text(item.$3, textDirection: TextDirection.ltr,
                                style: const TextStyle(color: Color(0xFFEFEBDB), fontSize: 14)))),
                          trailing: const Icon(Icons.north_west, color: _gold, size: 15),
                          onTap: () => _open(context, item.$4, item.$3),
                        ),
                      ],
                    ]),
                  )))),
                ]),
              ),
            )),
          ));
        })),
        Positioned(top: 34,left:34,child:DecoratedBox(decoration:BoxDecoration(
          color:const Color(0xAA041D16),shape:BoxShape.circle,border:Border.all(color:const Color(0x888E733C))),
          child:const BackButton(color:_gold))),
      ]))),
    ),
  );
}

const _metal=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFBC8131),Color(0xFFFFF1BC),Color(0xFFCF9941),Color(0xFFFFEBAE),Color(0xFFAF7428)]);
class _Halo extends CustomPainter {
  const _Halo();
  @override
  void paint(Canvas canvas, Size size){
    canvas.translate(size.width/2,size.height/2);
    final ring=Rect.fromCircle(center:Offset.zero,radius:79);
    canvas.drawCircle(Offset.zero,126,Paint()..shader=const RadialGradient(colors:[
      Color(0x8855E9AC),Color(0x3800A473),Color(0x00003826)]).createShader(ring.inflate(47)));
    final pen=Paint()..shader=_metal.createShader(ring)..strokeWidth=.8..style=PaintingStyle.stroke;
    for(final radius in [52.0,56.0,72.0,75.0]){canvas.drawCircle(Offset.zero,radius,pen);}
    canvas.save();
    for(int i=0;i<96;i++){
      canvas.drawLine(const Offset(0,59),Offset(0,i%4==0?69:64),pen);
      canvas.rotate(math.pi/48);
    }
    canvas.restore();
    for(int i=0;i<8;i++){
      final d=i.isEven?6.0:3.0;
      canvas.drawPath(Path()..moveTo(0,75-d)..lineTo(d*.64,75)..lineTo(0,75+d)..lineTo(-d*.64,75)..close(),
        Paint()..shader=_metal.createShader(const Rect.fromLTWH(-4,69,8,12)));
      canvas.rotate(math.pi/4);
    }
  }
  @override
  bool shouldRepaint(_Halo old)=>false;
}
class _Divider extends CustomPainter {
  const _Divider();
  @override
  void paint(Canvas c,Size s){
    c.translate(s.width/2,6);
    final pen=Paint()..shader=_metal.createShader(const Rect.fromLTWH(-92,-5,184,10));
    for(int i=0;i<2;i++){
      c.drawPath(Path()..moveTo(12,-.65)..lineTo(92,0)..lineTo(12,.65)..close(),pen);
      c.drawCircle(const Offset(9,0),1,pen);
      c.rotate(math.pi);
    }
    c.drawPath(Path()..moveTo(-5,0)..lineTo(0,-5)..lineTo(5,0)..lineTo(0,5)..close(),pen);
  }
  @override
  bool shouldRepaint(_Divider old)=>false;
}
class _Jade extends CustomPainter {
  const _Jade();
  @override
  void paint(Canvas c,Size s){
    final r=Offset.zero&s;
    c.save();c.clipRect(r);
    c.drawRect(r,Paint()..shader=const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF03150F),Color(0xFF0A382D),Color(0xFF00150F),Color(0xFF05251C),Color(0xFF00100A)]).createShader(r));
    final rand=math.Random(1351);
    for(int i=0;i<34;i++){
      double y=rand.nextDouble()*s.height*1.6;
      final path=Path()..moveTo(0,y);
      for(double x=0;x<s.width;x+=7){
        y+=rand.nextDouble()*12-10;path.lineTo(x,y);
      }
      c.drawPath(path,Paint()..style=PaintingStyle.stroke..color=(i%9==0?const Color(0x429F8547):const Color(0x086DB697))..strokeWidth=(i%9==0 ? 0.7 : 2.2));
    }
    final pen=Paint()..shader=_metal.createShader(r)..style=PaintingStyle.stroke..strokeWidth=.8;
    for(final d in [5.0,8.0]){c.drawRect(r.deflate(d),pen);}
    for(int i=0;i<4;i++){
      c.save();c.translate(i.isOdd?s.width:0,i>1?s.height:0);
      c.scale(i.isOdd?-1.0:1.0,i>1?-1.0:1.0);
      c.translate(9,9);
      for(int j=0;j<=10;j++){
        final a=j*math.pi/20;
        c.drawLine(const Offset(6,6),Offset(6+22*math.cos(a),6+22*math.sin(a)),pen);
      }
      c.drawPath(Path()..moveTo(0,39)..lineTo(17,39)..lineTo(17,30)..lineTo(30,30)..lineTo(30,17)..lineTo(39,17)..lineTo(39,0),pen);
      c.drawCircle(const Offset(6,6),3,Paint()..color=const Color(0xFFFFEDBA));c.restore();
    }
    c.restore();
  }
  @override
  bool shouldRepaint(_Jade old)=>false;
}


