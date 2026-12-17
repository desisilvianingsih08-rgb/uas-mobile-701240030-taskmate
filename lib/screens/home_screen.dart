
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import '../services/database_helper.dart';
import '../models/task_model.dart';

import 'add_task_screen.dart';
import 'task_list_screen.dart';
import 'task_detail_screen.dart';
import 'profile_screen.dart';
import 'schedule_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String userName = 'Mahasiswa';
  String searchQuery = '';
  String selectedTaskFilter = 'Total Tugas';

  final TextEditingController searchController =
      TextEditingController();

  static const Color navy = Color(0xFF172638);
  static const Color deepBlue = Color(0xFF26384A);
  static const Color gold = Color(0xFFD6B878);
  static const Color ivory = Color(0xFFF5F0E6);
  static const Color white = Colors.white;
  static const Color textColor = Color(0xFF26384A);

  @override
  void initState() {
    super.initState();
    loadProfileName();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadProfileName() async {
    try {
      final name =
          await DatabaseHelper.instance.getProfileName();

      if (!mounted) return;

      setState(() {
        userName = name;
      });
    } catch (e) {
      debugPrint('Gagal mengambil nama profil: $e');
    }
  }

  Future<void> openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileScreen(),
      ),
    );

    if (!mounted) return;

    await loadProfileName();
  }

  void openSchedule() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ScheduleScreen(),
      ),
    );
  }

  Future<void> openAddTask() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddTaskScreen(),
      ),
    );

    if (!mounted) return;

    await context.read<TaskProvider>().loadTasks();
  }

  Future<void> openTaskList() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const TaskListScreen(),
      ),
    );

    if (!mounted) return;

    await context.read<TaskProvider>().loadTasks();
  }

  Future<void> openTaskDetail(Task task) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskDetailScreen(task: task),
      ),
    );

    if (!mounted) return;

    await context.read<TaskProvider>().loadTasks();
  }

  void selectTaskFilter(String filter) {
    setState(() {
      selectedTaskFilter = filter;
    });
  }

  String formatDeadline(String deadline) {
    try {
      final date = DateTime.parse(deadline);

      const months = [
        'Januari',
        'Februari',
        'Maret',
        'April',
        'Mei',
        'Juni',
        'Juli',
        'Agustus',
        'September',
        'Oktober',
        'November',
        'Desember',
      ];

      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (e) {
      return deadline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final tasks = provider.tasks;

    final filteredTasks = tasks.where((task) {
      final query = searchQuery.toLowerCase();

      final matchesSearch =
          task.subject.toLowerCase().contains(query) ||
          task.title.toLowerCase().contains(query);

      bool matchesFilter = true;

      if (selectedTaskFilter == 'Belum Selesai') {
        matchesFilter = !task.isCompleted;
      } else if (selectedTaskFilter == 'Selesai') {
        matchesFilter = task.isCompleted;
      }

      return matchesSearch && matchesFilter;
    }).toList();

    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: white,
        elevation: 0,
        title: const Text(
          'TaskMate',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
            fontSize: 23,
          ),
        ),
        actions: [
          IconButton(
            onPressed: openSchedule,
            icon: const Icon(
              Icons.calendar_month_rounded,
              size: 25,
            ),
            tooltip: 'Jadwal Kuliah',
          ),
          IconButton(
            onPressed: openProfile,
            icon: const Icon(
              Icons.account_circle_outlined,
              size: 27,
            ),
            tooltip: 'Profil Saya',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        color: gold,
        onRefresh: () async {
          await provider.loadTasks();
          await loadProfileName();
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          children: [
            _buildWelcomeCard(),

            const SizedBox(height: 28),

            Row(
              children: [
                Container(
                  width: 4,
                  height: 23,
                  decoration: BoxDecoration(
                    color: gold,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                const SizedBox(width: 9),
                const Text(
                  'Ringkasan Tugas',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: _summaryCard(
                    'Total Tugas',
                    tasks.length,
                    Icons.assignment_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _summaryCard(
                    'Belum Selesai',
                    provider.unfinishedCount,
                    Icons.hourglass_top_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _summaryCard(
                    'Selesai',
                    provider.completedCount,
                    Icons.task_alt_rounded,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 23,
                      decoration: BoxDecoration(
                        color: gold,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    const SizedBox(width: 9),
                    const Text(
                      'Daftar Tugas',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: openTaskList,
                  child: const Text(
                    'Lihat Semua',
                    style: TextStyle(
                      color: deepBlue,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 7),

            Container(
              decoration: BoxDecoration(
                color: white,
                borderRadius: BorderRadius.circular(17),
                boxShadow: [
                  BoxShadow(
                    color: navy.withValues(alpha: 0.045),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Cari tugas...',
                  hintStyle: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: gold,
                    size: 25,
                  ),
                  filled: true,
                  fillColor: Colors.transparent,
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 17),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(17),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            if (provider.isLoading && tasks.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(25),
                  child: CircularProgressIndicator(
                    color: deepBlue,
                  ),
                ),
              )
            else if (provider.error != null && tasks.isEmpty)
              Center(
                child: Text(
                  provider.error!,
                  style: const TextStyle(color: Colors.red),
                ),
              )
            else if (filteredTasks.isEmpty)
              _buildEmptyState()
            else
              ...filteredTasks.map(
                (task) => _taskCard(task),
              ),

            const SizedBox(height: 22),

            Container(
              height: 57,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF172638),
                    Color(0xFF30465D),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(17),
                boxShadow: [
                  BoxShadow(
                    color: navy.withValues(alpha: 0.22),
                    blurRadius: 13,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: openAddTask,
                icon: const Icon(
                  Icons.add_circle_outline_rounded,
                  size: 22,
                ),
                label: const Text(
                  'Tambah Tugas',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: ivory,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),

            const Center(
              child: Text(
                'Kelola tugas kuliahmu dengan lebih mudah.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ),

            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF172638),
            Color(0xFF30465D),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.20),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -30,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: white.withValues(alpha: 0.045),
              ),
            ),
          ),
          Positioned(
            right: 35,
            bottom: -45,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: gold.withValues(alpha: 0.15),
                  width: 15,
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SELAMAT DATANG',
                          style: TextStyle(
                            color: gold,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          'Hello, $userName! 👋',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: ivory,
                          ),
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'Semangat mengerjakan tugasnya!',
                          style: TextStyle(
                            color: Color(0xFFD5D0C7),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: gold.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: gold.withValues(alpha: 0.35),
                      ),
                    ),
                    child: const Icon(
                      Icons.school_rounded,
                      color: gold,
                      size: 32,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 23),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: white.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: white.withValues(alpha: 0.08),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: gold,
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Rencanakan tugasmu, raih hasil terbaik!',
                        style: TextStyle(
                          color: ivory,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(
    String title,
    int count,
    IconData icon,
  ) {
    final bool isSelected = selectedTaskFilter == title;

    return Material(
      color: white,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: () {
          selectTaskFilter(title);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
            vertical: 17,
            horizontal: 5,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFFFBF8EF)
                : white,
            borderRadius: BorderRadius.circular(19),
            border: Border.all(
              color: isSelected
                  ? gold
                  : const Color(0xFFE7E0D3),
              width: isSelected ? 1.8 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: navy.withValues(alpha: 0.055),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                width: 39,
                height: 39,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1E9D8),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: gold,
                  size: 23,
                ),
              ),
              const SizedBox(height: 11),
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 9,
                  color: deepBlue,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 5),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: isSelected ? 25 : 0,
                height: 3,
                decoration: BoxDecoration(
                  color: gold,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    String message;

    if (searchQuery.isNotEmpty) {
      message = 'Tugas tidak ditemukan';
    } else if (selectedTaskFilter == 'Belum Selesai') {
      message = 'Tidak ada tugas yang belum selesai';
    } else if (selectedTaskFilter == 'Selesai') {
      message = 'Belum ada tugas yang selesai';
    } else {
      message = 'Belum ada tugas';
    }

    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: const BoxDecoration(
              color: Color(0xFFF1E9D8),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              color: gold,
              size: 32,
            ),
          ),
          const SizedBox(height: 13),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tambahkan tugas kuliahmu di sini.',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // KARTU TUGAS MODERN PREMIUM
  Widget _taskCard(Task task) {
    final bool completed = task.isCompleted;

    final Color statusColor = completed
        ? const Color(0xFF58705A)
        : const Color(0xFF9A7430);

    final Color statusBackground = completed
        ? const Color(0xFFE8EFE6)
        : const Color(0xFFFAF2DF);

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: const Color(0xFFE9E3D8),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.065),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(21),
        child: InkWell(
          borderRadius: BorderRadius.circular(21),
          onTap: () {
            openTaskDetail(task);
          },
          child: Row(
            children: [
              Container(
                width: 5,
                height: 125,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      gold,
                      Color(0xFFE9D8A9),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(21),
                    bottomLeft: Radius.circular(21),
                  ),
                ),
              ),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    13, 15, 13, 15,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 45,
                            height: 45,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF172638),
                                  Color(0xFF30465D),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius:
                                  BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: navy.withValues(alpha: 0.15),
                                  blurRadius: 7,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Icon(
                              completed
                                  ? Icons.task_alt_rounded
                                  : Icons.menu_book_rounded,
                              color: gold,
                              size: 23,
                            ),
                          ),

                          const SizedBox(width: 11),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'MATA KULIAH',
                                  style: TextStyle(
                                    color: Color(0xFF9A875C),
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  task.subject,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: navy,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  task.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: deepBlue.withValues(
                                      alpha: 0.75,
                                    ),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    decoration: completed
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 5),

                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: navy.withValues(alpha: 0.35),
                            size: 15,
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      Container(
                        height: 1,
                        color: const Color(0xFFF0ECE4),
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: ivory,
                                borderRadius:
                                    BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.calendar_month_rounded,
                                    color: Color(0xFF9A875C),
                                    size: 14,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      formatDeadline(task.deadline),
                                      maxLines: 1,
                                      overflow:
                                          TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: deepBlue,
                                        fontSize: 10,
                                        fontWeight:
                                            FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(width: 9),

                          Container(
                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: statusBackground,
                              borderRadius:
                                  BorderRadius.circular(10),
                              border: Border.all(
                                color: statusColor.withValues(
                                  alpha: 0.15,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  completed
                                      ? Icons.check_circle_rounded
                                      : Icons.schedule_rounded,
                                  color: statusColor,
                                  size: 12,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  completed
                                      ? 'Selesai'
                                      : 'Belum Selesai',
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
