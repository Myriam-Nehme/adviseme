import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/firebase_repository.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/glass.dart';
import '../shell_screen.dart';

/// Alerts: confirmations, reminders and emergency-request updates (FR-12, FR-15).
class AlertsTab extends StatelessWidget {
  const AlertsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final now = state.clock();
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20 + tabLeftPadding(context), 16, 20, tabBottomPadding(context)),
        children: [
          Row(children: [
            Expanded(child: Text('Alerts', style: AppText.title.copyWith(color: dark ? Colors.white : AppColors.ink))),
            if (state.unreadCount > 0)
              TextButton(
                onPressed: state.markAllRead,
                child: const Text('Mark all read', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
          ]),
          const SizedBox(height: 14),
          if (state.repo is FirebaseRepository) StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:FirebaseFirestore.instance.collection('announcements').orderBy('createdAt',descending:true).limit(10).snapshots(),builder:(context,s){if(!s.hasData||s.data!.docs.isEmpty)return const SizedBox.shrink();return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[const SectionLabel('University announcements'),for(final d in s.data!.docs)Padding(padding:const EdgeInsets.only(bottom:8),child:GlassCard(child:ListTile(title:Text('${d.data()['title']??''}'),subtitle:Text('${d.data()['body']??''}'))))]);}),
          if (state.notifications.isEmpty)
            const InfoBanner(kind: BannerKind.info, message: 'You are all caught up.')
          else
            ...state.notifications.map((n) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GlassCard(
                    borderColor: n.read ? null : AppColors.primary.withAlpha(90),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      IconBox(n.icon, bg: n.color.withAlpha(30), fg: n.color, size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Expanded(child: Text(n.title, style: AppText.bodyStrong.copyWith(fontSize: 14.5))),
                            Text(fmtAgo(n.time, now), style: AppText.small),
                          ]),
                          const SizedBox(height: 3),
                          Text(n.body, style: AppText.small),
                        ]),
                      ),
                      if (!n.read) ...[
                        const SizedBox(width: 8),
                        Semantics(
                          label: 'Unread',
                          child: Container(
                            margin: const EdgeInsets.only(top: 6),
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(color: AppColors.dot, shape: BoxShape.circle),
                          ),
                        ),
                      ],
                    ]),
                  ),
                )),
        ],
      ),
    );
  }
}
