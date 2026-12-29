import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

const _gold = Color(0xFFE7C77D);
const _links = [
  (Icons.language, 'وب‌سایت کنسرسیوم سهند', 'sahand-consortium.com', 'https://sahand-consortium.com/'),
  (Icons.camera_alt_outlined, 'اینستاگرام رویال مال', '@the_royalmall', 'https://www.instagram.com/the_royalmall/'),
  (Icons.camera_alt_outlined, 'اینستاگرام رویال ویلاژ', '@royallvillage_official', 'https://www.instagram.com/royallvillage_official/'),
  (Icons.mail_outline, 'ایمیل', 'hamed@sahand-consortium.com', 'mailto:hamed@sahand-consortium.com'),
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
              child: Padding(padding: const EdgeInsets.fromLTRB(26, 68, 26, 44),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const CustomPaint(painter: _Halo(), child: Image(
                    image: AssetImage('assets/image/R1_sc_owner_logo.webp'),
                    width: 86, height: 86, semanticLabel: 'کنسرسیوم سهند')),
                  const SizedBox(height: 46),
                  const Text('CONTACT US', style: TextStyle(
                    color: _gold, fontFamily: 'serif', fontSize: 19, letterSpacing: 4)),
                  const SizedBox(height: 22),
                  Directionality(textDirection: TextDirection.rtl, child: Material(
                    color: const Color(0xA804201A),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22),
                      side: const BorderSide(color: Color(0x99DAB673), width: 0.8)),
                    clipBehavior: Clip.antiAlias,
                    child: Column(children: [
                      for (final item in _links) ...[
                        if (item != _links.first)
                          const Divider(height: 1, indent: 18, endIndent: 18, color: Color(0x44E7C77D)),
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          horizontalTitleGap: 10, minLeadingWidth: 24,
                          leading: Icon(item.$1, color: _gold, size: 23),
                          title: Text(item.$2, style: const TextStyle(color: _gold, fontSize: 16)),
                          subtitle: Padding(padding: const EdgeInsets.only(top: 5),
                            child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight,
                              child: Text(item.$3, textDirection: TextDirection.ltr,
                                style: const TextStyle(color: Color(0xFFF7F4E9), fontSize: 14)))),
                          trailing: const Icon(Icons.north_west, color: _gold, size: 15),
                          onTap: () => _open(context, item.$4, item.$3),
                        ),
                      ],
                    ]),
                  )),
                ]),
              ),
            )),
          ));
        })),
        const Positioned(top: 26, left: 26, child: BackButton(color: _gold)),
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
    final pen=Paint()..color=const Color(0x88DAAA51)..strokeWidth=.5..style=PaintingStyle.stroke;
    for(int i=0;i<80;i++){
      canvas.drawOval(Rect.fromCenter(center:const Offset(20,0),width:88,height:52),pen);
      canvas.rotate(math.pi/40);
    }
  }
  @override
  bool shouldRepaint(_Halo old)=>false;
}
class _Jade extends CustomPainter {
  const _Jade();
  @override
  void paint(Canvas c,Size s){
    final r=Offset.zero&s;
    c.save();c.clipRect(r);
    c.drawRect(r,Paint()..shader=const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF03150F),Color(0xFF0A382D),Color(0xFF00150F),Color(0xFF05251C),Color(0xFF00100A)]).createShader(r));
    final rand=math.Random(1351);
    for(int i=0;i<50;i++){
      double y=rand.nextDouble()*s.height*1.6;
      final path=Path()..moveTo(0,y);
      for(double x=0;x<s.width;x+=7){
        y+=rand.nextDouble()*12-10;path.lineTo(x,y);
      }
      c.drawPath(path,Paint()..style=PaintingStyle.stroke..color=(i%9==0?const Color(0x429F8547):const Color(0x0C6DB697))..strokeWidth=(i%9==0 ? 0.7 : 2.2));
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

