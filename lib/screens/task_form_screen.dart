import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../utils/colors.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? task;
  const TaskFormScreen({super.key, this.task});
  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> with SingleTickerProviderStateMixin {
  final _title = TextEditingController();
  final _desc  = TextEditingController();
  final _form  = GlobalKey<FormState>();
  String _priority = 'medium';
  String _status   = 'todo';
  DateTime? _due;
  bool _loading = false;
  late AnimationController _ac;
  late Animation<double> _fade;

  bool get isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    _ac = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _fade = CurvedAnimation(parent: _ac, curve: Curves.easeOut);
    _ac.forward();
    if (isEdit) {
      _title.text    = widget.task!.title;
      _desc.text     = widget.task!.description;
      _priority      = widget.task!.priority;
      _status        = widget.task!.status;
      if (widget.task!.dueDate != null) _due = DateTime.tryParse(widget.task!.dueDate!);
    }
  }

  @override
  void dispose() { _ac.dispose(); _title.dispose(); _desc.dispose(); super.dispose(); }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final body = {
      'title': _title.text.trim(),
      'description': _desc.text.trim(),
      'priority': _priority,
      'status': _status,
      if (_due != null) 'dueDate': _due!.toIso8601String().substring(0, 10),
    };
    bool ok;
    if (isEdit) {
      ok = await context.read<TaskProvider>().update(widget.task!.id, body);
    } else {
      ok = await context.read<TaskProvider>().create(body);
    }
    if (mounted) {
      setState(() => _loading = false);
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(isEdit ? 'Tugas diperbarui!' : 'Tugas ditambahkan!'),
          backgroundColor: kSuccess,
        ));
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Gagal menyimpan tugas'), backgroundColor: kDanger));
      }
    }
  }

  Widget _optionChip(String label, String val, String cur, Color color, void Function(String) onTap) {
    final sel = cur == val;
    return GestureDetector(
      onTap: () => onTap(val),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: sel ? color : Colors.white,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: sel ? color : Colors.grey.shade300),
        ),
        child: Text(label, style: TextStyle(
          color: sel ? Colors.white : kMuted,
          fontWeight: sel ? FontWeight.bold : FontWeight.normal,
          fontSize: 13,
        )),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Tugas' : 'Tambah Tugas'),
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context, false)),
        actions: [
          TextButton(
            onPressed: _loading ? null : _submit,
            child: _loading
                ? const SizedBox(width: 18, height: 18,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Simpan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fade,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Judul *', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(hintText: 'Masukkan judul tugas...'),
                validator: (v) => v!.trim().isEmpty ? 'Judul wajib diisi' : null,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 18),
              const Text('Deskripsi', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _desc,
                maxLines: 3,
                decoration: const InputDecoration(hintText: 'Deskripsi (opsional)...'),
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 18),
              const Text('Prioritas', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(children: [
                _optionChip('Rendah', 'low', _priority, kSuccess, (v) => setState(() => _priority = v)),
                _optionChip('Sedang', 'medium', _priority, kWarning, (v) => setState(() => _priority = v)),
                _optionChip('Tinggi', 'high', _priority, kDanger, (v) => setState(() => _priority = v)),
              ]),
              if (isEdit) ...[
                const SizedBox(height: 18),
                const Text('Status', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(spacing: 0, children: [
                  _optionChip('Belum Mulai', 'todo', _status, kMuted, (v) => setState(() => _status = v)),
                  _optionChip('Dikerjakan', 'in-progress', _status, kPrimary, (v) => setState(() => _status = v)),
                  _optionChip('Selesai', 'done', _status, kSuccess, (v) => setState(() => _status = v)),
                ]),
              ],
              const SizedBox(height: 18),
              const Text('Tenggat Waktu', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: _due ?? DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                    builder: (ctx, child) => Theme(
                      data: Theme.of(ctx).copyWith(
                          colorScheme: const ColorScheme.light(primary: kPrimary)),
                      child: child!,
                    ),
                  );
                  if (d != null) setState(() => _due = d);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(children: [
                    const Icon(Icons.calendar_today_outlined, size: 18, color: kPrimary),
                    const SizedBox(width: 12),
                    Text(
                      _due != null ? '${_due!.day}/${_due!.month}/${_due!.year}' : 'Pilih tanggal (opsional)',
                      style: TextStyle(color: _due != null ? kDark : kMuted),
                    ),
                    const Spacer(),
                    if (_due != null)
                      GestureDetector(
                        onTap: () => setState(() => _due = null),
                        child: const Icon(Icons.close, size: 16, color: kMuted),
                      ),
                  ]),
                ),
              ),
              const SizedBox(height: 36),
              ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(height: 22, width: 22,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(isEdit ? 'Simpan Perubahan' : 'Tambah Tugas',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
