
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../providers/task_provider.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  static const Color navy = Color(0xFF172638);
  static const Color gold = Color(0xFFD6B878);
  static const Color ivory = Color(0xFFF5F0E6);
  static const Color secondaryText = Color(0xFF8993A0);

  final _formKey = GlobalKey<FormState>();

  final TextEditingController titleController =
      TextEditingController();
  final TextEditingController subjectController =
      TextEditingController();
  final TextEditingController descriptionController =
      TextEditingController();

  DateTime? selectedDeadline;
  bool isSaving = false;

  @override
  void dispose() {
    titleController.dispose();
    subjectController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Future<void> pickDeadline() async {
    final now = DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDeadline ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: navy,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: navy,
            ),
            dialogTheme: DialogThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (!mounted || pickedDate == null) return;

    setState(() {
      selectedDeadline = pickedDate;
    });
  }

  Future<void> saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedDeadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Silakan pilih tanggal deadline terlebih dahulu.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final task = Task(
        title: titleController.text.trim(),
        subject: subjectController.text.trim(),
        description: descriptionController.text.trim(),
        deadline:
            '${selectedDeadline!.year}-'
            '${selectedDeadline!.month.toString().padLeft(2, '0')}-'
            '${selectedDeadline!.day.toString().padLeft(2, '0')}T00:00:00.000',
        isCompleted: false,
      );

      await context.read<TaskProvider>().addTask(task);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tugas berhasil ditambahkan.'),
          backgroundColor: navy,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal menyimpan tugas. Silakan coba lagi.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  InputDecoration inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: secondaryText,
        fontSize: 13,
      ),
      prefixIcon: Icon(
        icon,
        color: navy.withValues(alpha: 0.65),
        size: 20,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFFAFAF8),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Color(0xFFE9E5DC),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Color(0xFFE9E5DC),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: gold,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Colors.redAccent,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Colors.redAccent,
        ),
      ),
    );
  }

  Widget fieldLabel(String label, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: navy,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: const TextStyle(
              color: secondaryText,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(21, 23, 21, 25),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF172638),
            Color(0xFF263E56),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(27),
          bottomRight: Radius.circular(27),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 53,
            height: 53,
            decoration: BoxDecoration(
              color: gold.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Icon(
              Icons.note_add_rounded,
              color: gold,
              size: 27,
            ),
          ),
          const SizedBox(width: 15),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Buat Tugas Baru',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Lengkapi informasi tugas kuliahmu.',
                  style: TextStyle(
                    color: Color(0xFFD0D7DF),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: const Color(0xFFECE7DD),
        ),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.045),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.edit_note_rounded,
                color: navy,
                size: 22,
              ),
              SizedBox(width: 8),
              Text(
                'Informasi Tugas',
                style: TextStyle(
                  color: navy,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          fieldLabel(
            'Judul Tugas',
            'Masukkan nama atau judul tugas.',
          ),
          TextFormField(
            controller: titleController,
            textCapitalization: TextCapitalization.sentences,
            decoration: inputDecoration(
              hint: 'Contoh: Membuat makalah',
              icon: Icons.assignment_outlined,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Judul tugas tidak boleh kosong.';
              }
              return null;
            },
          ),

          const SizedBox(height: 22),

          fieldLabel(
            'Mata Kuliah',
            'Masukkan mata kuliah terkait tugas.',
          ),
          TextFormField(
            controller: subjectController,
            textCapitalization: TextCapitalization.words,
            decoration: inputDecoration(
              hint: 'Contoh: Pemrograman Web',
              icon: Icons.menu_book_rounded,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Mata kuliah tidak boleh kosong.';
              }
              return null;
            },
          ),

          const SizedBox(height: 22),

          fieldLabel(
            'Detail Tugas',
            'Tuliskan penjelasan atau instruksi tugas.',
          ),
          TextFormField(
            controller: descriptionController,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 5,
            minLines: 4,
            decoration: inputDecoration(
              hint: 'Tuliskan detail tugas di sini...',
              icon: Icons.description_outlined,
            ).copyWith(
              alignLabelWithHint: true,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Detail tugas tidak boleh kosong.';
              }
              return null;
            },
          ),

          const SizedBox(height: 22),

          fieldLabel(
            'Deadline',
            'Tentukan batas waktu pengumpulan tugas.',
          ),
          InkWell(
            onTap: isSaving ? null : pickDeadline,
            borderRadius: BorderRadius.circular(16),
            child: InputDecorator(
              decoration: inputDecoration(
                hint: 'Pilih tanggal deadline',
                icon: Icons.calendar_month_rounded,
                suffixIcon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: navy,
                ),
              ),
              child: Text(
                selectedDeadline == null
                    ? 'Pilih tanggal deadline'
                    : formatDate(selectedDeadline!),
                style: TextStyle(
                  color: selectedDeadline == null
                      ? secondaryText
                      : navy,
                  fontSize: 13,
                  fontWeight: selectedDeadline == null
                      ? FontWeight.normal
                      : FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(
        title: const Text(
          'Tambah Tugas',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildFormCard(),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton.icon(
                        onPressed: isSaving ? null : saveTask,
                        icon: isSaving
                            ? const SizedBox(
                                width: 19,
                                height: 19,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(
                                Icons.save_rounded,
                                size: 20,
                              ),
                        label: Text(
                          isSaving
                              ? 'Menyimpan...'
                              : 'Simpan Tugas',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: navy,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: secondaryText,
                          elevation: 3,
                          shadowColor: navy.withValues(alpha: 0.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(17),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
