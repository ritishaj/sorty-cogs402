import 'package:flutter/material.dart';
import 'package:sorty/data/clear_out.dart' show shortDate, shortTime;
import 'package:sorty/screens/public_profile.dart';
import 'package:sorty/services/chat_service.dart';
import 'package:sorty/services/profile_service.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';

String _when(DateTime? t) {
  if (t == null) return '';
  final now = DateTime.now();
  final today = t.year == now.year && t.month == now.month && t.day == now.day;
  return today ? shortTime(t) : shortDate(t);
}

/// The Messages button for a page header, with a count of unread chats.
/// Opens the inbox.
class MessagesButton extends StatefulWidget {
  const MessagesButton({super.key, required this.me, this.chats = const ChatService(), this.profiles = const ProfileService()});
  final String me;
  final ChatService chats;
  final ProfileService profiles;

  @override
  State<MessagesButton> createState() => _MessagesButtonState();
}

class _MessagesButtonState extends State<MessagesButton> {
  late final Stream<List<Chat>> _chats = widget.chats.chats(widget.me);

  void _open() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => InboxScreen(me: widget.me, chats: widget.chats, profiles: widget.profiles)),
      );

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Chat>>(
      stream: _chats,
      builder: (context, snap) {
        final unread = (snap.data ?? const <Chat>[]).where((c) => c.unreadFor(widget.me)).length;
        // Its own node, so it doesn't merge into the page header.
        return Semantics(
          container: true,
          button: true,
          label: unread == 0 ? 'Messages' : 'Messages, $unread unread',
          onTap: _open,
          excludeSemantics: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _open,
            child: Stack(clipBehavior: Clip.none, children: [
              const IconBadge(Icons.chat_bubble_outline_rounded, size: 48),
              if (unread > 0)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(color: Figma.orangeText, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white, width: 2)),
                    child: Text('$unread', textAlign: TextAlign.center, style: Figma.body(11, color: Colors.white, weight: FontWeight.w700)),
                  ),
                ),
            ]),
          ),
        );
      },
    );
  }
}

/// Your conversations, newest first.
class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key, required this.me, this.chats = const ChatService(), this.profiles = const ProfileService()});
  final String me;
  final ChatService chats;
  final ProfileService profiles;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Figma.page,
      appBar: pageAppBar(),
      body: StreamBuilder<List<Chat>>(
        stream: chats.chats(me),
        builder: (context, snap) {
          final list = snap.data ?? const <Chat>[];
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              const PageHeader('Messages', subtitle: 'About items up for grabs', icon: Icons.chat_bubble_outline_rounded),
              if (snap.connectionState == ConnectionState.waiting && list.isEmpty)
                const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator(color: Figma.lavenderDark)))
              else if (list.isEmpty)
                Text('No messages yet. Message someone from their post in Up for grabs.', style: Figma.body(15), textAlign: TextAlign.center),
              for (final c in list) _ChatRow(chat: c, me: me, chats: chats, profiles: profiles),
            ],
          );
        },
      ),
    );
  }
}

class _ChatRow extends StatelessWidget {
  const _ChatRow({required this.chat, required this.me, required this.chats, required this.profiles});
  final Chat chat;
  final String me;
  final ChatService chats;
  final ProfileService profiles;

