import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/todo_provider.dart';
import '../models/todo.dart';
import '../screens/detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _controller = TextEditingController();
  bool _selectionMode = false;
  final Set<int> _selectedIds = {};
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _showEditDialog(Todo todo) async {
    final titleController = TextEditingController(text: todo.title);
    final descController = TextEditingController(text: todo.description);
    DateTime? dueDate = todo.dueDate;
    String priority = todo.priority;
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('แก้ไขงาน'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'ชื่องาน',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: descController,
                decoration: const InputDecoration(
                  labelText: 'รายละเอียด',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('วันครบกำหนด:'),
                  const SizedBox(width: 8),
                  Text(dueDate != null ? '${dueDate!.day}/${dueDate!.month}/${dueDate!.year}' : '-'),
                  IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: dueDate ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        dueDate = picked;
                        (context as Element).markNeedsBuild();
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: priority,
                items: const [
                  DropdownMenuItem(value: 'สูง', child: Text('สูง')),
                  DropdownMenuItem(value: 'กลาง', child: Text('กลาง')),
                  DropdownMenuItem(value: 'ต่ำ', child: Text('ต่ำ')),
                ],
                onChanged: (v) => priority = v ?? 'กลาง',
                decoration: const InputDecoration(
                  labelText: 'ความสำคัญ',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('บันทึก'),
          ),
        ],
      ),
    );
    if (result == true && titleController.text.trim().isNotEmpty) {
      await context.read<TodoProvider>().editTodo(
        todo,
        title: titleController.text.trim(),
        description: descController.text.trim(),
        dueDate: dueDate,
        priority: priority,
      );
    }
  }

  void _enterSelectionMode([Todo? first]) {
    setState(() {
      _selectionMode = true;
      _selectedIds.clear();
      if (first?.id != null) _selectedIds.add(first!.id!);
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _selectionMode = false;
      _selectedIds.clear();
    });
  }

  void _toggleSelection(Todo todo) {
    final id = todo.id;
    if (id == null) return;
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
      if (_selectedIds.isEmpty) {
        _selectionMode = false;
      }
    });
  }

  Future<void> _deleteSelected() async {
    if (_selectedIds.isEmpty) return;
    final provider = context.read<TodoProvider>();
    final count = _selectedIds.length;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('ลบรายการที่เลือก?'),
        content: Text('ต้องกำรลบ $count รำยกำรที่เลือกหรือไม่'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('ลบ'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      // ลบทีละตัวผ่ำน provider
      // (ถ้ำต้องกำรเร็วขึ้น อนำคตท ำฟังก์ชัน bulk delete ใน provider/db)
      final items = List<Todo>.from(provider.items);
      for (final t in items) {
        if (t.id != null && _selectedIds.contains(t.id)) {
          await provider.deleteTodo(t);
        }
      }
      if (!mounted) return;
      _exitSelectionMode();
    }
  }

  Future<void> _showAddTodoDialog() async {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    DateTime? dueDate;
    String priority = 'กลาง';
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('เพิ่มงานใหม่'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'ชื่องาน',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: descController,
                decoration: const InputDecoration(
                  labelText: 'รายละเอียด',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('วันครบกำหนด:'),
                  const SizedBox(width: 8),
                  Text(dueDate != null ? '${dueDate!.day}/${dueDate!.month}/${dueDate!.year}' : '-'),
                  IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        dueDate = picked;
                        (context as Element).markNeedsBuild();
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: priority,
                items: const [
                  DropdownMenuItem(value: 'สูง', child: Text('สูง')),
                  DropdownMenuItem(value: 'กลาง', child: Text('กลาง')),
                  DropdownMenuItem(value: 'ต่ำ', child: Text('ต่ำ')),
                ],
                onChanged: (v) => priority = v ?? 'กลาง',
                decoration: const InputDecoration(
                  labelText: 'ความสำคัญ',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('เพิ่ม'),
          ),
        ],
      ),
    );
    if (result == true && titleController.text.trim().isNotEmpty) {
      await context.read<TodoProvider>().addTodo(
        titleController.text.trim(),
        description: descController.text.trim(),
        dueDate: dueDate,
        priority: priority,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TodoProvider>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        elevation: 4,
        titleSpacing: 0,
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: _selectionMode
                  ? Text('เลือกแล้ว ${_selectedIds.length} รายการ')
                  : const Text('งานของฉัน'),
            ),
          ],
        ),
        leading: _selectionMode
            ? IconButton(
                tooltip: 'ยกเลิก',
                icon: const Icon(Icons.close),
                onPressed: _exitSelectionMode,
              )
            : null,
        actions: [
          if (_selectionMode) ...[
            IconButton(
              tooltip: 'ลบที่เลือก',
              onPressed: _selectedIds.isEmpty ? null : _deleteSelected,
              icon: const Icon(Icons.delete),
            ),
          ] else ...[
            // ปุ่มเข้ำโหมดเลือก (แทนที่จะมี "ลบทั้งหมด")
            IconButton(
              tooltip: 'เลือกรายการ',
              icon: const Icon(Icons.checklist),
              onPressed: provider.items.isEmpty
                  ? null
                  : () => _enterSelectionMode(),
            ),
            // ถ้ำยังอยำกเก็บ "ลบทั้งหมด" ไว้ ให้ซ่อนไว้ในเมนูสำมจุด
            PopupMenuButton<String>(
              onSelected: (value) async {
                // หลีกเลี่ยงกำรใช้ context หลัง async โดยเก็บ provider ไว้ก่อน
                final provider = context.read<TodoProvider>();
                if (value == 'clear_all' && provider.items.isNotEmpty) {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('ลบทั้งหมด?'),
                      content: const Text('ต้องการลบงานทั้งหมดหรือไม่'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('ยกเลิก'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('ลบทั้งหมด'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    if (!mounted) return; // เช็คว่ำ State ยังอยู่
                    await provider.clearAll(); // ใช้ provider ที่เก็บไว้
                  }
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'clear_all',
                  child: Text('ลบทั้งหมด'),
                ),
              ],
            ),
          ],
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue[50]!, Colors.blue[100]!, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _showAddTodoDialog,
                      child: AbsorbPointer(
                        child: TextField(
                          controller: _controller,
                          style: const TextStyle(fontSize: 16),
                          decoration: InputDecoration(
                            hintText: 'แตะเพื่อเพิ่มงานใหม่...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            prefixIcon: const Icon(Icons.add_task, color: Colors.blue),
                          ),
                          readOnly: true,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.blue[700],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _showAddTodoDialog,
                    icon: const Icon(Icons.add),
                    label: const Text('เพิ่ม'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: provider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : provider.items.isEmpty
                  ? const Center(
                    child: Text('ยังไม่มีงำน ใส่ชื่องานด้านบนแล้วกด "เพิ่ม"'),
                  )
                  : ListView.separated(
                    itemCount: provider.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 0),
                    itemBuilder: (context, index) {
                      final todo = provider.items[index];
                      final id = todo.id;
                      final selected = id != null && _selectedIds.contains(id);
                      Widget tile = Card(
                        color: todo.isDone ? Colors.grey[100] : Colors.white,
                        elevation: selected ? 10 : 4,
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        shadowColor: Colors.blue[100],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: selected
                              ? const BorderSide(color: Colors.blue, width: 2)
                              : BorderSide.none,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            leading: _selectionMode
                                ? Checkbox(
                                    value: selected,
                                    onChanged: (_) => _toggleSelection(todo),
                                  )
                                : Icon(
                                    todo.isDone
                                        ? Icons.check_circle
                                        : Icons.radio_button_unchecked,
                                    color: todo.isDone ? Colors.green : Colors.grey,
                                  ),
                            title: Text(
                              todo.title,
                              style: TextStyle(
                                fontSize: 17,
                                decoration: todo.isDone
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: todo.isDone ? Colors.grey : Colors.black87,
                                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (todo.description.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 2),
                                    child: Text(todo.description,
                                        style: const TextStyle(fontSize: 13, color: Colors.black54)),
                                  ),
                                Row(
                                  children: [
                                    if (todo.dueDate != null)
                                      Row(
                                        children: [
                                          const Icon(Icons.calendar_today, size: 14, color: Colors.blueGrey),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${todo.dueDate!.day}/${todo.dueDate!.month}/${todo.dueDate!.year}',
                                            style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
                                          ),
                                        ],
                                      ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      todo.priority == 'สูง'
                                          ? Icons.priority_high
                                          : todo.priority == 'ต่ำ'
                                              ? Icons.arrow_downward
                                              : Icons.arrow_forward,
                                      color: todo.priority == 'สูง'
                                          ? Colors.red
                                          : todo.priority == 'ต่ำ'
                                              ? Colors.green
                                              : Colors.orange,
                                      size: 16,
                                    ),
                                    Text(' ${todo.priority}', style: const TextStyle(fontSize: 12)),
                                  ],
                                ),
                              ],
                            ),
                            trailing: _selectionMode
                                ? null
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.info_outline),
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => DetailScreen(todo: todo),
                                            ),
                                          );
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.edit),
                                        tooltip: 'แก้ไข',
                                        onPressed: () => _showEditDialog(todo),
                                      ),
                                    ],
                                  ),
                            onTap: () {
                              if (_selectionMode) {
                                _toggleSelection(todo);
                              } else {
                                context.read<TodoProvider>().toggleDone(todo);
                              }
                            },
                            onLongPress: () => _enterSelectionMode(todo),
                          ),
                        ),
                      );
                      
                      if (_selectionMode) {
                        return tile;
                      } else {
                        return Dismissible(
                          key: ValueKey(id ?? '${todo.title}-$index'),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            color: Colors.red,
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),
                          confirmDismiss: (_) async {
                            final ok = await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('ลบงำนนี้หรือไม่?'),
                                content: Text(todo.title),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('ยกเลิก'),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text('ลบ'),
                                  ),
                                ],
                              ),
                            );
                            return ok ?? false;
                          },
                          onDismissed: (_) =>
                              context.read<TodoProvider>().deleteTodo(todo),
                          child: tile,
                        );
                      }
                    },
                  ),
                  ),
          ],
      ),
      ),
    );
  }
}
