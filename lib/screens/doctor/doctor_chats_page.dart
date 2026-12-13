import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import '../../services/app_state.dart';
import '../chat/chat_page.dart';

class DoctorChatsPage extends StatelessWidget {
  const DoctorChatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final patients = List<PatientUser>.from(state.patients)
          ..sort((a, b) {
            final aTime = a.chatMessages.isEmpty
                ? DateTime.fromMillisecondsSinceEpoch(0)
                : a.chatMessages.last.sentAt;
            final bTime = b.chatMessages.isEmpty
                ? DateTime.fromMillisecondsSinceEpoch(0)
                : b.chatMessages.last.sentAt;
            return bTime.compareTo(aTime);
          });

        return Scaffold(
          appBar: AppBar(
            title: Text(
              state.tr('المحادثات', 'Messages'),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          body: SafeArea(
            child: patients.isEmpty
                ? Center(
                    child: Text(
                      state.tr(
                        'لا يوجد مرضى مسجلون بعد',
                        'No registered patients yet',
                      ),
                      style: const TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDFA),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFF159A9C).withOpacity(0.25),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.forum_outlined,
                              color: Color(0xFF159A9C),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                state.tr(
                                  'تواصل مع مرضاك لمتابعة الالتزام وتعديل الخطة.',
                                  'Chat with patients to follow adherence and adjust plans.',
                                ),
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      ...patients.map(
                        (patient) => _chatTile(context, state, patient),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _chatTile(BuildContext context, AppState state, PatientUser patient) {
    final unread = state.doctorUnreadMessages(patient);
    final hasMessages = patient.chatMessages.isNotEmpty;
    final last = hasMessages ? patient.chatMessages.last : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: unread > 0
              ? const Color(0xFF159A9C).withOpacity(0.5)
              : Colors.grey.shade200,
          width: unread > 0 ? 1.5 : 1,
        ),
      ),
      child: ListTile(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ChatPage(patientEmail: patient.email, asDoctor: true),
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: const Color(0xFF159A9C).withOpacity(0.12),
          child: Text(
            patient.fullName.isEmpty ? 'م' : patient.fullName.substring(0, 1),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF159A9C),
            ),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                patient.fullName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (last != null)
              Text(
                intl.DateFormat('hh:mm a').format(last.sentAt),
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  hasMessages
                      ? state.chatPreview(patient)
                      : state.tr('ابدأ المحادثة', 'Start a conversation'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: unread > 0 ? const Color(0xFF123B66) : Colors.grey,
                    fontWeight: unread > 0
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
              if (unread > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF159A9C),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$unread',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