  @override
  Widget build(BuildContext context) {
    final other = chat.other(me);
    final unread = chat.unreadFor(me);
    return FutureBuilder<PublicProfile?>(
      future: profiles.get(other),
      builder: (context, snap) {
        final name = snap.data?.name ?? PublicProfile.anonymous;
        final preview = chat.blockedByMe(me)
            ? 'You blocked them'
            : '${chat.lastFrom == me ? 'You: ' : ''}${chat.lastText ?? ''}';
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Semantics(
            button: true,
            label: '$name${unread ? ', new message' : ''}. ${chat.itemTitle ?? ''}. $preview',
            onTap: () => _open(context),
            excludeSemantics: true,
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _open(context),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: Figma.outline)),
                  child: Row(children: [
                    PersonAvatar(profile: snap.data, size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(
                            child: Text(name, style: Figma.body(16, color: Figma.ink, weight: unread ? FontWeight.w700 : FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                          Text(_when(chat.lastAt), style: Figma.body(12, color: Figma.muted)),
                        ]),
                        if (chat.itemTitle != null)
                          Text(chat.itemTitle!, style: Figma.body(12, color: Figma.lavenderDark, weight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text(preview, style: Figma.body(14, color: unread ? Figma.ink : Figma.inkSoft), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ]),
                    ),
                    if (unread) ...[
                      const SizedBox(width: 8),
                      Container(width: 10, height: 10, decoration: const BoxDecoration(color: Figma.lavenderDark, shape: BoxShape.circle)),
                    ],
                  ]),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _open(BuildContext context) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ChatScreen(me: me, other: chat.other(me), chats: chats, profiles: profiles)),
      );
}

/// One conversation, with block and report in the menu.
class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.me,
    required this.other,
    this.itemId,
    this.itemTitle,
    this.chats = const ChatService(),
    this.profiles = const ProfileService(),
  });
  final String me;
  final String other;

  /// The item this is about, if started from a post.
  final String? itemId;
  final String? itemTitle;
  final ChatService chats;
  final ProfileService profiles;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final String _id = ChatService.chatId(widget.me, widget.other);
  late final Stream<Chat?> _chat = widget.chats.chat(_id);
  late final Stream<List<ChatMessage>> _messages = widget.chats.messages(_id);
  late final Future<PublicProfile?> _profile = widget.profiles.get(widget.other);
  final _text = TextEditingController();
  bool _sending = false;
  DateTime? _lastMarked;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    final ok = await widget.chats.send(me: widget.me, to: widget.other, text: text, itemId: widget.itemId, itemTitle: widget.itemTitle);
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok) {
      _text.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Couldn’t send. Check your connection.')));
    }
  }

  void _markRead(Chat? chat) {
    if (chat == null || !chat.unreadFor(widget.me) || chat.lastAt == _lastMarked) return;
    _lastMarked = chat.lastAt;
    widget.chats.markRead(_id, widget.me);
  }

  Future<void> _block(bool block) async {
    if (block) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Block them?', style: Figma.heading(22)),
          content: Text('Neither of you can send messages, and you won’t see their posts in Up for grabs. They aren’t told. You can unblock later.',
              style: Figma.body(15, color: Figma.ink)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancel', style: Figma.body(15, color: Figma.ink))),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(backgroundColor: Figma.ink),
              child: Text('Block', style: Figma.body(15, color: Colors.white, weight: FontWeight.w600)),
            ),
          ],
        ),
      );
      if (yes != true || !mounted) return;
    }
    final ok = block ? await widget.chats.block(_id, widget.me) : await widget.chats.unblock(_id, widget.me);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(!ok ? 'Couldn’t save. Check your connection.' : block ? 'Blocked.' : 'Unblocked.'),
    ));
  }

  Future<void> _report(bool alreadyBlocked) async {
    final report = await showModalBottomSheet<({String reason, String note, bool block})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => ReportSheet(offerBlock: !alreadyBlocked),
    );
    if (report == null || !mounted) return;
    final ok = await widget.chats.report(me: widget.me, about: widget.other, chatId: _id, reason: report.reason, note: report.note);
    if (ok && report.block) await widget.chats.block(_id, widget.me);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? 'Thanks for telling us. A reviewer will look at this conversation.' : 'Couldn’t send the report. Check your connection.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PublicProfile?>(
      future: _profile,
      builder: (context, profileSnap) {
        final name = profileSnap.data?.name ?? PublicProfile.anonymous;
        return StreamBuilder<Chat?>(
          stream: _chat,
          builder: (context, chatSnap) {
            final chat = chatSnap.data;
            _markRead(chat);
            final blockedByMe = chat?.blockedByMe(widget.me) ?? false;
            final blocked = chat?.blocked ?? false;
            final about = chat?.itemTitle ?? widget.itemTitle;
            return Scaffold(
              backgroundColor: Figma.page,
              appBar: AppBar(
                backgroundColor: Figma.page,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                foregroundColor: Figma.ink,
                titleSpacing: 0,
                title: Row(children: [
                  PersonAvatar(profile: profileSnap.data, size: 36),
                  const SizedBox(width: 10),
                  Expanded(child: Text(name, style: Figma.body(17, color: Figma.ink, weight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis)),
                ]),
                actions: [
                  PopupMenuButton<String>(
                    tooltip: 'More options',
                    icon: const Icon(Icons.more_vert_rounded),
                    color: Colors.white,
                    onSelected: (v) => switch (v) {
                      'report' => _report(blockedByMe),
                      'block' => _block(true),
                      _ => _block(false),
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'report', child: Text('Report')),
                      PopupMenuItem(value: blockedByMe ? 'unblock' : 'block', child: Text(blockedByMe ? 'Unblock' : 'Block')),
                    ],
                  ),
                ],
              ),
              body: Column(children: [
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Figma.lilac, borderRadius: BorderRadius.circular(14)),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Icon(Icons.shield_outlined, size: 20, color: Figma.lavenderDark),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${about == null ? '' : 'About: $about. '}Hand things over at a hub. Don’t share your address or phone number. '
                        'Use the menu to report or block.',
                        style: Figma.body(13, color: Figma.ink),
                      ),
                    ),
                  ]),
                ),
                Expanded(
                  child: StreamBuilder<List<ChatMessage>>(
                    stream: _messages,
                    builder: (context, snap) {
                      final messages = snap.data ?? const <ChatMessage>[];
                      if (messages.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text('Say hello, and ask what you’d like to know about the item.', style: Figma.body(15), textAlign: TextAlign.center),
                          ),
                        );
                      }
                      return ListView.builder(
                        reverse: true,
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        itemCount: messages.length,
                        itemBuilder: (_, i) => _bubble(messages[i], name),
                      );
                    },
                  ),
                ),
                SafeArea(
                  top: false,
                  child: blocked
                      ? Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                          color: Colors.white,
                          child: Row(children: [
                            Expanded(
                              child: Text(
                                blockedByMe ? 'You blocked them, so neither of you can send messages.' : 'You can’t reply to this conversation.',
                                style: Figma.body(14, color: Figma.ink),
                              ),
                            ),
                            if (blockedByMe)
                              TextButton(
                                onPressed: () => _block(false),
                                child: Text('Unblock', style: Figma.body(14, color: Figma.lavenderDark, weight: FontWeight.w700)),
                              ),
                          ]),
                        )
                      : Container(
                          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                          color: Colors.white,
                          child: Row(children: [
                            Expanded(
                              child: TextField(
                                controller: _text,
                                minLines: 1,
                                maxLines: 4,
                                maxLength: ChatService.maxLength,
                                textCapitalization: TextCapitalization.sentences,
                                decoration: softInput('Message').copyWith(counterText: ''),
                                onSubmitted: (_) => _send(),
                              ),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              tooltip: 'Send',
                              onPressed: _sending ? null : _send,
                              icon: const Icon(Icons.send_rounded, color: Figma.lavenderDark),
                            ),
                          ]),
                        ),
                ),
              ]),
            );
          },
        );
      },
    );
  }

  Widget _bubble(ChatMessage m, String otherName) {
    final mine = m.from == widget.me;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Semantics(
        label: '${mine ? 'You' : otherName}: ${m.text}${m.at == null ? '' : ', ${_when(m.at)}'}',
        excludeSemantics: true,
        child: Container(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
          decoration: BoxDecoration(
            color: mine ? Figma.lavenderDark : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(mine ? 18 : 4),
              bottomRight: Radius.circular(mine ? 4 : 18),
            ),
            border: mine ? null : Border.all(color: Figma.outline),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(m.text, style: Figma.body(15, color: mine ? Colors.white : Figma.ink)),
            if (m.at != null) Text(_when(m.at), style: Figma.body(11, color: mine ? Colors.white : Figma.muted)),
          ]),
        ),
      ),
    );
  }
}

