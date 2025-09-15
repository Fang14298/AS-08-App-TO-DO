import 'package:flutter/material.dart';
import '../models/todo.dart';

class DetailScreen extends StatelessWidget {
  final Todo todo;
  const DetailScreen({super.key, required this.todo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('รายละเอียดงาน'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue[50]!, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(top: 24, left: 0, right: 0, bottom: 0),
            child: Card(
              elevation: 8,
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(28.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          todo.isDone ? Icons.check_circle : Icons.radio_button_unchecked,
                          color: todo.isDone ? Colors.green : Colors.grey,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            todo.title,
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    if (todo.description.isNotEmpty)
                      Text('รายละเอียด: ${todo.description}', style: const TextStyle(fontSize: 17, color: Colors.black87)),
                    const SizedBox(height: 14),
                    if (todo.dueDate != null)
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 20, color: Colors.blueGrey),
                          const SizedBox(width: 8),
                          Text('ครบกำหนด: ${todo.dueDate!.day}/${todo.dueDate!.month}/${todo.dueDate!.year}', style: const TextStyle(fontSize: 16, color: Colors.blueGrey)),
                        ],
                      ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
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
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                        Text('ความสำคัญ: ${todo.priority}', style: const TextStyle(fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        const Icon(Icons.info_outline, color: Colors.blueAccent),
                        const SizedBox(width: 8),
                        Text('สถานะ: ', style: const TextStyle(fontSize: 16)),
                        Text(
                          todo.isDone ? 'สำเร็จ' : 'ยังไม่สำเร็จ',
                          style: TextStyle(
                            fontSize: 16,
                            color: todo.isDone ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
