import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import '../../services/app_state.dart';

class ChatPage extends StatefulWidget {
  final String patientEmail;
  final bool asDoctor;

  const ChatPage({
    super.key,
    required this.patientEmail,
    required this.asDoctor,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final patient = AppState.instance.patientByEmail(widget.patientEmail);
      if (patient != null) {
        AppState.instance.markChatRead(patient, asDoctor: widget.asDoctor);
      }
      _scrollToBottom();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  void _send(PatientUser patient) {
    if (_controller.text.trim().isEmpty) return;
    AppState.instance.sendMessage(
      patient: patient,
      fromDoctor: widget.asDoctor,
      text: _controller.text,
    );
    _controller.clear();
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final patient = state.patientByEmail(widget.patientEmail);

        if (patient == null) {
          return Scaffold(
            appBar: AppBar(title: Text(state.tr('المحادثة', 'Chat'))),
            body: Center(
              child: Text(
                state.tr('لم يتم العثور على المريض', 'Patient not found'),
                style: const TextStyle(fontSize: 20),
              ),
            ),
          );
        }

        final messages = patient.chatMessages;
        final title = widget.asDoctor
            ? patient.fullName
            : (patient.doctorName.isEmpty
                  ? state.tr('الطبيب المعالج', 'Treating Doctor')
                  : patient.doctorName);

        return Scaffold(
          appBar: AppBar(
            title: Column(
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  widget.asDoctor
                      ? patient.patientCode
                      : state.tr(
                          'متاح للمتابعة والاستفسار',
                          'Available for follow-up',
                        ),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: messages.isEmpty
                      ? _emptyState(state)
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                          itemCount: messages.length,
                          itemBuilder: (context, index) {
                            final message = messages[index];
                            final showDate =
                                index == 0 ||
                                !_sameDay(
                                  messages[index - 1].sentAt,
                                  message.sentAt,
                                );
                            return Column(
                              children: [
                                if (showDate)
                                  _dateDivider(state, message.sentAt),
                                _messageBubble(state, message),
                              ],
                            );
                          },
                        ),
                ),
                _composer(state, patient),
              ],
            ),
          ),
        );
      },
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Widget _dateDivider(AppState state, DateTime date) {
    final now = DateTime.now();
    String label;
    if (_sameDay(now, date)) {
      label = state.tr('اليوم', 'Today');
    } else if (_sameDay(now.subtract(const Duration(days: 1)), date)) {
      label = state.tr('أمس', 'Yesterday');
    } else {
      label = intl.DateFormat('yyyy/MM/dd').format(date);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Text(
        label,
        style: const TextStyle(fontSize: 13, color: Colors.grey),
      ),
    );
  }

  Widget _messageBubble(AppState state, ChatMessage message) {
    final fromMe = message.isFromDoctor == widget.asDoctor;
    final bubbleColor = fromMe
        ? const Color(0xFF159A9C)
        : Theme.of(context).cardColor;
    final textColor = fromMe
        ? Colors.white
        : (Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : const Color(0xFF123B66));
    final timeStr = intl.DateFormat('hh:mm a').format(message.sentAt);

    return Align(
      alignment: fromMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 310),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(fromMe ? 18 : 4),
            bottomRight: Radius.circular(fromMe ? 4 : 18),
          ),
          border: fromMe
              ? null
              : Border.all(color: const Color(0xFF159A9C).withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: fromMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            if (!fromMe)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  message.senderName,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF159A9C),
                  ),
                ),
              ),
            Text(
              message.text,
              style: TextStyle(fontSize: 17, height: 1.4, color: textColor),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  timeStr,
                  style: TextStyle(
                    fontSize: 11,
                    color: fromMe ? Colors.white70 : Colors.grey,
                  ),
                ),
                if (fromMe) ...[
                  const SizedBox(width: 5),
                  Icon(
                    message.isFromDoctor
                        ? (message.readByPatient ? Icons.done_all : Icons.done)
                        : (message.readByDoctor ? Icons.done_all : Icons.done),
                    size: 14,
                    color: Colors.white70,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(AppState state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.forum_outlined,
              size: 90,
              color: const Color(0xFF159A9C).withOpacity(0.35),
            ),
            const SizedBox(height: 20),
            Text(
              widget.asDoctor
                  ? state.tr(
                      'ابدأ المحادثة مع المريض لمتابعة حالته',
                      'Start the conversation with your patient',
                    )
                  : state.tr(
                      'تواصل مع طبيبك حول تمارينك وحالتك',
                      'Chat with your doctor about exercises and progress',
                    ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.grey,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _composer(AppState state, PatientUser patient) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(patient),
              style: const TextStyle(fontSize: 18),
              decoration: InputDecoration(
                hintText: state.tr('اكتب رسالتك...', 'Type your message...'),
                hintStyle: const TextStyle(fontSize: 17),
                filled: true,
                fillColor: const Color(0xFF159A9C).withOpacity(0.06),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 25,
            backgroundColor: const Color(0xFF159A9C),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white, size: 23),
              onPressed: () => _send(patient),
              tooltip: state.tr('إرسال', 'Send'),
            ),
          ),
        ],
      ),
    );
  }
}
