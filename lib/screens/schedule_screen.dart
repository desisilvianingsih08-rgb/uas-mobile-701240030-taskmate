
import 'package:flutter/material.dart';

import '../models/schedule_model.dart';
import '../services/database_helper.dart';
import 'add_schedule_screen.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  static const Color navy = Color(0xFF172638);
  static const Color deepBlue = Color(0xFF30465D);
  static const Color gold = Color(0xFFD6B878);
  static const Color ivory = Color(0xFFF5F0E6);

  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<Schedule> schedules = [];
  bool isLoading = true;

  final List<String> days = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  @override
  void initState() {
    super.initState();
    loadSchedules();
  }

  Future<void> loadSchedules() async {
    setState(() {
      isLoading = true;
    });

    try {
      final data = await _dbHelper.getAllSchedules();

      data.sort((a, b) {
        final dayCompare = a.dayOfWeek.compareTo(b.dayOfWeek);

        if (dayCompare != 0) {
          return dayCompare;
        }

        return a.startTime.compareTo(b.startTime);
      });

      if (!mounted) return;

      setState(() {
        schedules = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      debugPrint('Gagal memuat jadwal: $e');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memuat jadwal kuliah.'),
        ),
      );
    }
  }

  Future<void> openAddSchedule() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddScheduleScreen(),
      ),
    );

    if (!mounted) return;
    loadSchedules();
  }

  Future<void> editSchedule(Schedule schedule) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddScheduleScreen(
          schedule: schedule,
        ),
      ),
    );

    if (!mounted) return;
    loadSchedules();
  }

  Future<void> deleteSchedule(Schedule schedule) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Jadwal?'),
          content: Text(
            'Apakah kamu yakin ingin menghapus jadwal ${schedule.subject}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Hapus',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true && schedule.id != null) {
      await _dbHelper.deleteSchedule(schedule.id!);

      if (!mounted) return;
      loadSchedules();
    }
  }

  List<Schedule> schedulesForDay(int day) {
    return schedules
        .where((schedule) => schedule.dayOfWeek == day)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Jadwal Kuliah',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: navy),
            )
          : RefreshIndicator(
              onRefresh: loadSchedules,
              color: navy,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 22),
                    _buildTable(),
                    const SizedBox(height: 20),
                    _buildInformation(),
                    const SizedBox(height: 22),
                    _buildAddButton(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [navy, deepBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: gold,
                  size: 27,
                ),
              ),
              const SizedBox(width: 13),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Jadwal Kuliah',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Senin - Minggu dalam satu tampilan',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.menu_book_rounded,
                  color: gold,
                  size: 17,
                ),
                const SizedBox(width: 8),
                Text(
                  '${schedules.length} jadwal tersimpan',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTable() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: navy.withValues(alpha: 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 15,
            ),
            decoration: const BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: const Row(
              children: [
                SizedBox(
                  width: 61,
                  child: Text('Hari', style: _headerStyle),
                ),
                Expanded(
                  flex: 5,
                  child: Text(
                    'Mata Kuliah',
                    style: _headerStyle,
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Waktu',
                    style: _headerStyle,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Ruang',
                    style: _headerStyle,
                  ),
                ),
                SizedBox(width: 25),
              ],
            ),
          ),
          ...List.generate(days.length, (index) {
            final dayNumber = index + 1;
            final daySchedules = schedulesForDay(dayNumber);

            return _buildDayRows(
              dayNumber,
              days[index],
              daySchedules,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDayRows(
    int dayNumber,
    String dayName,
    List<Schedule> daySchedules,
  ) {
    if (daySchedules.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 15,
        ),
        decoration: BoxDecoration(
          color: dayNumber.isEven
              ? const Color(0xFFFAF9F6)
              : Colors.white,
          border: Border(
            bottom: BorderSide(
              color: navy.withValues(alpha: 0.08),
            ),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 61,
              child: Text(
                dayName,
                style: const TextStyle(
                  color: navy,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Expanded(
              child: Text(
                'Tidak ada jadwal kuliah',
                style: TextStyle(
                  color: Colors.black45,
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: List.generate(daySchedules.length, (index) {
        final schedule = daySchedules[index];

        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            color: dayNumber.isEven
                ? const Color(0xFFFAF9F6)
                : Colors.white,
            border: Border(
              bottom: BorderSide(
                color: navy.withValues(alpha: 0.08),
              ),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 61,
                child: index == 0
                    ? Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          dayName,
                          style: const TextStyle(
                            color: navy,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    : const SizedBox(),
              ),
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      schedule.subject,
                      style: const TextStyle(
                        color: navy,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (schedule.lecturer.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        schedule.lecturer,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  '${schedule.startTime}\n- ${schedule.endTime}',
                  style: const TextStyle(
                    color: deepBlue,
                    fontSize: 10,
                    height: 1.5,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  schedule.room.isEmpty ? '-' : schedule.room,
                  style: const TextStyle(
                    color: deepBlue,
                    fontSize: 10,
                  ),
                ),
              ),
              SizedBox(
                width: 25,
                child: PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.more_vert,
                    color: Colors.black45,
                    size: 18,
                  ),
                  onSelected: (value) {
                    if (value == 'edit') {
                      editSchedule(schedule);
                    } else if (value == 'delete') {
                      deleteSchedule(schedule);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: Colors.red,
                          ),
                          SizedBox(width: 8),
                          Text('Hapus'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildInformation() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: gold.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: gold.withValues(alpha: 0.5),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lightbulb_outline_rounded,
            color: navy,
            size: 22,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Semua jadwal kuliah ditampilkan dalam satu tabel. '
              'Tekan ikon titik tiga pada jadwal untuk mengedit atau menghapusnya.',
              style: TextStyle(
                color: navy,
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddButton() {
    return SizedBox(
      width: double.infinity,
      height: 53,
      child: ElevatedButton.icon(
        onPressed: openAddSchedule,
        icon: const Icon(
          Icons.add_rounded,
          color: navy,
        ),
        label: const Text(
          'Tambah Jadwal Kuliah',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    );
  }
}

const TextStyle _headerStyle = TextStyle(
  color: Colors.white,
  fontSize: 10,
  fontWeight: FontWeight.bold,
);
