import 'package:flutter/material.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/firebase_repository.dart';
import '../../state/app_state.dart';
import '../../widgets/glass.dart';
import '../sign_in_screen.dart';
import 'study_hub.dart';

class AdminGate extends StatefulWidget {
 final Widget fallback;const AdminGate({super.key,required this.fallback});
 @override State<AdminGate> createState()=>_AdminGateState();
}
class _AdminGateState extends State<AdminGate>{
 late final Future<bool> admin=_check();
 Future<bool> _check()async{try{if(AppScope.read(context).repo is! FirebaseRepository)return false;final token=await FirebaseAuth.instance.currentUser?.getIdTokenResult();return token?.claims?['advisemeAdmin']==true;}catch(_){return false;}}
 @override Widget build(BuildContext context)=>FutureBuilder<bool>(future:admin,builder:(context,s)=>s.connectionState!=ConnectionState.done?const Scaffold(body:Center(child:CircularProgressIndicator())):s.data==true?const AdminScreen():widget.fallback);
}
class AdminScreen extends StatefulWidget{const AdminScreen({super.key});@override State<AdminScreen> createState()=>_AdminScreenState();}
class _AdminScreenState extends State<AdminScreen>{
 late Future<dynamic> data=load();bool busy=false;
 Future<dynamic> load()async=>(await FirebaseFunctions.instance.httpsCallable('adminOverview').call()).data;
 Future<void> action(String kind)async{final first=TextEditingController(),second=TextEditingController();final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:Text(kind=='announce'?'Publish announcement':'Assign advisor'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:first,decoration:InputDecoration(labelText:kind=='announce'?'Title':'Student UID')),TextField(controller:second,maxLines:kind=='announce'?4:1,decoration:InputDecoration(labelText:kind=='announce'?'Message':'Professor ID'))]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Confirm'))]));final a=first.text.trim(),b=second.text.trim();first.dispose();second.dispose();if(ok!=true||a.isEmpty||b.isEmpty||!mounted)return;setState(()=>busy=true);try{await FirebaseFunctions.instance.httpsCallable('adminAction').call({'kind':kind,'first':a,'second':b});if(mounted){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Saved.')));setState(()=>data=load());}}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Action failed. Verify administrator authorization and deployed functions.')));}finally{if(mounted)setState(()=>busy=false);}}
 @override Widget build(BuildContext context)=>FeaturePage(title:'University administration',child:ListView(padding:const EdgeInsets.all(20),children:[FutureBuilder<dynamic>(future:data,builder:(context,s){if(s.hasError)return const GlassCard(child:Text('Admin service unavailable. Deploy the V7 administrator functions.'));if(!s.hasData)return const LinearProgressIndicator();final m=s.data as Map;return GlassCard(child:Column(children:[for(final k in ['students','professors','bookings','completed'])ListTile(title:Text(k),trailing:Text('${m[k]??0}'))]));}),const SizedBox(height:16),FilledButton(onPressed:busy?null:()=>action('announce'),child:const Text('Publish university announcement')),OutlinedButton(onPressed:busy?null:()=>action('advisor'),child:const Text('Assign academic advisor')),OutlinedButton(onPressed:()=>setState(()=>data=load()),child:const Text('Refresh statistics')),OutlinedButton(onPressed:(){final s=AppScope.read(context);Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute<void>(builder:(_)=>const SignInScreen()),(_)=>false);s.signOut();},child:const Text('Sign out'))]));
}
