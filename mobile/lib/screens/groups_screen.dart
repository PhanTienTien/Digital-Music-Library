import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api/groups_api.dart';
import '../models/group.dart';
import '../providers/auth_provider.dart';
import '../widgets/empty_state.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  List<Group> _groups = [];
  bool _isLoading = false;

  static const _palette = [
    Color(0xFF7986CB),
    Color(0xFF64B5F6),
    Color(0xFF4DB6AC),
    Color(0xFF81C784),
    Color(0xFFFFB74D),
    Color(0xFFE57373),
    Color(0xFFBA68C8),
    Color(0xFF4DD0E1),
  ];

  Color _groupColor(String name) {
    if (name.isEmpty) return _palette[0];
    return _palette[name.codeUnitAt(0) % _palette.length];
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final groups = await groupsApi.listMyGroups();
      if (mounted) setState(() => _groups = groups);
    } on Exception catch (e) {
      if (!mounted) return;
      if (e.toString().contains('401')) {
        context.read<AuthProvider>().logout();
        Navigator.pushReplacementNamed(context, '/login');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showActionSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.add_rounded,
                      color: Theme.of(context).colorScheme.onPrimaryContainer),
                ),
                title: const Text('Tạo nhóm mới',
                    style: TextStyle(fontWeight: FontWeight.w500)),
                subtitle: const Text('Bạn sẽ là ca trưởng của nhóm'),
                onTap: () { Navigator.pop(context); _showCreateDialog(); },
              ),
              const Divider(indent: 70),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.vpn_key_outlined,
                      color:
                          Theme.of(context).colorScheme.onSecondaryContainer),
                ),
                title: const Text('Tham gia bằng mã mời',
                    style: TextStyle(fontWeight: FontWeight.w500)),
                subtitle: const Text('Nhập mã mời do ca trưởng cung cấp'),
                onTap: () { Navigator.pop(context); _showJoinDialog(); },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void _showCreateDialog() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tạo nhóm mới'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Tên nhóm',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.group_outlined),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          FilledButton(
            onPressed: () async {
              final name = ctrl.text.trim();
              if (name.isEmpty) return;
              Navigator.pop(ctx);
              try {
                final group = await groupsApi.createGroup(name);
                setState(() => _groups = [group, ..._groups]);
              } on Exception {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tạo nhóm thất bại.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
            child: const Text('Tạo'),
          ),
        ],
      ),
    );
  }

  void _showJoinDialog() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tham gia nhóm'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'Mã mời',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.vpn_key_outlined),
            helperText: 'Ví dụ: A3B7X2',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          FilledButton(
            onPressed: () async {
              final code = ctrl.text.trim();
              if (code.isEmpty) return;
              Navigator.pop(ctx);
              try {
                final group = await groupsApi.joinGroup(code);
                setState(() => _groups = [group, ..._groups]);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Đã tham gia nhóm "${group.name}"'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              } on Exception {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Mã mời không hợp lệ.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
            child: const Text('Tham gia'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Nhóm')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showActionSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tạo / Tham gia'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: _groups.isEmpty
                  ? ListView(
                      children: const [
                        EmptyState(
                          icon: Icons.group_outlined,
                          title: 'Chưa có nhóm nào',
                          message:
                              'Tạo nhóm mới hoặc tham gia nhóm có sẵn bằng mã mời.',
                        ),
                      ],
                    )
                  : ListView.separated(
                      itemCount: _groups.length,
                      separatorBuilder: (context, index) => Divider(
                        height: 1,
                        indent: 72,
                        color: cs.outline.withAlpha(40),
                      ),
                      itemBuilder: (context, i) {
                        final g = _groups[i];
                        final color = _groupColor(g.name);
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 4),
                          leading: CircleAvatar(
                            radius: 22,
                            backgroundColor: color.withAlpha(40),
                            child: Text(
                              g.name.isNotEmpty ? g.name[0].toUpperCase() : 'G',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: color,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          title: Text(g.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            '${g.memberCount} thành viên',
                            style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurface.withAlpha(140)),
                          ),
                          trailing: g.myRole != null
                              ? _RoleBadge(g.myRole!)
                              : const Icon(Icons.chevron_right),
                          onTap: () => Navigator.pushNamed(
                            context,
                            '/groups/detail',
                            arguments: g.id,
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final String role;
  const _RoleBadge(this.role);

  @override
  Widget build(BuildContext context) {
    final isAdmin = role == 'ADMIN';
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isAdmin ? cs.primaryContainer : cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isAdmin ? 'Ca trưởng' : 'Thành viên',
        style: TextStyle(
          fontSize: 11,
          color: isAdmin ? cs.onPrimaryContainer : cs.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
