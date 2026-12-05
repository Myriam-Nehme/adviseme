import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/firebase_repository.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../utils/format.dart';
import '../../widgets/glass.dart';
import 'study_hub.dart';

Future<void> rescheduleDialog(BuildContext context, Booking booking) async {
  final state=AppScope.read(context);
  final slots=state.freeSlots(booking.professor.id);
  final next=await showDialog<Slot>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Choose a new time'),content:SizedBox(width:480,child:slots.isEmpty?const Text('No available times. Your current booking is unchanged.'):ListView(shrinkWrap:true,children:[for(final s in slots)ListTile(title:Text(fmtDayTime(s.start)),subtitle:state.classClash(s)==null?null:const Text('Conflicts with a class'),onTap:()=>Navigator.pop(ctx,s))])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Keep current booking'))]));
  if(next==null||!context.mounted)return;
  final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Confirm reschedule?'),content:Text('Move your appointment from ${fmtDayTime(booking.slot.start)} to ${fmtDayTime(next.start)}?${state.classClash(next)==null?'':' This time overlaps a class.'}'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Back')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Reschedule'))]));
  if(ok!=true||!context.mounted)return;
  try{await state.reschedule(booking,next);if(context.mounted){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Appointment rescheduled.')));Navigator.pop(context);}}
  on BookingRuleException catch(e){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.message)));}
  catch(_){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Unable to reschedule. Refresh your appointments before trying again.')));}
}

Future<void> addCalendar(BuildContext context,Booking b) async {
 String utc(DateTime d)=>d.toUtc().toIso8601String().replaceAll(RegExp(r'[-:]'),'').split('.').first+'Z';
 final uri=Uri.https('calendar.google.com','/calendar/render',{'action':'TEMPLATE','text':b.type.label,'dates':'${utc(b.slot.start)}/${utc(b.slot.end)}','location':b.professor.office});
 try{if(await launchUrl(uri,mode:LaunchMode.externalApplication))return;}catch(_){}
 if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Unable to open Google Calendar.')));
}

class AppointmentPass extends StatelessWidget {
 final Booking booking;const AppointmentPass({super.key,required this.booking});
 @override Widget build(BuildContext context)=>FeaturePage(title:'Appointment pass',child:ListView(padding:const EdgeInsets.all(24),children:[GlassCard(child:Column(children:[Text(booking.professor.name,style:Theme.of(context).textTheme.titleLarge),Text(fmtDayTime(booking.slot.start)),const SizedBox(height:16),Container(color:Colors.white,padding:const EdgeInsets.all(12),child:QrImageView(data:'adviseme:${booking.id}',size:220,backgroundColor:Colors.white)),const SizedBox(height:12),SelectableText(booking.id),TextButton(onPressed:()=>Clipboard.setData(ClipboardData(text:booking.id)),child:const Text('Copy appointment reference')),const Text('Show this reference to your professor in person. It identifies a booking; it is not proof of identity.')]))]));
}

