import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import '../../services/patient_api.dart';

class ContactClinicianPage extends StatefulWidget {
  const ContactClinicianPage({super.key});

  @override
  State<ContactClinicianPage> createState() => _ContactClinicianPageState();
}

class _ContactClinicianPageState extends State<ContactClinicianPage> {
  final _message = TextEditingController();
  String _kind = 'طلب تواصل';
  bool _sending = false;
  bool _sent = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final state = AppState.instance;
    final patient = state.activeUser;
    if (patient == null || _message.text.trim().length < 3) return;
    setState(() => _sending = true);
    try {
      await PatientApi.instance.sendContactRequest(
        patientCode: patient.patientCode,
        kind: _kind,
        message: _message.text.trim(),
      );
      if (!mounted) return;
      setState(() => _sent = true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              '${state.tr('تعذر إرسال الطلب. تحقق من اتصال الإنترنت بالخادم.', 'Could not send the request. Check the server connection.')}\n$error')));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return Scaffold(
      appBar: AppBar(
          title:
              Text(state.tr('التواصل مع المعالج', 'Contact your clinician'))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFF123B66), Color(0xFF117F8C)],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft),
                borderRadius: BorderRadius.circular(20)),
            child: Row(children: [
              const Icon(Icons.support_agent_rounded,
                  size: 38, color: Colors.white),
              const SizedBox(width: 14),
              Expanded(
                  child: Text(
                      state.tr(
                          'أرسل طلبك إلى فريق التأهيل. سيظهر الطلب في بوابة المعالج لمتابعته.',
                          'Send a request to your rehabilitation team. It will appear in the therapist portal.'),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          height: 1.5,
                          fontWeight: FontWeight.w600)))
            ])),
        const SizedBox(height: 22),
        Text(state.tr('نوع الطلب', 'Request type'),
            style: const TextStyle(
                fontWeight: FontWeight.w800, color: Color(0xFF123B66))),
        const SizedBox(height: 9),
        DropdownButtonFormField<String>(
            value: _kind,
            decoration: InputDecoration(
                labelText: state.tr('اختر نوع التواصل', 'Choose request type')),
            items: [
              DropdownMenuItem(
                  value: 'طلب تواصل',
                  child: Text(state.tr('طلب تواصل', 'Contact request'))),
              DropdownMenuItem(
                  value: 'طلب موعد متابعة',
                  child: Text(state.tr(
                      'طلب موعد متابعة', 'Request a follow-up appointment'))),
              DropdownMenuItem(
                  value: 'استفسار عن الخطة',
                  child: Text(
                      state.tr('استفسار عن الخطة', 'Question about my plan')))
            ].toList(),
            onChanged: _sent
                ? null
                : (value) {
                    if (value != null) setState(() => _kind = value);
                  }),
        const SizedBox(height: 18),
        Text(state.tr('رسالتك', 'Your message'),
            style: const TextStyle(
                fontWeight: FontWeight.w800, color: Color(0xFF123B66))),
        const SizedBox(height: 9),
        TextField(
            controller: _message,
            enabled: !_sent,
            onChanged: (_) => setState(() {}),
            maxLines: 6,
            maxLength: 1000,
            decoration: InputDecoration(
                hintText: state.tr(
                    'اكتب باختصار ما تحتاج إلى إبلاغ المعالج به…',
                    'Briefly describe what you need to tell your clinician…'),
                alignLabelWithHint: true)),
        const SizedBox(height: 12),
        if (_sent)
          Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: const Color(0xFFEAF7F0),
                  borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                const Icon(Icons.check_circle, color: Color(0xFF25885C)),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(
                        state.tr('تم إرسال طلبك إلى بوابة المعالج.',
                            'Your request was sent to the therapist portal.'),
                        style: const TextStyle(
                            color: Color(0xFF206A4A),
                            fontWeight: FontWeight.w700)))
              ]))
        else
          FilledButton.icon(
              onPressed:
                  _sending || _message.text.trim().length < 3 ? null : _send,
              icon: _sending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.send_rounded),
              label: Text(_sending
                  ? state.tr('جارٍ الإرسال…', 'Sending…')
                  : state.tr('إرسال الطلب', 'Send request'))),
        const SizedBox(height: 14),
        Text(
            state.tr(
                'هذا الطلب للتنسيق والمتابعة، ولا يُستخدم لطلب مساعدة طارئة.',
                'This channel is for coordination and follow-up, not emergencies.'),
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Colors.blueGrey.shade600, fontSize: 12, height: 1.45)),
      ]),
    );
  }
}
