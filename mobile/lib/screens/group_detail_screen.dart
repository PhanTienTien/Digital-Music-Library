import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../api/groups_api.dart';
import '../models/event.dart';
import '../models/group.dart';
import '../providers/auth_provider.dart';

class GroupDetailScreen extends StatefulWidget {
  const GroupDetailScreen({super.key});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  Group? _group;
  List<GroupMember> _members = [];
  List<MusicEvent> _events = [];
  bool _isLoading = true;
  int? _groupId;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_groupId == null) {
      _groupId = ModalRoute.of(context)!.settings.arguments as int;
      _load(_groupId!);
    }
  }

  Future<void> _load(int groupId) async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        groupsApi.getGroup(groupId),
        groupsApi.listMembers(groupId),
        groupsApi.listEvents(groupId),
      ]);
      if (mounted) {
        setState(() {
          _group = results[0] as Group;
          _members = results[1] as List<GroupMember>;
          _events = results[2] as List<MusicEvent>;
          _isLoading = false;
        });
      }
    } on Exception catch (e) {
      if (!mounted) return;
      if (e.toString().contains('401')) {
        context.read<AuthProvider>().logout();
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể tải thông tin nhóm.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_group == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Không tìm thấy nhóm.')),
      );
    }

    final group = _group!;
    final canManage = group.isGroupAdmin ||
        (context.read<AuthProvider>().user?.isAdmin ?? false);

    return Scaffold(
      appBar: AppBar(
        title: Text(group.name),
        bottom: TabBar(
          controller: _tabCtrl,
          tabs: const [
            Tab(text: 'Sự kiện'),
            Tab(text: 'Thành viên'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Invite code banner (visible to group admins + system admins)
          if (canManage)
            Material(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: InkWell(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: group.inviteCode));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã sao chép mã mời')),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      Icon(Icons.vpn_key_outlined,
                          size: 18,
                          color: Theme.of(context).colorScheme.onPrimaryContainer),
                      const SizedBox(width: 8),
                      Text(
                        'Mã mời: ${group.inviteCode}',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const Spacer(),
                      Icon(Icons.copy,
                          size: 16,
                          color: Theme.of(context).colorScheme.onPrimaryContainer),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _EventsTab(
                  events: _events,
                  groupId: group.id,
                  onRefresh: () => _load(group.id),
                ),
                _MembersTab(members: _members),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EventsTab extends StatelessWidget {
  final List<MusicEvent> events;
  final int groupId;
  final VoidCallback onRefresh;

  const _EventsTab({
    required this.events,
    required this.groupId,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async => onRefresh(),
        child: ListView(
          children: const [
            Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: Text(
                  'Chưa có sự kiện nào.',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: ListView.separated(
        itemCount: events.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final ev = events[i];
          return ListTile(
            leading: const Icon(Icons.event_note_outlined),
            title: Text(ev.name,
                style: const TextStyle(fontWeight: FontWeight.w500)),
            subtitle: ev.eventDate != null
                ? Text(_formatDate(ev.eventDate!))
                : null,
            trailing: Text(
              '${ev.songs.length} bài',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            onTap: () => Navigator.pushNamed(
              context,
              '/events/detail',
              arguments: {'groupId': groupId, 'eventId': ev.id},
            ),
          );
        },
      ),
    );
  }

  String _formatDate(String iso) {
    final parts = iso.split('-');
    if (parts.length == 3) return '${parts[2]}/${parts[1]}/${parts[0]}';
    return iso;
  }
}

class _MembersTab extends StatelessWidget {
  final List<GroupMember> members;
  const _MembersTab({required this.members});

  @override
  Widget build(BuildContext context) {
    if (members.isEmpty) {
      return const Center(child: Text('Chưa có thành viên.'));
    }
    return ListView.separated(
      itemCount: members.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final m = members[i];
        return ListTile(
          leading: CircleAvatar(
            child: Text(
              m.displayName.isNotEmpty ? m.displayName[0].toUpperCase() : '?',
            ),
          ),
          title: Text(m.displayName),
          subtitle: m.email != null ? Text(m.email!) : null,
          trailing: m.isAdmin
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Ca trưởng',
                    style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }
}
