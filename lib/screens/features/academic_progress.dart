import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../state/app_state.dart';
import '../../widgets/glass.dart';
import 'engineering_progress.dart';
import '../../data/engineering_curriculum.dart';

class AcademicProgressScreen extends StatelessWidget {
  const AcademicProgressScreen({super.key});
  @override Widget build(BuildContext context) => engineeringMajorNames.containsKey(AppScope.read(context).student?.major) ? const EngineeringProgressScreen() : const ManualAcademicProgressScreen();
}


class ManualAcademicProgressScreen extends StatefulWidget {
  const ManualAcademicProgressScreen({super.key});
  @override
  State<ManualAcademicProgressScreen> createState() => _AcademicProgressScreenState();
}
class _AcademicProgressScreenState extends State<ManualAcademicProgressScreen> {
  final target = TextEditingController();
  final previous = TextEditingController(text: '0');
  final courses = <Map<String, dynamic>>[];
  final form = GlobalKey<FormState>();
  late String key;
  bool ready = false, saving = false;
  String? error;
  @override
  void initState() {
    super.initState();
    key = 'degreeProgress:${AppScope.read(context).student!.id}';
    load();
  }
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (!mounted) return;
      if (raw != null) {
        final data = jsonDecode(raw) as Map;
        target.text = data['target'] as String;
        previous.text = data['previous'] as String;
        courses.addAll((data['courses'] as List).map((e) => Map<String,dynamic>.from(e as Map)));
      }
    } catch (_) { error = 'Could not load saved progress.'; }
    if (mounted) setState(() => ready = true);
  }
  @override
  void dispose() { target.dispose(); previous.dispose(); super.dispose(); }
  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    setState(() => saving = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final ok = await prefs.setString(key, jsonEncode({'target':target.text,'previous':previous.text,'courses':courses}));
      if (!ok) throw StateError('Save failed');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Academic progress saved on this device.')));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unable to save progress. Try again.')));
    } finally { if (mounted) setState(() => saving = false); }
  }
  String? number(String? s, double min, double max) {
    final n = double.tryParse(s ?? '');
    return n == null || !n.isFinite || n < min || n > max ? 'Enter a number from $min to $max' : null;
  }
  Future<void> edit([int? index]) async {
    final old = index == null ? null : courses[index];
    final name = TextEditingController(text: old?['name'] as String? ?? '');
    final credits = TextEditingController(text: old?['credits']?.toString() ?? '3');
    final points = TextEditingController(text: old?['points']?.toString() ?? '');
    final k = GlobalKey<FormState>();
    final result = await showDialog<Map<String,dynamic>>(context: context, builder: (ctx) => AlertDialog(
      title: Text(index == null ? 'Add completed course' : 'Edit completed course'),
      content: SingleChildScrollView(child: Form(key:k,child: Column(mainAxisSize: MainAxisSize.min,children:[
        TextFormField(controller:name,decoration:const InputDecoration(labelText:'Course name or code'),validator:(v)=>v==null||v.trim().isEmpty?'Enter a course':null),
        const SizedBox(height:12),
        TextFormField(controller:credits,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Earned credits'),validator:(v)=>number(v,0.5,30)),
        const SizedBox(height:12),
        TextFormField(controller:points,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Grade points (0–4, optional)'),validator:(v)=>v==null||v.trim().isEmpty?null:number(v,0,4)),
        const SizedBox(height:8), const Text('Enter earned credits only. Leave grade points blank for ungraded or transfer credits.'),
      ]))), actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),FilledButton(onPressed:(){if(k.currentState!.validate())Navigator.pop(ctx,{'name':name.text.trim(),'credits':double.parse(credits.text),'points':double.tryParse(points.text)});},child:const Text('Apply'))]));
    // Dialog route can still be animating out; controllers are no longer needed by this screen.
    if (!mounted || result == null) return;
    setState(() { if(index==null) courses.add(result); else courses[index]=result; });
  }
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final goal = double.tryParse(target.text) ?? 0;
    final base = double.tryParse(previous.text) ?? 0;
    final earned = (base.isFinite && base >= 0 ? base : 0) + courses.fold<double>(0,(a,c)=>a+(c['credits'] as num).toDouble());
    final fraction = goal.isFinite && goal > 0 ? (earned/goal).clamp(0.0,1.0).toDouble() : 0.0;
    final graded = courses.where((c)=>c['points']!=null);
    final gradedCredits = graded.fold<double>(0,(a,c)=>a+(c['credits'] as num).toDouble());
    final gpa = gradedCredits == 0 ? null : graded.fold<double>(0,(a,c)=>a+(c['credits'] as num)*(c['points'] as num))/gradedCredits;
    String fmt(double n) => n.toStringAsFixed(n==n.roundToDouble()?0:1);
    return Scaffold(appBar:AppBar(title:const Text('Academic progress')),body:GlassBackground(child:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:850),child:!ready?const Center(child:CircularProgressIndicator()):Form(key:form,child:ListView(padding:const EdgeInsets.all(20),children:[
      Text('Your degree journey',style:Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height:8),const Text('Personal planning only — not an official USEK transcript. Data is entered manually and saved in this browser or device, separately for each student.'),
      if(error!=null) Text(error!,style:TextStyle(color:scheme.error)),
      const SizedBox(height:16),
      GlassCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(goal.isFinite&&goal>0?'${(fraction*100).toStringAsFixed(0)}% of credit goal':'Set your credit goal',style:Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height:12), LinearProgressIndicator(value:fraction,minHeight:10,borderRadius:BorderRadius.circular(8)),const SizedBox(height:12),
        Text('${fmt(earned.toDouble())} earned credits${goal.isFinite&&goal>0?' · ${fmt((goal-earned).clamp(0.0,goal).toDouble())} remaining':''}'),
        const SizedBox(height:16),Text('Estimated GPA: ${gpa?.toStringAsFixed(2)??'—'} / 4.00',style:Theme.of(context).textTheme.titleLarge),
        const Text('Credit-weighted GPA for graded courses entered below only. Not an official cumulative GPA.'),
      ])),const SizedBox(height:16),
      GlassCard(child:Column(children:[
        TextFormField(controller:target,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Degree credits required'),validator:(v)=>number(v,1,500),onChanged:(_)=>setState((){})),const SizedBox(height:14),
        TextFormField(controller:previous,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Other previously earned credits',helperText:'Do not include courses entered below.'),validator:(v)=>number(v,0,500),onChanged:(_)=>setState((){})),
      ])),const SizedBox(height:20),
      Row(children:[Expanded(child:Text('Completed courses',style:Theme.of(context).textTheme.titleLarge)),TextButton.icon(onPressed:()=>edit(),icon:const Icon(Icons.add),label:const Text('Add course'))]),
      if(courses.isEmpty)const GlassCard(child:Text('No courses entered yet. Add completed courses to track credits and grades.')),
      for(int i=0;i<courses.length;i++) Padding(padding:const EdgeInsets.only(bottom:10),child:GlassCard(child:ListTile(title:Text(courses[i]['name'] as String),subtitle:Text('${courses[i]['credits']} credits · ${courses[i]['points']??'Ungraded'}'),onTap:()=>edit(i),trailing:IconButton(tooltip:'Remove course',onPressed:()=>setState(()=>courses.removeAt(i)),icon:const Icon(Icons.delete_outline))))),
      const SizedBox(height:16),FilledButton.icon(onPressed:saving?null:save,icon:const Icon(Icons.save_outlined),label:Text(saving?'Saving…':'Save progress')),
    ])))))));
  }
}
