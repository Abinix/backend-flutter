import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../utils/colors.dart';
import '../widgets/task_card.dart';
import 'login_screen.dart';
import 'task_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final _search = TextEditingController();
  late AnimationController _fabAnim;

  @override
  void initState() {
    super.initState();
    _fabAnim = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().fetch();
      _fabAnim.forward();
    });
  }

  @override
  void dispose() { _fabAnim.dispose(); _search.dispose(); super.dispose(); }

  void _logout() async {
    final ok = await showDialog<bool>(context: context,
      builder: (_) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Yakin ingin keluar?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kDanger),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      context.read<TaskProvider>().reset();
      await context.read<AuthProvider>().logout();
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final tp   = context.watch<TaskProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Column(children: [
          const Text('Taskflow', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          Text('Halo, ${auth.name}!', style: const TextStyle(fontSize: 11, color: Colors.white70)),
        ]),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: _logout)],
      ),
      floatingActionButton: ScaleTransition(
        scale: _fabAnim,
        child: FloatingActionButton.extended(
          backgroundColor: kPrimary,
          onPressed: () async {
            final ok = await Navigator.push<bool>(context,
                MaterialPageRoute(builder: (_) => const TaskFormScreen()));
            if (ok == true && context.mounted) context.read<TaskProvider>().fetch();
          },
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text('Tambah', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<TaskProvider>().fetch(),
        color: kPrimary,
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Stat cards
                Row(children: [
                  _stat('Total', tp.total, kPrimary),
                  const SizedBox(width: 8),
                  _stat('Belum', tp.todoCount, kMuted),
                  const SizedBox(width: 8),
                  _stat('Proses', tp.inProgressCount, kWarning),
                  const SizedBox(width: 8),
                  _stat('Selesai', tp.doneCount, kSuccess),
                ]),
                const SizedBox(height: 14),
                // Search
                TextField(
                  controller: _search,
                  onChanged: (v) => context.read<TaskProvider>().setSearch(v),
                  decoration: InputDecoration(
                    hintText: 'Cari tugas...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _search.text.isNotEmpty
                        ? IconButton(icon: const Icon(Icons.clear),
                            onPressed: () { _search.clear(); context.read<TaskProvider>().setSearch(''); })
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                // Filter chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    _chip('Semua', 'all', tp.filterStatus),
                    _chip('Belum Mulai', 'todo', tp.filterStatus),
                    _chip('Dikerjakan', 'in-progress', tp.filterStatus),
                    _chip('Selesai', 'done', tp.filterStatus),
                  ]),
                ),
                const SizedBox(height: 8),
              ]),
            ),
          ),
          // States
          if (tp.status == TaskStatus.loading)
            const SliverToBoxAdapter(
              child: Center(child: Padding(
                padding: EdgeInsets.all(48),
                child: CircularProgressIndicator(color: kPrimary),
              )),
            )
          else if (tp.status == TaskStatus.error)
            SliverFillRemaining(
              child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.wifi_off, size: 64, color: kDanger),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(tp.error, textAlign: TextAlign.center,
                      style: const TextStyle(color: kMuted)),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(minimumSize: const Size(160, 44)),
                  onPressed: () => context.read<TaskProvider>().fetch(),
                  child: const Text('Coba Lagi'),
                ),
              ])),
            )
          else if (tp.tasks.isEmpty)
            SliverFillRemaining(
              child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.inbox_outlined, size: 72, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                const Text('Belum ada tugas', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('Tap tombol Tambah untuk mulai', style: TextStyle(color: kMuted)),
              ])),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) {
                    final t = tp.tasks[i];
                    return TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: Duration(milliseconds: 150 + i * 40),
                      curve: Curves.easeOut,
                      builder: (_, v, child) => Opacity(
                        opacity: v,
                        child: Transform.translate(offset: Offset(0, 16 * (1 - v)), child: child),
                      ),
                      child: TaskCard(
                        task: t,
                        onToggle: () => context.read<TaskProvider>().toggleStatus(t),
                        onEdit: () async {
                          final ok = await Navigator.push<bool>(context,
                              MaterialPageRoute(builder: (_) => TaskFormScreen(task: t)));
                          if (ok == true && context.mounted) context.read<TaskProvider>().fetch();
                        },
                        onDelete: () async {
                          final ok = await showDialog<bool>(context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Hapus Tugas'),
                              content: Text('Hapus "${t.title}"?'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: kDanger),
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Hapus'),
                                ),
                              ],
                            ),
                          );
                          if (ok == true && context.mounted) {
                            await context.read<TaskProvider>().delete(t.id);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Tugas dihapus'), backgroundColor: kSuccess));
                            }
                          }
                        },
                      ),
                    );
                  },
                  childCount: tp.tasks.length,
                ),
              ),
            ),
        ]),
      ),
    );
  }

  Widget _stat(String label, int val, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(children: [
          Text('$val', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: const TextStyle(fontSize: 11, color: kMuted)),
        ]),
      ),
    );
  }

  Widget _chip(String label, String val, String current) {
    final sel = current == val;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: () => context.read<TaskProvider>().setFilter(val),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: sel ? kPrimary : Colors.white,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: sel ? kPrimary : Colors.grey.shade300),
          ),
          child: Text(label, style: TextStyle(
            fontSize: 12,
            color: sel ? Colors.white : kMuted,
            fontWeight: sel ? FontWeight.bold : FontWeight.normal,
          )),
        ),
      ),
    );
  }
}
