import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const TafiyarHarafiApp());

class TafiyarHarafiApp extends StatelessWidget {
  const TafiyarHarafiApp({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner:false, title:'TAFIYAR HARAFI',
    theme:ThemeData(colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xFF176B52)),useMaterial3:true),
    home:const HomePage());
}

class SkyData {
  final DateTime now; final String ruler, mansion, ascMansion, sign; final String hourRange;
  final int ascMansionNumber; final double moonLon, ascLon; final bool dayHour;
  const SkyData(this.now,this.ruler,this.mansion,this.ascMansion,this.ascMansionNumber,this.sign,this.hourRange,this.moonLon,this.ascLon,this.dayHour);
}

class AstroCalc {
  static const names=['Zuhal','Mushtari','Marikh','Rana','Zahra','Uɗarid','Wata'];
  static const weekdayRuler=[ 'Wata','Marikh','Uɗarid','Mushtari','Zahra','Zuhal','Rana'];
  static const chaldean=['Zuhal','Mushtari','Marikh','Rana','Zahra','Uɗarid','Wata'];
  static const mansionLetters=['ا','ب','ج','د','ه','و','ز','ح','ط','ي','ك','ل','م','ن','س','ع','ف','ص','ق','ر','ش','ت','ث','خ','ذ','ض','ظ','غ'];
  static const mansions=['الشرطان','البطين','الثريا','الدبران','الهقعة','الهنعة','الذراع','النثرة','الطرف','الجبهة','الزبرة','الصرفة','العواء','السماك','الغفر','الزبانا','الإكليل','القلب','الشولة','النعائم','البلدة','سعد الذابح','سعد بلع','سعد السعود','سعد الأخبية','فرغ الدلو','فرغ المؤخر','الرشاء'];
  static double rad(double x)=>x*math.pi/180; static double deg(double x)=>x*180/math.pi;
  static double norm(double x)=>(x%360+360)%360;
  static double jd(DateTime utc)=>utc.toUtc().millisecondsSinceEpoch/86400000+2440587.5;
  static double sunLon(DateTime utc){final d=jd(utc)-2451545.0; final g=rad(norm(357.529+0.98560028*d)); final q=norm(280.459+0.98564736*d); return norm(q+1.915*math.sin(g)+0.020*math.sin(2*g));}
  static double moonLon(DateTime utc){final d=jd(utc)-2451545.0; final L=norm(218.316+13.176396*d); final Mm=rad(norm(134.963+13.064993*d)); final D=rad(norm(297.850+12.190749*d)); final F=rad(norm(93.272+13.229350*d)); final Ms=rad(norm(357.529+0.98560028*d)); return norm(L+6.289*math.sin(Mm)+1.274*math.sin(2*D-Mm)+0.658*math.sin(2*D)+0.214*math.sin(2*Mm)-0.186*math.sin(Ms)-0.059*math.sin(2*D-2*Mm)-0.057*math.sin(2*D-Ms-Mm)+0.053*math.sin(2*D+Mm)+0.046*math.sin(2*D-Ms));}
  static double solarDecl(DateTime utc){final l=rad(sunLon(utc)); final e=rad(23.439-0.00000036*(jd(utc)-2451545)); return math.asin(math.sin(e)*math.sin(l));}
  static double equationMinutes(DateTime utc){final d=jd(utc)-2451545; final e=rad(23.439-0.00000036*d); final y=math.tan(e/2)*math.tan(e/2); final L=rad(norm(280.46646+0.98564736*d)); final M=rad(norm(357.52911+0.98560028*d)); return 4*deg(y*math.sin(2*L)-2*0.0167*math.sin(M)+4*0.0167*y*math.sin(M)*math.cos(2*L)-0.5*y*y*math.sin(4*L)-1.25*0.0167*0.0167*math.sin(2*M));}
  static DateTime solarEvent(DateTime localDate,double lat,double lon,bool rise){final noon=DateTime(localDate.year,localDate.month,localDate.day,12); final utc=noon; final dec=solarDecl(utc); final latR=rad(lat); final h=rad(-0.833); final cosH=(math.sin(h)-math.sin(latR)*math.sin(dec))/(math.cos(latR)*math.cos(dec)); final H=deg(math.acos(cosH.clamp(-1.0,1.0))); final minutes=720-4*lon-equationMinutes(utc)+(rise?-4*H:4*H); return DateTime(localDate.year,localDate.month,localDate.day).add(Duration(minutes:minutes.round()));}
  static String signName(double lon){const s=['Himlu','Sauru','Jauza’a','Sarɗan','Usdu','Sunbula','Mizan','Aƙrabu','Ƙausu','Jadyu','Dalwu','Hutu'];return s[(norm(lon)~/30)%12];}
  static double ascendant(DateTime local,double lat,double lon){final utc=local; final d=jd(utc)-2451545; final T=d/36525; final gmst=norm(280.46061837+360.98564736629*d+0.000387933*T*T-T*T*T/38710000); final lst=rad(norm(gmst+lon)); final eps=rad(23.439291-0.0130042*T); final phi=rad(lat); final y=-math.cos(lst); final x=math.sin(eps)*math.tan(phi)+math.cos(eps)*math.sin(lst); return norm(deg(math.atan2(y,x))+180);}
  static SkyData calculate(DateTime now,{String zodiacMode='Gargajiya'}){const lat=12.0022,lon=8.5919; final today=DateTime(now.year,now.month,now.day); final sunrise=solarEvent(today,lat,lon,true); final sunset=solarEvent(today,lat,lon,false); final tomorrow=solarEvent(today.add(const Duration(days:1)),lat,lon,true); final isDay=!now.isBefore(sunrise)&&now.isBefore(sunset); final start=isDay? sunrise:sunset; final end=isDay? sunset:(now.isBefore(sunrise)?sunrise:tomorrow); final duration=end.difference(start).inSeconds/12; var idx=(now.difference(start).inSeconds/duration).floor().clamp(0,11).toInt(); final weekday=(now.weekday-1)%7; final dayStart=weekdayRuler[weekday]; final startIndex=chaldean.indexOf(dayStart); final hourIndex=(startIndex+(isDay?idx:12+idx))%7; final ruler=chaldean[hourIndex]; final endTime=start.add(Duration(seconds:(duration*(idx+1)).round())); final ml=moonLon(now); final mi=(ml/(360/28)).floor().clamp(0,27).toInt(); final tropicalAsc=ascendant(now,lat,lon); final days=jd(now)-2451545.0; final ayan=22.460+0.013968*(days/365.25); final offset=zodiacMode=='Sidereal Lahiri'?ayan:zodiacMode=='Sidereal Fagan/Bradley'?ayan-0.88:0.0; final asc=norm(tropicalAsc-offset); final ai=(asc/(360/28)).floor().clamp(0,27).toInt(); return SkyData(now,ruler,mansions[mi],mansions[ai],ai+1,signName(asc),'${_time(start.add(Duration(seconds:(duration*idx).round())))} – ${_time(endTime)}',ml,asc,isDay);}

