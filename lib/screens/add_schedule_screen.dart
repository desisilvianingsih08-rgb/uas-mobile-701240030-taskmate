
import 'package:flutter/material.dart';

import '../models/schedule_model.dart';
import '../services/database_helper.dart';

class AddScheduleScreen extends StatefulWidget {
  final Schedule? schedule;

  const AddScheduleScreen({
    super.key,
    this.schedule,
  });

  @override
  State<AddScheduleScreen> createState() =>
      _AddScheduleScreenState();
}

class _AddScheduleScreenState extends State<AddScheduleScreen> {
  static const Color navy = Color(0xFF172638);
  static const Color deepBlue = Color(0xFF30465D);
  static const Color gold = Color(0xFFD6B878);
  static const Color ivory = Color(0xFFF5F0E6);

  final _formKey = GlobalKey<FormState>();

  final subjectController = TextEditingController();
  final lecturerController = TextEditingController();
  final roomController = TextEditingController();

  int selectedDay = 1;
  TimeOfDay? startTime;
  TimeOfDay? endTime;

  bool isSaving = false;

  // Pilihan hari lengkap Senin sampai Minggu.
  final List<String> days = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  bool get isEditing => widget.schedule != null;

  @override
  void initState() {
    super.initState();

    final schedule = widget.schedule;

    if (schedule != null) {
      subjectController.text = schedule.subject;
      lecturerController.text = schedule.lecturer;
      roomController.text = schedule.room;

      selectedDay = schedule.dayOfWeek.clamp(1, 7);

      startTime = _parseTime(schedule.startTime);
      endTime = _parseTime(schedule.endTime);
    }
  }

  TimeOfDay _parseTime(String value) {
    final parts = value.split(':');

    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) return '';

    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _selectTime(bool isStart) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: isStart
          ? startTime ?? const TimeOfDay(hour: 8, minute: 0)
          : endTime ?? const TimeOfDay(hour: 10, minute: 0),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: navy,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: navy,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selected == null) return;

    setState(() {
      if (isStart) {
        startTime = selected;
      } else {
        endTime = selected;
      }
    });
  }

  Future<void> _saveSchedule() async {
    if (!_formKey.currentState!.validate()) return;

    if (startTime == null || endTime == null) {
      _showMessage('Silakan pilih jam mulai dan jam selesai.');
      return;
    }

    final startMinutes =
        startTime!.hour * 60 + startTime!.minute;

    final endMinutes =
        endTime!.hour * 60 + endTime!.minute;

    if (endMinutes <= startMinutes) {
      _showMessage('Jam selesai harus setelah jam mulai.');
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final schedule = Schedule(
        id: widget.schedule?.id,
        subject: subjectController.text.trim(),
        dayOfWeek: selectedDay,
        startTime: _formatTime(startTime),
        endTime: _formatTime(endTime),
        lecturer: lecturerController.text.trim(),
        room: roomController.text.trim(),
      );

      if (isEditing) {
        await DatabaseHelper.instance.updateSchedule(schedule);
      } else {
        await DatabaseHelper.instance.insertSchedule(schedule);
      }

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      _showMessage('Gagal menyimpan jadwal. Silakan coba lagi.');
      debugPrint('Gagal menyimpan jadwal: $e');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: navy,
      ),
    );
  }

  @override
  void dispose() {
    subjectController.dispose();
    lecturerController.dispose();
    roomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          isEditing ? 'Edit Jadwal' : 'Tambah Jadwal',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildHeader(),
            const SizedBox(height: 25),
            _sectionTitle('Informasi Mata Kuliah'),
            const SizedBox(height: 14),
            _buildLabel('Nama Mata Kuliah'),
            _buildTextField(
              controller: subjectController,
              hint: 'Contoh: Pemrograman Mobile',
              icon: Icons.menu_book_rounded,
              requiredField: true,
            ),
            const SizedBox(height: 19),
            _buildLabel('Hari Kuliah'),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: _fieldDecoration(),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: selectedDay,
                  isExpanded: true,
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: gold,
                  ),
                  items: List.generate(
                    days.length,
                    (index) => DropdownMenuItem(
                      value: index + 1,
                      child: Text(days[index]),
                    ),
                  ),
                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      selectedDay = value;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 19),
            _sectionTitle('Waktu Perkuliahan'),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _timeField(
                    'Jam Mulai',
                    startTime,
                    () => _selectTime(true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _timeField(
                    'Jam Selesai',
                    endTime,
                    () => _selectTime(false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 23),
            _sectionTitle('Informasi Tambahan'),
            const SizedBox(height: 14),
            _buildLabel('Nama Dosen'),
            _buildTextField(
              controller: lecturerController,
              hint: 'Masukkan nama dosen',
              icon: Icons.person_outline_rounded,
            ),
            const SizedBox(height: 19),
            _buildLabel('Ruangan'),
            _buildTextField(
              controller: roomController,
              hint: 'Contoh: Lab Komputer 2',
              icon: Icons.location_on_outlined,
            ),
            const SizedBox(height: 30),
            _buildSaveButton(),
            const SizedBox(height: 18),
            const Center(
              child: Text(
                'Pastikan informasi jadwal sudah benar.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [navy, deepBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.16),
            blurRadius: 13,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: const Row(
        children: [
          Icon(
            Icons.calendar_month_rounded,
            color: gold,
            size: 39,
          ),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ATUR JADWAL KULIAHMU',
                  style: TextStyle(
                    color: gold,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.4,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Lengkapi informasi perkuliahanmu.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 21,
          decoration: BoxDecoration(
            color: gold,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        const SizedBox(width: 9),
        Text(
          title,
          style: const TextStyle(
            color: navy,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        label,
        style: const TextStyle(
          color: deepBlue,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  BoxDecoration _fieldDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(
        color: const Color(0xFFE7E0D3),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool requiredField = false,
  }) {
    return Container(
      decoration: _fieldDecoration(),
      child: TextFormField(
        controller: controller,
        validator: requiredField
            ? (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Bagian ini wajib diisi';
                }
                return null;
              }
            : null,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
          prefixIcon: Icon(
            icon,
            color: gold,
            size: 21,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 17,
          ),
        ),
      ),
    );
  }

  Widget _timeField(
    String label,
    TimeOfDay? time,
    VoidCallback onTap,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 17,
            ),
            decoration: _fieldDecoration(),
            child: Row(
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  color: gold,
                  size: 19,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    time == null ? '--:--' : _formatTime(time),
                    style: const TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [navy, deepBlue],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: isSaving ? null : _saveSchedule,
        icon: isSaving
            ? const SizedBox(
                width: 19,
                height: 19,
                child: CircularProgressIndicator(
                  color: gold,
                  strokeWidth: 2,
                ),
              )
            : const Icon(
                Icons.save_rounded,
                color: gold,
              ),
        label: Text(
          isSaving
              ? 'Menyimpan...'
              : isEditing
                  ? 'Simpan Perubahan'
                  : 'Simpan Jadwal',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          disabledBackgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
