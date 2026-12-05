import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/engineering_curriculum.dart';
import '../../state/app_state.dart';
import '../../widgets/glass.dart';
import 'course_history.dart';

class EngineeringProgressScreen extends StatefulWidget {
  const EngineeringProgressScreen({super.key});
  @override State<EngineeringProgressScreen> createState() => _EngineeringProgressScreenState();
}
class _EngineeringProgressScreenState extends State<EngineeringProgressScreen> {
  final records = <String,String>{};
  final query = TextEditingController();
  String get major => AppScope.read(context).student!.major;
  String get storageKey => curriculumKey(AppScope.read(context).student!.id,major);
  List<Map<String,dynamic>> get curriculum => curriculumFor(major);
  bool ready = false, saving = false;
  String? error;
  String filter = 'All courses';
  int term = 0;
  @override void initState() {
    super.initState();
    load();
  }
  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(storageKey);
      if(!mounted)return;
      if(raw != null) records.addAll(Map<String,String>.from(jsonDecode(raw) as Map));
      if(!mounted)return;
      final current=AppScope.read(context).student!.courses.toSet();
      records.removeWhere((code,result)=>result=='In progress'&&!current.contains(code));
      for(final code in current){if(records[code]==null)records[code]='In progress';}
    } catch (_) { error = 'Unable to read saved curriculum progress.'; }
    if(mounted) setState(() => ready = true);
  }
  @override void dispose() { query.dispose(); super.dispose(); }
  Future<void> save() async {
    setState(() => saving = true);
    try {
      final p = await SharedPreferences.getInstance();
      if(!await p.setString(storageKey,jsonEncode(records))) throw StateError('Save failed');
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Curriculum progress saved on this device.')));
    } catch (_) { if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Save failed. Please retry.'))); }
    finally { if(mounted) setState(() => saving = false); }
  }
  Map<String,dynamic> course(String code) => curriculum.firstWhere((c)=>c['code']==code,orElse:()=> <String,dynamic>{});
  bool passed(String code) {
    final c=course(code), r=records[code];
    if(c.isEmpty || r==null) return false;
    if(r=='Transfer'||r=='Self-reported pass') return true;
    if(c['passing']=='P') return r=='P';
    return (double.tryParse(r)??-1)>=(double.tryParse(c['passing'] as String)??101);
  }
  List<String> blockers(Map<String,dynamic> c) {
    final result=<String>[];
    for(final p in (c['pre'] as List).cast<String>()) {
      if(!RegExp(r'^[A-Z]{3}\d{3}(?:\s*\(Y\))?(?:\s+[Oo][Rr]\s+[A-Z]{3}\d{3}(?:\s*\(Y\))?)*$').hasMatch(p.trim())){result.add(p);continue;}
      final options=p.split(RegExp(r'\s+[Oo][Rr]\s+'));
      if(options.any((x)=>passed(x.trim().replaceAll('(Y)','').trim())))continue;
      if(major=='electrical-engineering'&&options.any((x)=>x.contains('(Y)')&&records[x.replaceAll('(Y)','').trim()]=='In progress'))continue;
      result.add(p.contains('(Y)')?'$p — concurrent study or advisor confirmation':p);
    }
    if(c['passing']=='?')result.add('Passing grade not supplied; confirm with advisor');
    return result;
  }
  List<String> concurrent(Map<String,dynamic> c) => (c['co'] as List).cast<String>().where((p)=>!passed(p)).toList();
  String status(Map<String,dynamic> c) {
    final code=c['code'] as String;
    if(passed(code)) return 'Completed';
    if(records[code]=='In progress') return 'In progress';
    if(records[code]!=null) return c['passing']=='?'?'Needs verification':'Not passed';
    if(blockers(c).isNotEmpty) return 'Prerequisite pending';
    if(concurrent(c).isNotEmpty) return 'Corequisite needed';
    return 'Eligible';
  }
  Future<void> edit(Map<String,dynamic> c) async {
    final code=c['code'] as String;
    final controller=TextEditingController(text:double.tryParse(records[code]??'')!=null?records[code]:'');
    final form=GlobalKey<FormState>();
    final result=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(title:Text('$code — ${c['name']}'),content:SingleChildScrollView(child:Form(key:form,child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Text('${c['credits']} credits · Passing grade: ${c['passing']}'),const SizedBox(height:12),
      if(c['passing']!='P') TextFormField(controller:controller,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Final grade / 100'),validator:(v){final n=double.tryParse(v??'');return n==null||!n.isFinite||n<0||n>100?'Enter 0–100':null;}),
      const SizedBox(height:8),
      FilledButton(onPressed:(){if(c['passing']=='P'){Navigator.pop(ctx,'P');}else if(form.currentState!.validate()){Navigator.pop(ctx,controller.text);}},child:Text(c['passing']=='P'?'Mark passed':'Save grade')),
      OutlinedButton(onPressed:()=>Navigator.pop(ctx,'In progress'),child:const Text('Mark in progress')),
      OutlinedButton(onPressed:()=>Navigator.pop(ctx,'Self-reported pass'),child:const Text('Mark previously passed (self-reported)')),
      OutlinedButton(onPressed:()=>Navigator.pop(ctx,'Transfer'),child:const Text('Mark validated / transfer credit')),
      if(c['passing']=='P') OutlinedButton(onPressed:()=>Navigator.pop(ctx,'F'),child:const Text('Mark not passed')),
      TextButton(onPressed:()=>Navigator.pop(ctx,''),child:const Text('Clear record')),
    ]))),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel'))]));
    // Avoid disposing a controller during the dialog's exit animation.
    if(!mounted||result==null)return;
    setState((){if(result.isEmpty){records.remove(code);}else{records[code]=result;}});
    await save();
  }
  @override Widget build(BuildContext context) {
    final theme=Theme.of(context), scheme=theme.colorScheme;
    int earned(String category)=>curriculum.where((c)=>c['category']==category&&passed(c['code'] as String)).fold<int>(0,(sum,c)=>sum+(c['credits'] as int)) + (major=='mechanical-engineering'&&category=='Technical elective'?(int.tryParse(records['__validatedElectives']??'0')??0).clamp(0,11).toInt():0);
    final goals=curriculumGoals(major);
    final total=goals.entries.fold<int>(0,(sum,e)=>sum+earned(e.key).clamp(0,e.value).toInt());
    final required=curriculum.where((c)=>!isCurriculumElective(c)).toList();
    final remaining=required.where((c)=>!passed(c['code'] as String)).length;
    final graded=curriculum.where((c)=>double.tryParse(records[c['code']]??'')!=null).toList();
    final credits=graded.fold<int>(0,(a,c)=>a+(c['credits'] as int));
    final points=graded.fold<double>(0,(a,c)=>a+(c['credits'] as int)*double.parse(records[c['code']]!));
    final visible=curriculum.where((c){final q=query.text.trim().toLowerCase();return (term==0||c['term']==term)&&(filter=='All courses'||filter==c['category']||filter==status(c))&&('${c['code']} ${c['name']}'.toLowerCase().contains(q));}).toList()..sort((a,b){final at=a['term'] as int,bt=b['term'] as int;return (at==0?99:at).compareTo(bt==0?99:bt);});
    Widget progress(String label,int value,int goal)=>Padding(padding:const EdgeInsets.only(top:12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('$label: $value / $goal credits'),const SizedBox(height:5),LinearProgressIndicator(value:(value/goal).clamp(0.0,1.0).toDouble())]));
    return Scaffold(appBar:AppBar(title:Text('${engineeringMajorNames[major]??major} curriculum')),body:GlassBackground(child:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:1000),child:!ready?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.all(20),children:[
      Text('Your degree journey',style:theme.textTheme.headlineMedium),const Text('USEK · Personal planning, not an official transcript.'),const SizedBox(height:16),
      OutlinedButton.icon(onPressed:() async {await Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>const CourseHistoryScreen(editing:true)));if(mounted){setState((){records.clear();term=0;filter='All courses';ready=false;});await load();}},icon:const Icon(Icons.edit_outlined),label:const Text('Review previous and current courses')),
      GlassCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('$total / 146 credits',style:theme.textTheme.headlineSmall),Text('${146-total} credits remaining'),const SizedBox(height:8),LinearProgressIndicator(value:(total/146).clamp(0.0,1.0).toDouble(),minHeight:10),const SizedBox(height:8),Text('${(total/146*100).clamp(0,100).toStringAsFixed(1)}% of degree credit target · $remaining required course records outstanding'),Text('Credit-weighted entered grade average: ${credits==0?'—':(points/credits).toStringAsFixed(2)} / 100'),const Text('No official 4.0 conversion is supplied in the curriculum.'),for(final e in goals.entries) progress(e.key,earned(e.key),e.value)])),
      const SizedBox(height:12),GlassCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Curriculum verification needed',style:theme.textTheme.titleMedium),Text(curriculumNote(major))])),
      if(major=='mechanical-engineering') GlassCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Validated technical elective credits (manual entry)'),const Text('The photograph supplies the 11-credit requirement, not the elective catalog. Enter only credits already validated.'),DropdownButtonFormField<int>(value:(int.tryParse(records['__validatedElectives']??'0')??0).clamp(0,11).toInt(),items:[for(var i=0;i<=11;i++)DropdownMenuItem(value:i,child:Text('$i credits'))],onChanged:saving?null:(v){setState(()=>records['__validatedElectives']='${v??0}');save();})])),
      if(error!=null) Text(error!,style:TextStyle(color:scheme.error)),const SizedBox(height:16),
      TextField(controller:query,onChanged:(_)=>setState((){}),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),labelText:'Search by course code or title')),const SizedBox(height:12),
      DropdownButtonFormField<int>(value:term,decoration:const InputDecoration(labelText:'Recommended term'),items:[const DropdownMenuItem(value:0,child:Text('All terms and electives')),for(var i=1;i<=curriculum.fold<int>(0,(a,c)=>(c['term'] as int)>a?c['term'] as int:a);i++)DropdownMenuItem(value:i,child:Text('Term $i · Year ${(i-1)~/3+1}'))],onChanged:(v)=>setState(()=>term=v??0)),const SizedBox(height:12),
      DropdownButtonFormField<String>(value:filter,decoration:const InputDecoration(labelText:'Filter'),items:[for(final f in ['All courses',...goals.keys,'Completed','In progress','Not passed','Needs verification','Eligible','Corequisite needed','Prerequisite pending'])DropdownMenuItem(value:f,child:Text(f))],onChanged:(v)=>setState(()=>filter=v??'All courses')),const SizedBox(height:12),
      if(major=='computer-engineering'&&const {7:3,10:3,11:5,13:6}.containsKey(term)) GlassCard(child:Text('Recommended technical elective credits this term: ${const {7:3,10:3,11:5,13:6}[term]}. Select elective options under All terms.')),
      if(major=='computer-engineering'&&(term==10||term==11))const GlassCard(child:Text('Recommended faculty elective credits this term: 3. Select faculty electives under All terms.')),
      if(major=='computer-engineering'&&term==12)const GlassCard(child:Text('Internship II at industry. The credited course GIN581 is listed in term 13.')),
      if(visible.isEmpty)const GlassCard(child:Text('No matching courses.')),
      for(final c in visible) Padding(padding:const EdgeInsets.only(bottom:10),child:GlassCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Expanded(child:Text('${c['code']} · ${c['name']}',style:theme.textTheme.titleMedium)),IconButton(onPressed:saving?null:()=>edit(c),icon:const Icon(Icons.edit_outlined),tooltip:'Edit course record')]),Text('${c['credits']} credits · ${c['category']} · ${c['term']==0?(isCurriculumElective(c)?'Elective option':'Term not supplied'):'Term ${c['term']}'} · Pass: ${c['passing']}'),const SizedBox(height:6),Text('${status(c)}${records[c['code']]==null?'':' · ${records[c['code']]}'}',style:TextStyle(fontWeight:FontWeight.bold,color:passed(c['code'] as String)?scheme.primary:scheme.onSurface)),if((c['pre'] as List).isNotEmpty)Text('Prerequisites: ${(c['pre'] as List).join(', ')}'),if((c['co'] as List).isNotEmpty)Text('Corequisites: ${(c['co'] as List).join(', ')}'),if(!passed(c['code'] as String)&&blockers(c).isNotEmpty)Text('Pending: ${blockers(c).join(', ')}'),if(!passed(c['code'] as String)&&concurrent(c).isNotEmpty)Text('Take with: ${concurrent(c).join(', ')}')]))),
      const SizedBox(height:16),const Text('Academic records are manually entered and saved locally per student. Previous manual tracker data is retained separately; no automatic conversion is attempted.')
    ]))))));
  }
}