  static String time12(DateTime d){final h=d.hour%12==0?12:d.hour%12; final ap=d.hour<12?'AM':'PM'; return '${h.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}:${d.second.toString().padLeft(2,'0')} $ap';}
  static String time12Range(String r){final parts=r.split(' – '); if(parts.length!=2)return r; String f(String x){final p=x.split(':'); if(p.length<2)return x; final h=int.tryParse(p[0])??0; final m=p[1]; return '${(h%12==0?12:h%12).toString().padLeft(2,'0')}:$m ${h<12?'AM':'PM'}';} return '${f(parts[0])} – ${f(parts[1])}';}
  static List<String> planetaryHours24(DateTime now){
    const weekdayRulers=['Wata','Marikh','Uɗarid','Mushtari','Zahra','Zuhal','Rana'];
    const weekdayNames=['Lahadi','Litinin','Talata','Laraba','Alhamis','Jumma’a','Asabar'];
    const lat=12.0022, lon=8.5919;
    final day=DateTime(now.year,now.month,now.day);
    final sunrise=solarEvent(day,lat,lon,true);
    final sunset=solarEvent(day,lat,lon,false);
    final nextSunrise=solarEvent(day.add(const Duration(days:1)),lat,lon,true);
    final firstPlanet=chaldean.indexOf(weekdayRulers[day.weekday-1]);
    final daySeconds=sunset.difference(sunrise).inSeconds/12.0;
    final nightSeconds=nextSunrise.difference(sunset).inSeconds/12.0;
    return List.generate(24,(i){
      final isDay=i<12;
      final part=isDay?i:i-12;
      final start=isDay?sunrise.add(Duration(seconds:(daySeconds*part).round())):sunset.add(Duration(seconds:(nightSeconds*part).round()));
      final end=isDay?sunrise.add(Duration(seconds:(daySeconds*(part+1)).round())):sunset.add(Duration(seconds:(nightSeconds*(part+1)).round()));
      final planet=chaldean[(firstPlanet+i)%7];
      final period=isDay?'Rana':'Dare';
      return '${i+1}. $period — $planet — Shiga: ${time12(start)} — Fita: ${time12(end)}';
    });
  }
  // Ana fara sabon zagaye daga fitowar rana: Manzila 1 zuwa 28 cikin awa 24.
  // Manziloli 7, 14, 21 da 28 suna samun alamar Nahisanci.
  static List<String> dailyNahisanciRows(DateTime now) {
    const lat=12.0022, lon=8.5919;
    final day=DateTime(now.year,now.month,now.day);
    final sunrise=solarEvent(day,lat,lon,true);
    final nextSunrise=solarEvent(day.add(const Duration(days:1)),lat,lon,true);
    final span=nextSunrise.difference(sunrise).inMilliseconds/28.0;
    return List.generate(28,(i){
      final start=sunrise.add(Duration(milliseconds:(span*i).round()));
      final end=sunrise.add(Duration(milliseconds:(span*(i+1)).round()));
      final n=i+1;
      final mark=n%7==0 ? '  DANGEROUS' : '';
      return '$n. ${mansions[i]} — Harafi: ${mansionLetters[i]} — Shiga: ${time12(start)} — Fita: ${time12(end)}$mark';
    });
  }

