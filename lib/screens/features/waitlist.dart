import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/firebase_repository.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../widgets/glass.dart';

class WaitlistControl extends StatelessWidget {
 final Professor professor;const WaitlistControl({super.key,required this.professor});
 @override Widget build(BuildContext context){
  final state=AppScope.of(context);
  if(state.repo is! FirebaseRepository)return const SizedBox.shrink();
  final uid=FirebaseAuth.instance.currentUser?.uid; if(uid==null)return const SizedBox.shrink();
  final ref=FirebaseFirestore.instance.collection('waitlists').doc(professor.id).collection('members').doc(uid);
  return GlassCard(child:StreamBuilder<DocumentSnapshot<Map<String,dynamic>>>(stream:ref.snapshots(),builder:(context,s){if(s.hasError)return const Text('Waiting list requires the V7 Firestore rules.');if(!s.hasData)return const LinearProgressIndicator();final joined=s.data!.exists;return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Text(joined?'Availability alert enabled':'Join the availability waiting list',style:Theme.of(context).textTheme.titleMedium),const Text('Receive an in-app alert when a reserved time is released. This is not a guaranteed reservation; server automation must be deployed.'),TextButton(onPressed:()async{try{if(joined){await ref.delete();}else{await ref.set({'studentId':uid,'joinedAt':FieldValue.serverTimestamp()});}}catch(_){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not update waiting list.')));}},child:Text(joined?'Leave waiting list':'Join waiting list'))]);}));
 }
}
