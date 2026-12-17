
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../providers/task_provider.dart';
import 'edit_task_screen.dart';

class TaskDetailScreen extends StatelessWidget {
  final Task task;

  const TaskDetailScreen({
    super.key,
    required this.task,
  });

  static const Color navy = Color(0xFF172638);
  static const Color gold = Color(0xFFD6B878);
  static const Color ivory = Color(0xFFF5F0E6);
  static const Color muted = Color(0xFF8993A0);
  static const Color green = Color(0xFF58705A);

  String formatDate(String date) {
    try {
      final parsedDate = DateTime.parse(date);

      final day = parsedDate.day.toString().padLeft(2, '0');
      final month = parsedDate.month.toString().padLeft(2, '0');

      return '$day/$month/${parsedDate.year}';
    } catch (e) {
      return date;
    }
  }

  Future<void> deleteTask(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(23),
          ),
          icon: const Icon(
            Icons.delete_outline_rounded,
            color: Colors.redAccent,
            size: 42,
          ),
          title: const Text(
            'Hapus Tugas?',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Apakah kamu yakin ingin menghapus tugas ini?',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: muted,
              height: 1.5,
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Batal',
                style: TextStyle(color: navy),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !context.mounted) return;

    try {
      if (task.id == null) {
        throw Exception('ID tugas tidak ditemukan.');
      }

      await context.read<TaskProvider>().deleteTask(task.id!);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tugas berhasil dihapus.'),
          backgroundColor: navy,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menghapus tugas.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Widget buildHeader(bool completed) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF172638),
            Color(0xFF263E56),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.13),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 53,
            height: 53,
            decoration: BoxDecoration(
              color: gold.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              color: gold,
              size: 29,
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'JUDUL TUGAS',
            style: TextStyle(
              color: gold,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            task.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: completed
                  ? green.withValues(alpha: 0.25)
                  : gold.withValues(alpha: 0.20),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: completed
                    ? const Color(0xFF91B394)
                    : gold.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  completed
                      ? Icons.check_circle_rounded
                      : Icons.pending_actions_rounded,
                  color: completed
                      ? const Color(0xFFB5D7B7)
                      : gold,
                  size: 15,
                ),
                const SizedBox(width: 7),
                Text(
                  completed ? 'Selesai' : 'Belum Selesai',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget detailItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: const Color(0xFFECE7DD),
        ),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: gold.withValues(alpha: 0.17),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: navy,
              size: 21,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  value,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final completed = task.isCompleted;

    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Detail Tugas',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildHeader(completed),

            const SizedBox(height: 27),

            const Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: navy,
                  size: 21,
                ),
                SizedBox(width: 9),
                Text(
                  'Informasi Tugas',
                  style: TextStyle(
                    color: navy,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            detailItem(
              icon: Icons.menu_book_rounded,
              title: 'Mata Kuliah',
              value: task.subject,
            ),

            const SizedBox(height: 12),

            detailItem(
              icon: Icons.calendar_month_rounded,
              title: 'Deadline',
              value: formatDate(task.deadline),
            ),

            const SizedBox(height: 12),

            detailItem(
              icon: Icons.description_outlined,
              title: 'Detail Tugas',
              value: task.description.isEmpty
                  ? 'Tidak ada detail tugas.'
                  : task.description,
            ),

            const SizedBox(height: 12),

            detailItem(
              icon: Icons.check_circle_outline_rounded,
              title: 'Status',
              value: completed ? 'Selesai' : 'Belum Selesai',
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          EditTaskScreen(task: task),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.edit_rounded,
                  size: 19,
                ),
                label: const Text(
                  'Edit Tugas',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: navy,
                  foregroundColor: Colors.white,
                  elevation: 3,
                  shadowColor: navy.withValues(alpha: 0.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: OutlinedButton.icon(
                onPressed: () => deleteTask(context),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 19,
                ),
                label: const Text(
                  'Hapus Tugas',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(
                    color: Colors.redAccent,
                    width: 1.2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