  static List<String> houseRows(double asc){const signs=['Himlu','Sauru','Jauza’a','Sarɗan','Usdu','Sunbula','Mizan','Aƙrabu','Ƙausu','Jadyu','Dalwu','Hutu'];final first=(norm(asc)~/30)%12;final degree=norm(asc)%30;return List.generate(12,(i){final idx=(first+i)%12;return 'Gida ${i+1} — Burji: ${signs[idx]} — Matsayi: ${dms(degree)}';});}
  static List<String> mansionRows(int current){return List.generate(28,(i){final n=i+1; final mark=n==current?'  ← DALI’I YANA NAN':''; return '$n. ${mansions[i]}$mark';});}
  // Jadawalin Manzilolin Dali'i: ana bin ketowar longitude na Ascendant,
  // ba longitude na Wata ba. Ana nuna jerin manziloli 28 daga yanzu.
  static List<String> ascMansionSchedule(DateTime now, double currentAsc){
    const lat=12.0022, lon=8.5919;
    const width=360.0/28.0;
    var cursor=now;
    var previous=norm(currentAsc);
    var accumulated=0.0;
    var segmentStart=now;
    var mansionIndex=(previous/width).floor().clamp(0,27).toInt();
    final rows=<String>[];
    // Kowane zagaye yana neman iyakar Manzila ta gaba bisa ainihin
    // lissafin Dali'i a kowace minti; lokaci yana cikin agogon GMT+1.
    for(var segment=0; segment<28; segment++){
      final entry=segmentStart;
      final target=width-(previous%width);
      accumulated=0.0;
      var guard=0;
      while(accumulated<target && guard<180){
        cursor=cursor.add(const Duration(minutes:1));
        final current=ascendant(cursor,lat,lon);
        final delta=norm(current-previous);
        // A Dala, motsin Dali'i na gaba yana tafiya gaba a tsarin nan.
        accumulated+=delta;
        previous=current;
        guard++;
      }
      final exit=cursor;
      final name=mansions[mansionIndex];
      rows.add('${segment+1}. $name — Harafi: ${mansionLetters[mansionIndex]} — Shiga: ${time12(entry)} — Fita: ${time12(exit)}');
      segmentStart=exit;
      mansionIndex=(mansionIndex+1)%28;
      previous=norm(previous);
    }
    return rows;
  }
  static String _time(DateTime d)=>'${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}';
  static String dms(double v){final x=norm(v); final d=x.floor(); final m=((x-d)*60).floor(); final s=(((x-d)*60-m)*60).round();return '$d° ${m.toString().padLeft(2,'0')}′ ${s.toString().padLeft(2,'0')}″';}
}