/// What's wrong, an optional note, and whether to block too.
class ReportSheet extends StatefulWidget {
  const ReportSheet({super.key, this.offerBlock = true});
  final bool offerBlock;
  @override
  State<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<ReportSheet> {
  String? _reason;
  late bool _block = widget.offerBlock;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('Report this conversation', style: Figma.heading(24)),
            const SizedBox(height: 4),
            Text('A reviewer reads the conversation. They aren’t told who reported them.', style: Figma.body(14)),
            const SizedBox(height: 8),
            RadioGroup<String>(
              groupValue: _reason,
              onChanged: (v) => setState(() => _reason = v),
              child: Column(children: [
                for (final r in reportReasons)
                  RadioListTile<String>(
                    value: r,
                    contentPadding: EdgeInsets.zero,
                    activeColor: Figma.lavenderDark,
                    title: Text(r, style: Figma.body(15, color: Figma.ink)),
                  ),
              ]),
            ),
            TextField(controller: _note, maxLength: 1000, maxLines: 3, minLines: 1, decoration: softInput('Anything else? (optional)')),
            if (widget.offerBlock)
              CheckboxListTile(
                value: _block,
                onChanged: (v) => setState(() => _block = v ?? false),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: Figma.lavenderDark,
                title: Text('Also block them', style: Figma.body(15, color: Figma.ink)),
              ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _reason == null ? null : () => Navigator.pop(context, (reason: _reason!, note: _note.text, block: _block && widget.offerBlock)),
              style: primaryButton(),
              child: Text('Send report', style: Figma.body(16, color: Colors.white, weight: FontWeight.w700)),
            ),
          ]),
        ),
      ),
    );
  }
}