class BookingChat extends StatefulWidget {
 final Booking booking;const BookingChat({super.key,required this.booking});
 @override State<BookingChat> createState()=>_BookingChatState();
}
class _BookingChatState extends State<BookingChat>{
 final controller=TextEditingController();bool busy=false;
 CollectionReference<Map<String,dynamic>> get messages=>FirebaseFirestore.instance.collection('bookings').doc(widget.booking.id).collection('messages');
 @override void dispose(){controller.dispose();super.dispose();}
 Future<void> send()async{final text=controller.text.trim();final uid=FirebaseAuth.instance.currentUser?.uid;if(text.isEmpty||uid==null||busy)return;setState(()=>busy=true);try{await messages.add({'senderId':uid,'text':text,'sentAt':FieldValue.serverTimestamp()});if(mounted)controller.clear();}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Message failed. Check connection and V7 Firestore rules.')));}finally{if(mounted)setState(()=>busy=false);}}
 @override Widget build(BuildContext context){if(AppScope.of(context).repo is! FirebaseRepository)return const FeaturePage(title:'Appointment messages',child:Center(child:Text('Messaging requires the live Firebase backend.')));final uid=FirebaseAuth.instance.currentUser?.uid;return FeaturePage(title:'Appointment messages',child:Column(children:[Expanded(child:StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:messages.orderBy('sentAt',descending:true).limit(100).snapshots(),builder:(context,s){if(s.hasError)return const Center(child:Text('Messaging unavailable. Publish the V7 rules first.'));if(!s.hasData)return const Center(child:CircularProgressIndicator());final docs=s.data!.docs;return ListView.builder(reverse:true,padding:const EdgeInsets.all(16),itemCount:docs.length,itemBuilder:(context,i){final d=docs[i].data();return Padding(padding:const EdgeInsets.only(bottom:8),child:Align(alignment:d['senderId']==uid?Alignment.centerRight:Alignment.centerLeft,child:GlassCard(child:Text('${d['text']??''}'))));});})),Padding(padding:const EdgeInsets.all(12),child:Row(children:[Expanded(child:TextField(controller:controller,maxLength:2000,decoration:const InputDecoration(hintText:'Message',counterText:''))),IconButton(onPressed:busy?null:send,icon:const Icon(Icons.send))]))]));}
}

class ProfessorMeetingTools extends StatefulWidget {
 final Booking booking;const ProfessorMeetingTools({super.key,required this.booking});
 @override State<ProfessorMeetingTools> createState()=>_ProfessorMeetingToolsState();
}
class _ProfessorMeetingToolsState extends State<ProfessorMeetingTools>{
 bool busy=false;
 Future<void> record(String status)async{final b=widget.booking;final state=AppScope.read(context);if(state.professor?.id!=b.professor.id||state.clock().isBefore(b.slot.start.subtract(const Duration(minutes:15))))return;setState(()=>busy=true);try{await FirebaseFirestore.instance.collection('bookings').doc(b.id).update({'attendance':status,'status':'completed'});if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Attendance recorded.')));}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Unable to record attendance. Check V7 rules.')));}finally{if(mounted)setState(()=>busy=false);}}
 Future<void> notes()async{final ref=FirebaseFirestore.instance.collection('bookings').doc(widget.booking.id).collection('private').doc('notes');final c=TextEditingController();try{final d=await ref.get();c.text=d.data()?['text'] as String? ?? '';if(!mounted)return;final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Private meeting notes'),content:TextField(controller:c,maxLines:5,maxLength:4000),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Save'))]));if(ok==true)await ref.set({'text':c.text,'updatedAt':FieldValue.serverTimestamp()});}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Private notes unavailable. Check V7 rules.')));}finally{c.dispose();}}
 Future<void> checkin()async{final c=TextEditingController();final match=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Verify appointment pass'),content:TextField(controller:c,decoration:const InputDecoration(hintText:'Appointment reference from student')),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,c.text.trim().replaceFirst('adviseme:','')==widget.booking.id),child:const Text('Confirm'))]));c.dispose();if(match==true&&mounted)await record('attended');else if(match==false&&mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Reference does not match this booking.')));}
 @override Widget build(BuildContext context){final s=AppScope.of(context);if(s.repo is! FirebaseRepository)return const SizedBox.shrink();final b=widget.booking;return GlassCard(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[const Text('Meeting management'),TextButton.icon(onPressed:()=>openFeature(context,BookingChat(booking:b)),icon:const Icon(Icons.chat),label:const Text('Messages')),TextButton.icon(onPressed:notes,icon:const Icon(Icons.note_alt),label:const Text('Private notes')),if(b.status==BookingStatus.upcoming) ...[TextButton.icon(onPressed:busy||s.clock().isBefore(b.slot.start.subtract(const Duration(minutes:15)))?null:checkin,icon:const Icon(Icons.qr_code),label:const Text('Confirm appointment pass')),TextButton(onPressed:busy||s.clock().isBefore(b.slot.end)?null:()=>record('no_show'),child:const Text('Mark no-show'))]]));}
}