class HomePage extends StatefulWidget {const HomePage({super.key}); @override State<HomePage> createState()=>_HomePageState();}
class _HomePageState extends State<HomePage>{
  late DateTime now;
  Timer? timer;
  String language='ha';
  String zodiacMode='Gargajiya';
  Color accentColor=const Color(0xFF176B52);
  bool settingsLoaded=false;
  static const _colourChoices=[Color(0xFF176B52),Color(0xFF3949AB),Color(0xFF7B1FA2),Color(0xFFB45309),Color(0xFF006D77),Color(0xFF374151)];
  Future<void> _loadPreferences() async {
    final prefs=await SharedPreferences.getInstance();
    if(!mounted)return;
    setState(() {
      language=prefs.getString('language')??'ha';
      zodiacMode=prefs.getString('zodiacMode')??'Gargajiya';
      accentColor=Color(prefs.getInt('accentColor')??0xFF176B52);
      settingsLoaded=true;
    });
  }
  Future<void> _saveString(String key,String value) async {final p=await SharedPreferences.getInstance();await p.setString(key,value);}
  Future<void> _saveColour(Color value) async {final p=await SharedPreferences.getInstance();await p.setInt('accentColor',value.value);}
  static const translations={
    'ha': {'title':'TAFIYAR HARAFI','now':'LOKACIN YANZU','clock':'Agogon awa 12 • AM/PM • GMT+1','planet':'Tauraron Sa’a','mansion':'Manzilar Dali’i','buruj':'Burjin Dali’i','letter':'Harafin Manzilar Dali’i','day':'Sa’ar rana','night':'Sa’ar dare','current':'Lokacin yanzu','letterLabel':'Harafi','place':'Wuri: Dala, Kano, Najeriya','mansionNo':'Manzila ta','position':'Matsayin Dali’i','signSystem':'Tsarin Buruj','house':'Gida','sign':'Burji','degree':'Matsayi','danger':'HADARI','currentMark':'DALI’I YANA NAN','entry':'Shiga','exit':'Fita','letterIn':'Harafi'},
    'ar': {'title':'مسير الحروف','now':'الوقت الحالي','clock':'ساعة 12 • AM/PM • GMT+1','planet':'كوكب الساعة','mansion':'منزلة الدليل','buruj':'برج الدليل','letter':'حرف منزلة الدليل','day':'ساعة النهار','night':'ساعة الليل','current':'الوقت الحالي','letterLabel':'الحرف','place':'الموقع: دالا، كانو، نيجيريا','mansionNo':'المنزلة رقم','position':'درجة الدليل','signSystem':'نظام الأبراج','house':'البيت','sign':'البرج','degree':'الدرجة','danger':'نحس','currentMark':'الدليل هنا','entry':'الدخول','exit':'الخروج','letterIn':'الحرف'},
    'en': {'title':'TAFIYAR HARAFI','now':'CURRENT TIME','clock':'12-hour clock • AM/PM • GMT+1','planet':'Planetary Hour','mansion':'Ascendant Mansion','buruj':'Ascendant Sign','letter':'Ascendant Mansion Letter','day':'Day hour','night':'Night hour','current':'Current time','letterLabel':'Letter','place':'Location: Dala, Kano, Nigeria','mansionNo':'Mansion','position':'Ascendant position','signSystem':'Zodiac system','house':'House','sign':'Sign','degree':'Position','danger':'DANGEROUS','currentMark':'CURRENT ASCENDANT','entry':'Start','exit':'End','letterIn':'Letter'},
    'fr': {'title':'TAFIYAR HARAFI','now':'HEURE ACTUELLE','clock':'Horloge 12 h • AM/PM • GMT+1','planet':'Heure planétaire','mansion':'Demeure de l’Ascendant','buruj':'Signe de l’Ascendant','letter':'Lettre de la demeure de l’Ascendant','day':'Heure du jour','night':'Heure de la nuit','current':'Heure actuelle','letterLabel':'Lettre','place':'Lieu : Dala, Kano, Nigeria','mansionNo':'Demeure','position':'Position de l’Ascendant','signSystem':'Système zodiacal','house':'Maison','sign':'Signe','degree':'Position','danger':'DANGEREUX','currentMark':'ASCENDANT ACTUEL','entry':'Début','exit':'Fin','letterIn':'Lettre'}
  };
  String tr(String key)=>translations[language]?[key]??translations['ha']![key]!;
  String get settingsTitle=>language=='ar'?'الإعدادات':language=='en'?'Settings':language=='fr'?'Paramètres':'Saituna';
  String get zodiacLabel=>language=='ar'?'نظام الأبراج':language=='en'?'Zodiac system':language=='fr'?'Système zodiacal':'Tsarin Buruj';
  String get colourLabel=>language=='ar'?'لون التطبيق':language=='en'?'App colour':language=='fr'?'Couleur de l’application':'Launin manhaja';
  String get closeLabel=>language=='ar'?'إغلاق':language=='en'?'Close':language=='fr'?'Fermer':'Rufe';
  @override void initState(){super.initState();now=DateTime.now();_loadPreferences();timer=Timer.periodic(const Duration(seconds:1),(_){if(mounted)setState(()=>now=DateTime.now());});}
  @override void dispose(){timer?.cancel();super.dispose();}
  void openSettings(){
    showDialog(context:context,builder:(dialogContext)=>StatefulBuilder(builder:(context,setDialogState)=>AlertDialog(
      title:Text(settingsTitle),
      content:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(zodiacLabel,style:const TextStyle(fontWeight:FontWeight.bold)),
        const SizedBox(height:8),
        DropdownButtonFormField<String>(
          value:zodiacMode,
          items:const [
            DropdownMenuItem(value:'Gargajiya',child:Text('Gargajiya')),
            DropdownMenuItem(value:'Tropical',child:Text('Tropical')),
            DropdownMenuItem(value:'Sidereal Fagan/Bradley',child:Text('Sidereal Fagan/Bradley')),
            DropdownMenuItem(value:'Sidereal Lahiri',child:Text('Sidereal Lahiri')),
          ],
          onChanged:(v){if(v!=null){setState(()=>zodiacMode=v);setDialogState((){});_saveString('zodiacMode',v);}},
        ),
        const SizedBox(height:18),
        Text(colourLabel,style:const TextStyle(fontWeight:FontWeight.bold)),
        const SizedBox(height:10),
        Wrap(spacing:12,runSpacing:12,children:_colourChoices.map((c)=>InkWell(borderRadius:BorderRadius.circular(30),onTap:(){setState(()=>accentColor=c);setDialogState((){});_saveColour(c);},child:Container(width:42,height:42,decoration:BoxDecoration(color:c,shape:BoxShape.circle,border:Border.all(color:accentColor.value==c.value?Colors.black:Colors.transparent,width:3)),child:accentColor.value==c.value?const Icon(Icons.check,color:Colors.white,size:22):null))).toList()),
      ]),
      actions:[TextButton(onPressed:()=>Navigator.pop(dialogContext),child:Text(closeLabel))],
    )));
  }
  @override Widget build(BuildContext context){
    final a=AstroCalc.calculate(now,zodiacMode:zodiacMode);
    final date='${now.day.toString().padLeft(2,'0')}/${now.month.toString().padLeft(2,'0')}/${now.year}';
    final scheme=ColorScheme.fromSeed(seedColor:accentColor);
    return Theme(data:Theme.of(context).copyWith(colorScheme:scheme,primaryColor:accentColor,scaffoldBackgroundColor:Color.alphaBlend(accentColor.withOpacity(.055),Colors.white),cardColor:Color.alphaBlend(accentColor.withOpacity(.075),Colors.white),appBarTheme:AppBarTheme(backgroundColor:Color.alphaBlend(accentColor.withOpacity(.10),Colors.white),foregroundColor:scheme.onSurface),),child:Scaffold(
      appBar:AppBar(title:Text(tr('title'),style:const TextStyle(fontWeight:FontWeight.bold)),centerTitle:true,
        actions:[IconButton(onPressed:openSettings,icon:const Icon(Icons.settings)),PopupMenuButton<String>(onSelected:(v){setState(()=>language=v);_saveString('language',v);},itemBuilder:(context)=>const [
          PopupMenuItem(value:'ha',child:Text('Hausa')),
          PopupMenuItem(value:'ar',child:Text('العربية')),
          PopupMenuItem(value:'en',child:Text('English')),
          PopupMenuItem(value:'fr',child:Text('Français')),
        ],icon:const Icon(Icons.language))]),
      body:ListView(padding:const EdgeInsets.all(16),children:[
        Card(color:Theme.of(context).colorScheme.primaryContainer,child:Padding(padding:const EdgeInsets.all(20),child:Column(children:[
          Text(tr('now'),style:const TextStyle(fontWeight:FontWeight.w600)),
          const SizedBox(height:8),Text(AstroCalc.time12(now),style:const TextStyle(fontSize:34,fontWeight:FontWeight.bold)),
          Text(date),Text(tr('clock'))
        ]))),
        const SizedBox(height:12),
        ExpandTile(title:tr('planet'),summary:'${a.ruler} • ${a.dayHour?tr('day'):tr('night')}\n${tr('current')}: ${a.hourRange}',icon:Icons.public,details:AstroCalc.planetaryHours24(now),language:language),
        ExpandTile(title:tr('mansion'),summary:'${a.ascMansion}\n${tr('mansionNo')} ${a.ascMansionNumber} • ${tr('position')}: ${AstroCalc.dms(AstroCalc.norm(a.ascLon)%30)}',icon:Icons.nightlight_round,details:AstroCalc.dailyNahisanciRows(now),language:language),
        ExpandTile(title:tr('buruj'),summary:'${a.sign} • $zodiacMode\n${tr('position')}: ${AstroCalc.dms(AstroCalc.norm(a.ascLon)%30)}',icon:Icons.north_east,details:AstroCalc.houseRows(a.ascLon),language:language),
        InfoTile(title:tr('letter'),value:'${AstroCalc.mansionLetters[a.ascMansionNumber-1]} • ${tr('letterLabel')} ${a.ascMansionNumber}',icon:Icons.text_fields),
        const SizedBox(height:12),Text(tr('place'),textAlign:TextAlign.center)
      ])
    ));
  }
}

