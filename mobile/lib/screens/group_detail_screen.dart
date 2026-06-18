import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../api/groups_api.dart';
import '../api/songs_api.dart';
import '../models/event.dart';
import '../models/group.dart';
import '../models/song.dart';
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
  List<Song> _groupSongs = [];
  bool _isLoading = true;
  int? _groupId;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _tabCtrl.addListener(() => setState(() {}));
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
        groupsApi.listGroupSongs(groupId),
      ]);
      if (mounted) {
        setState(() {
          _group = results[0] as Group;
          _members = results[1] as List<GroupMember>;
          _events = results[2] as List<MusicEvent>;
          _groupSongs = results[3] as List<Song>;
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

  // ── Admin actions ──────────────────────────────────────────────────────────

  Future<void> _renameGroup() async {
    final ctrl = TextEditingController(text: _group!.name);
    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Đổi tên nhóm'),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Tên nhóm',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Lưu'),
            ),
          ],
        ),
      );
      if (ok == true && ctrl.text.trim().isNotEmpty && mounted) {
        try {
          final updated = await groupsApi.updateGroup(_groupId!, ctrl.text.trim());
          setState(() => _group = updated);
        } on Exception {
          if (mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Đổi tên thất bại.')));
          }
        }
      }
    } finally {
      ctrl.dispose();
    }
  }

  Future<void> _regenerateCode() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đặt lại mã mời'),
        content: const Text('Mã mời cũ sẽ không còn dùng được. Tiếp tục?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Đặt lại'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      try {
        final updated = await groupsApi.regenerateInviteCode(_groupId!);
        setState(() => _group = updated);
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Mã mời mới đã tạo.')));
        }
      } on Exception {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Đặt lại mã thất bại.')));
        }
      }
    }
  }

  Future<void> _deleteGroup() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa nhóm'),
        content: Text('Xóa nhóm "${_group!.name}"? Không thể hoàn tác.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      try {
        await groupsApi.deleteGroup(_groupId!);
        if (mounted) Navigator.pop(context);
      } on Exception {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Xóa nhóm thất bại.')));
        }
      }
    }
  }

  // ── Event actions ──────────────────────────────────────────────────────────

  Future<void> _showCreateEventDialog() async {
    final nameCtrl = TextEditingController();
    final dateCtrl = TextEditingController();
    try {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tạo sự kiện'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Tên sự kiện *',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: dateCtrl,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Ngày (tùy chọn)',
                hintText: 'Chọn ngày',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
              onTap: () async {
                final d = await showDatePicker(
                  context: ctx,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2024),
                  lastDate: DateTime(2030),
                );
                if (d != null) {
                  dateCtrl.text =
                      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Tạo'),
          ),
        ],
      ),
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty && mounted) {
      try {
        final event = await groupsApi.createEvent(
          _groupId!,
          nameCtrl.text.trim(),
          dateCtrl.text.isEmpty ? null : dateCtrl.text,
        );
        setState(() => _events = [event, ..._events]);
      } on Exception {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Tạo sự kiện thất bại.')));
        }
      }
    }
    } finally {
      nameCtrl.dispose();
      dateCtrl.dispose();
    }
  }

  Future<void> _deleteEvent(MusicEvent ev) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa sự kiện'),
        content: Text('Xóa "${ev.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      try {
        await groupsApi.deleteEvent(_groupId!, ev.id);
        setState(() => _events = _events.where((e) => e.id != ev.id).toList());
      } on Exception {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Xóa sự kiện thất bại.')));
        }
      }
    }
  }

  // ── Song actions ───────────────────────────────────────────────────────────

  Future<void> _showAddSongDialog() async {
    final searchCtrl = TextEditingController();
    try {
    List<Song> results = [];
    bool searching = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Thêm bài nhạc vào nhóm'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: searchCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Tìm bài hát...',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        onSubmitted: (_) async {
                          setLocal(() => searching = true);
                          try {
                            final page = await songsApi.getSongs(q: searchCtrl.text.trim());
                            setLocal(() { results = page.content; searching = false; });
                          } on Exception {
                            setLocal(() => searching = false);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: () async {
                        setLocal(() => searching = true);
                        try {
                          final page = await songsApi.getSongs(q: searchCtrl.text.trim());
                          setLocal(() { results = page.content; searching = false; });
                        } on Exception {
                          setLocal(() => searching = false);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (searching)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  )
                else if (results.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('Nhập tên bài hát và nhấn tìm kiếm.',
                        style: TextStyle(color: Colors.grey)),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 280),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: results.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final s = results[i];
                        final alreadyAdded =
                            _groupSongs.any((gs) => gs.id == s.id);
                        return ListTile(
                          dense: true,
                          title: Text(s.title,
                              style: const TextStyle(fontSize: 14)),
                          subtitle: s.composer != null
                              ? Text(s.composer!, style: const TextStyle(fontSize: 12))
                              : null,
                          trailing: alreadyAdded
                              ? const Icon(Icons.check, color: Colors.green, size: 18)
                              : const Icon(Icons.add, size: 18),
                          onTap: alreadyAdded
                              ? null
                              : () async {
                                  Navigator.pop(ctx);
                                  try {
                                    await groupsApi.addSongToGroup(_groupId!, s.id);
                                    setState(() => _groupSongs = [..._groupSongs, s]);
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('"${s.title}" đã thêm vào nhóm.')),
                                      );
                                    }
                                  } on Exception catch (e) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            e.toString().contains('đã có')
                                                ? 'Bài hát đã có trong nhóm.'
                                                : 'Thêm bài thất bại.',
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Đóng')),
          ],
        ),
      ),
    );
    } finally {
      searchCtrl.dispose();
    }
  }

  Future<void> _removeSongFromGroup(Song song) async {
    try {
      await groupsApi.removeSongFromGroup(_groupId!, song.id);
      setState(() => _groupSongs = _groupSongs.where((s) => s.id != song.id).toList());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"${song.title}" đã xóa khỏi nhóm.')),
        );
      }
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Xóa bài thất bại.')));
      }
    }
  }

  // ── Member actions ─────────────────────────────────────────────────────────

  Future<void> _removeMember(GroupMember m) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa thành viên'),
        content: Text('Xóa ${m.displayName} khỏi nhóm?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      try {
        await groupsApi.removeMember(_groupId!, m.userId);
        setState(() => _members = _members.where((x) => x.userId != m.userId).toList());
      } on Exception catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(e.toString().contains('cuối cùng')
                ? 'Không thể xóa admin cuối cùng.'
                : 'Xóa thành viên thất bại.'),
          ));
        }
      }
    }
  }

  Future<void> _promoteMember(GroupMember m) async {
    try {
      await groupsApi.promoteMember(_groupId!, m.userId);
      setState(() {
        _members = _members.map((x) {
          if (x.userId == m.userId) {
            return GroupMember(
              userId: x.userId,
              fullName: x.fullName,
              email: x.email,
              username: x.username,
              groupRole: 'ADMIN',
              joinedAt: x.joinedAt,
            );
          }
          return x;
        }).toList();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${m.displayName} đã trở thành Ca trưởng.')),
        );
      }
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Thao tác thất bại.')));
      }
    }
  }

  // ── FAB per tab ───────────────────────────────────────────────────────────

  Widget? _buildFab(bool canManage) {
    if (!canManage) return null;
    switch (_tabCtrl.index) {
      case 0:
        return FloatingActionButton(
          onPressed: _showCreateEventDialog,
          tooltip: 'Tạo sự kiện',
          child: const Icon(Icons.event_note),
        );
      case 1:
        return FloatingActionButton(
          onPressed: _showAddSongDialog,
          tooltip: 'Thêm bài nhạc',
          child: const Icon(Icons.add),
        );
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_group == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Không tìm thấy nhóm.')));
    }

    final group = _group!;
    final auth = context.read<AuthProvider>();
    final canManage = group.isGroupAdmin || (auth.user?.isAdmin ?? false);
    final currentUserId = auth.user?.id;

    return Scaffold(
      appBar: AppBar(
        title: Text(group.name),
        actions: [
          if (canManage)
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'rename') _renameGroup();
                if (v == 'regen') _regenerateCode();
                if (v == 'delete') _deleteGroup();
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'rename', child: Text('Đổi tên nhóm')),
                const PopupMenuItem(value: 'regen', child: Text('Đặt lại mã mời')),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: 'delete',
                  child: Text('Xóa nhóm',
                      style: TextStyle(color: Colors.red.shade700)),
                ),
              ],
            ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          tabs: const [
            Tab(text: 'Sự kiện'),
            Tab(text: 'Bài nhạc'),
            Tab(text: 'Thành viên'),
          ],
        ),
      ),
      floatingActionButton: _buildFab(canManage),
      body: Column(
        children: [
          // Invite code banner — tap to copy
          Material(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: InkWell(
              onTap: () {
                Clipboard.setData(ClipboardData(text: group.inviteCode));
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Đã sao chép mã mời')));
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
                  canManage: canManage,
                  onRefresh: () => _load(group.id),
                  onDelete: _deleteEvent,
                ),
                _GroupSongsTab(
                  songs: _groupSongs,
                  canManage: canManage,
                  onRemove: _removeSongFromGroup,
                ),
                _MembersTab(
                  members: _members,
                  canManage: canManage,
                  currentUserId: currentUserId,
                  onRemove: _removeMember,
                  onPromote: _promoteMember,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Events tab ─────────────────────────────────────────────────────────────────

class _EventsTab extends StatelessWidget {
  final List<MusicEvent> events;
  final int groupId;
  final bool canManage;
  final VoidCallback onRefresh;
  final Future<void> Function(MusicEvent) onDelete;

  const _EventsTab({
    required this.events,
    required this.groupId,
    required this.canManage,
    required this.onRefresh,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: events.isEmpty
          ? ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      canManage
                          ? 'Chưa có sự kiện nào.\nNhấn + để tạo sự kiện mới.'
                          : 'Chưa có sự kiện nào.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
              ],
            )
          : ListView.separated(
              itemCount: events.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final ev = events[i];
                return ListTile(
                  leading: const Icon(Icons.event_note_outlined),
                  title: Text(ev.name,
                      style: const TextStyle(fontWeight: FontWeight.w500)),
                  subtitle: ev.eventDate != null ? Text(_formatDate(ev.eventDate!)) : null,
                  trailing: canManage
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('${ev.songs.length} bài',
                                style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            IconButton(
                              icon: Icon(Icons.delete_outline,
                                  size: 20, color: Colors.red.shade300),
                              tooltip: 'Xóa sự kiện',
                              onPressed: () => onDelete(ev),
                            ),
                          ],
                        )
                      : Text('${ev.songs.length} bài',
                          style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  onTap: () => Navigator.pushNamed(
                    context,
                    '/events/detail',
                    arguments: {
                      'groupId': groupId,
                      'eventId': ev.id,
                      'canManage': canManage,
                    },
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

// ── Group songs tab ────────────────────────────────────────────────────────────

class _GroupSongsTab extends StatelessWidget {
  final List<Song> songs;
  final bool canManage;
  final Future<void> Function(Song) onRemove;

  const _GroupSongsTab({
    required this.songs,
    required this.canManage,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    if (songs.isEmpty) {
      return Center(
        child: Text(
          canManage
              ? 'Chưa có bài nhạc nào.\nNhấn + để thêm bài vào nhóm.'
              : 'Chưa có bài nhạc nào.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.grey),
        ),
      );
    }
    return ListView.separated(
      itemCount: songs.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final s = songs[i];
        return ListTile(
          leading: const CircleAvatar(child: Icon(Icons.music_note, size: 18)),
          title: Text(s.title,
              style: const TextStyle(fontWeight: FontWeight.w500)),
          subtitle: [
            if (s.composer != null) s.composer!,
            if (s.keySig != null) 'Tông ${s.keySig}',
            if (s.category != null) s.category!,
          ].isEmpty
              ? null
              : Text(
                  [
                    if (s.composer != null) s.composer!,
                    if (s.keySig != null) 'Tông ${s.keySig}',
                    if (s.category != null) s.category!,
                  ].join(' • '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
          trailing: canManage
              ? IconButton(
                  icon: Icon(Icons.remove_circle_outline,
                      size: 20, color: Colors.red.shade300),
                  tooltip: 'Xóa khỏi nhóm',
                  onPressed: () => onRemove(s),
                )
              : null,
          onTap: () => Navigator.pushNamed(context, '/songs/detail', arguments: s.id),
        );
      },
    );
  }
}

// ── Members tab ────────────────────────────────────────────────────────────────

class _MembersTab extends StatelessWidget {
  final List<GroupMember> members;
  final bool canManage;
  final int? currentUserId;
  final Future<void> Function(GroupMember) onRemove;
  final Future<void> Function(GroupMember) onPromote;

  const _MembersTab({
    required this.members,
    required this.canManage,
    required this.currentUserId,
    required this.onRemove,
    required this.onPromote,
  });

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
        final isSelf = m.userId == currentUserId;

        Widget trailing;
        if (m.isAdmin) {
          trailing = _RoleBadge('Ca trưởng', isAdmin: true);
        } else if (canManage && !isSelf) {
          trailing = PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'promote') onPromote(m);
              if (v == 'remove') onRemove(m);
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                  value: 'promote', child: Text('Đặt làm Ca trưởng')),
              PopupMenuItem(
                value: 'remove',
                child: Text('Xóa khỏi nhóm',
                    style: TextStyle(color: Colors.red.shade700)),
              ),
            ],
            child: const Icon(Icons.more_vert),
          );
        } else {
          trailing = _RoleBadge('Thành viên', isAdmin: false);
        }

        return ListTile(
          leading: CircleAvatar(
            child: Text(
              m.displayName.isNotEmpty ? m.displayName[0].toUpperCase() : '?',
            ),
          ),
          title: Text(m.displayName +
              (isSelf ? ' (bạn)' : '')),
          subtitle: m.email != null ? Text(m.email!) : null,
          trailing: trailing,
        );
      },
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final String label;
  final bool isAdmin;
  const _RoleBadge(this.label, {required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isAdmin ? cs.primaryContainer : cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: isAdmin ? cs.onPrimaryContainer : cs.onSurfaceVariant,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
