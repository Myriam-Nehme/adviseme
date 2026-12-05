import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../state/app_state.dart';
import '../../widgets/glass.dart';

class AppearanceSettings extends StatelessWidget {
 const AppearanceSettings({super.key});
 @override Widget build(BuildContext context){final s=AppScope.of(context);return GlassCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Appearance',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),const SizedBox(height:8),for(final mode in ThemeMode.values)RadioListTile<ThemeMode>(title:Text(switch(mode){ThemeMode.system=>'Follow system',ThemeMode.light=>'Light',ThemeMode.dark=>'Dark'}),value:mode,groupValue:s.themeMode,onChanged:(v){if(v!=null)s.setThemeMode(v);}),const Text('Theme preference is saved on this device.')]));}
}
class LocalProfilePhoto extends StatefulWidget {
 final String userId,initials;final Color color;const LocalProfilePhoto({super.key,required this.userId,required this.initials,required this.color});
 @override State<LocalProfilePhoto> createState()=>_LocalProfilePhotoState();
}
class _LocalProfilePhotoState extends State<LocalProfilePhoto>{
 String? photo;String get key=>'profilePhoto:${widget.userId}';
 @override void initState(){super.initState();SharedPreferences.getInstance().then((p){if(mounted)setState(()=>photo=p.getString(key));});}
 Future<void> pick()async{try{final f=await ImagePicker().pickImage(source:ImageSource.gallery,maxWidth:300,maxHeight:300,imageQuality:75);if(f==null)return;final data=base64Encode(await f.readAsBytes());if(data.length>180000)throw Exception();final p=await SharedPreferences.getInstance();await p.setString(key,data);if(mounted)setState(()=>photo=data);}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Choose a smaller profile picture.')));}}
 @override Widget build(BuildContext context)=>Column(mainAxisSize:MainAxisSize.min,children:[InkWell(onTap:pick,child:photo==null?Avatar(initials:widget.initials,color:widget.color,size:58):CircleAvatar(radius:29,backgroundImage:MemoryImage(base64Decode(photo!)))),TextButton(onPressed:pick,child:const Text('Photo')),if(photo!=null)TextButton(onPressed:()async{final p=await SharedPreferences.getInstance();await p.remove(key);if(mounted)setState(()=>photo=null);},child:const Text('Remove'))]);
}