class ExpandTile extends StatelessWidget {
 final String title,summary; final IconData icon; final List<String> details; final String language;
 const ExpandTile({super.key,required this.title,required this.summary,required this.icon,required this.details,this.language='ha'});
 static const _glyphs={'Zuhal':'♄','Mushtari':'♃','Marikh':'♂','Rana':'☉','Zahra':'♀','Uɗarid':'☿','Wata':'☽'};
 Widget _planetaryRows(BuildContext context) {
   final rows=<Widget>[];
   const lat=12.0022, lon=8.5919;
   final now=DateTime.now();
   final day=DateTime(now.year,now.month,now.day);
   final sunrise=AstroCalc.solarEvent(day,lat,lon,true);
   final sunset=AstroCalc.solarEvent(day,lat,lon,false);
   const weekdays=['Lahadi','Litinin','Talata','Laraba','Alhamis','Jumma’a','Asabar'];
   rows.add(Container(color:Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(.45),padding:const EdgeInsets.all(12),child:Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
     Column(children:[const Text('☀',style:TextStyle(fontSize:25)),Text(AstroCalc.time12(sunrise),style:const TextStyle(fontWeight:FontWeight.w600))]),
     Column(children:[Text(weekdays[now.weekday-1],style:const TextStyle(fontWeight:FontWeight.bold)),Text('${now.day.toString().padLeft(2,'0')}/${now.month.toString().padLeft(2,'0')}/${now.year}'),Text(AstroCalc.time12(now),style:const TextStyle(fontWeight:FontWeight.bold))]),
     Column(children:[const Text('☾',style:TextStyle(fontSize:25)),Text(AstroCalc.time12(sunset),style:const TextStyle(fontWeight:FontWeight.w600))]),
   ])));
   for(var i=0;i<details.length;i++){
     final line=details[i];
     final match=RegExp(r'^\d+\. (?:Rana|Dare) — (.+?) — Shiga: (.+?) — Fita: (.+)$').firstMatch(line);
     if(match==null) continue;
     final planet=match.group(1)!; final enter=match.group(2)!; final leave=match.group(3)!;
     rows.add(Container(
       decoration:BoxDecoration(color:i.isOdd?Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(.35):null,border:Border(bottom:BorderSide(color:Theme.of(context).dividerColor.withOpacity(.35)))),
       padding:const EdgeInsets.symmetric(horizontal:14,vertical:15),
       child:Row(children:[
         SizedBox(width:52,child:Text(_glyphs[planet]??'✦',textAlign:TextAlign.center,style:const TextStyle(fontSize:34,color:Colors.black87))),
         Expanded(child:Text('$enter – $leave',textAlign:TextAlign.center,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w500))),
         SizedBox(width:42,child:Text('${i+1}',textAlign:TextAlign.center,style:const TextStyle(fontSize:20))),
       ])));
   }
   return Column(children:rows);
 }
 String _localizedLine(String raw, String lang) {
   var x=raw;
   const mansionEn=['Al Sharatain','Al بطين','Al Thurayya','Al Dabaran','Al H उقعة','Al Han’ah','Al Dhira','Al Nathrah','Al Tarf','Al Jabhah','Al Zubrah','Al Sarfah','Al Awwa','Al Simak','Al Ghafr','Al Zubana','Al Iklil','Al Qalb','Al Shaulah','Al Na’a’im','Al Baldah','Sa’d al-Dhabih','Sa’d Bula','Sa’d al-Su’ud','Sa’d al-Akhbiyah','Al Fargh al-Muqaddam','Al Fargh al-Mu’akhkhar','Al Risha'];
   const mansionFr=['Al Sharatain','Al Butain','Al Thurayya','Al Dabaran','Al Huq’ah','Al Han’ah','Al Dhira','Al Nathrah','Al Tarf','Al Jabhah','Al Zubrah','Al Sarfah','Al Awwa','Al Simak','Al Ghafr','Al Zubana','Al Iklil','Al Qalb','Al Shaulah','Al Na’im','Al Baldah','Sa’d al-Dhabih','Sa’d Bula','Sa’d al-Su’ud','Sa’d al-Akhbiyah','Al Fargh al-Muqaddam','Al Fargh al-Mu’akhkhar','Al Risha'];
   if(lang=='en'||lang=='fr') { for(var i=0;i<AstroCalc.mansions.length;i++){x=x.replaceAll(AstroCalc.mansions[i],(lang=='en'?mansionEn:mansionFr)[i]);} }
   if(lang=='ar') { x=x.replaceAll('Rana','نهار').replaceAll('Dare','ليل').replaceAll('Harafi:','الحرف:').replaceAll('Shiga:','الدخول:').replaceAll('Fita:','الخروج:').replaceAll('DANGEROUS','نحس').replaceAll('Gida ','البيت ').replaceAll('Burji:','البرج:').replaceAll('Matsayi:','الدرجة:'); }
   if(lang=='en') { x=x.replaceAll('Rana','Day').replaceAll('Dare','Night').replaceAll('Harafi:','Letter:').replaceAll('Shiga:','Start:').replaceAll('Fita:','End:').replaceAll('Gida ','House ').replaceAll('Burji:','Sign:').replaceAll('Matsayi:','Position:').replaceAll('DANGEROUS','DANGEROUS').replaceAll('DALI’I YANA NAN','CURRENT ASCENDANT'); }
   if(lang=='fr') { x=x.replaceAll('Rana','Jour').replaceAll('Dare','Nuit').replaceAll('Harafi:','Lettre :').replaceAll('Shiga:','Début :').replaceAll('Fita:','Fin :').replaceAll('Gida ','Maison ').replaceAll('Burji:','Signe :').replaceAll('Matsayi:','Position :').replaceAll('DANGEROUS','DANGEREUX').replaceAll('DALI’I YANA NAN','ASCENDANT ACTUEL'); }
   return x;
 }
 Widget _styledDetails(BuildContext context) {
   final theme = Theme.of(context);
   final isMansion = title.contains('Manzila') || title.contains('منزلة') || title.contains('Mansion') || title.contains('Demeure');
   final isHouses = title.contains('Burji') || title.contains('برج') || title.contains('Ascendant Sign') || title.contains('Signe');
   return Padding(
     padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
     child: Column(
       children: List.generate(details.length, (i) {
         final line = _localizedLine(details[i], language);
         final number = int.tryParse(line.split('.').first) ?? (i + 1);
         final isCurrent = line.contains('DALI’I YANA NAN') || line.contains('CURRENT ASCENDANT') || line.contains('الدليل هنا') || line.contains('ASCENDANT ACTUEL');
          final isDangerous = line.contains('DANGEROUS') || line.contains('DANGEREUX') || line.contains('نحس');
         final parts = line.split(' — ');
         String heading = line;
         String detail = '';
         if (isMansion && parts.length >= 2) {
           heading = parts[0];
           detail = parts.sublist(1).join(' • ');
         } else if (isHouses && parts.length >= 2) {
           heading = parts[0];
           detail = parts.sublist(1).join(' • ');
         }
         return Container(
           width: double.infinity,
           margin: const EdgeInsets.only(bottom: 9),
           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
           decoration: BoxDecoration(
             color: isCurrent
                 ? theme.colorScheme.primaryContainer
                 : theme.colorScheme.surfaceContainerHighest.withOpacity(.55),
             borderRadius: BorderRadius.circular(14),
             border: Border.all(
               color: isCurrent
                   ? theme.colorScheme.primary
                   : theme.dividerColor.withOpacity(.25),
             ),
           ),
           child: Row(
             crossAxisAlignment: CrossAxisAlignment.center,
             children: [
               Container(
                 width: 34,
                 height: 34,
                 alignment: Alignment.center,
                 decoration: BoxDecoration(
                   color: theme.colorScheme.primary,
                   shape: BoxShape.circle,
                 ),
                 child: Text(
                   '$number',
                   style: TextStyle(
                     color: theme.colorScheme.onPrimary,
                     fontWeight: FontWeight.bold,
                   ),
                 ),
               ),
               const SizedBox(width: 12),
               Expanded(
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Text(
                       heading,
                       style: const TextStyle(
                         fontWeight: FontWeight.bold,
                         fontSize: 16,
                       ),
                       textDirection: isMansion ? TextDirection.rtl : TextDirection.ltr,
                     ),
                     if (detail.isNotEmpty) ...[
                       const SizedBox(height: 5),
                       Text(detail, style: TextStyle(
                         color: isDangerous ? Colors.red : theme.colorScheme.onSurfaceVariant,
                         fontSize: 14,
                         fontWeight: isDangerous ? FontWeight.bold : FontWeight.normal,
                       )),
                     ],
                     if (isCurrent) ...[
                       const SizedBox(height: 5),
                       Text('Matsayin Dali’i na yanzu',
                         style: TextStyle(
                           color: theme.colorScheme.primary,
                           fontWeight: FontWeight.w600,
                         )),
                     ],
                   ],
                 ),
               ),
               if (isDangerous) ...[
                  const SizedBox(width: 6),
                  const Text('☠', style: TextStyle(fontFamily:'Noto Sans Symbols', color: Colors.red, fontSize: 32, fontWeight: FontWeight.w900)),
                ],
                Icon(Icons.chevron_right, color: isDangerous ? Colors.red : theme.colorScheme.primary),
             ],
           ),
         );
       }),
     ),
   );
 }
 @override Widget build(BuildContext context) => Card(
   clipBehavior: Clip.antiAlias,
   child: ExpansionTile(
     leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
     title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
     subtitle: Text(summary),
     children: (title == 'Tauraron Sa’a' || title == 'كوكب الساعة' || title == 'Planetary Hour' || title == 'Heure planétaire')
       ? [_planetaryRows(context)]
       : [_styledDetails(context)],
   ),
 );
}

class InfoTile extends StatelessWidget{final String title,value;final IconData icon;const InfoTile({super.key,required this.title,required this.value,required this.icon});@override Widget build(BuildContext context)=>Card(child:ListTile(isThreeLine:true,leading:Icon(icon,color:Theme.of(context).colorScheme.primary),title:Text(title,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text(value)));}
