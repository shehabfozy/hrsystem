import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/user.dart';
import '../models/user_role.dart';
import '../models/leave_request.dart';
import 'leave_request_screen.dart';
import 'exit_permit_screen.dart';
import 'request_detail_screen.dart';
import 'management_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import '../utils/pdf_service.dart';
import 'package:intl/intl.dart' as intl;

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  RequestStatus? _selectedStatus;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final user = provider.currentUser;

    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة التحكم'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'طلبات الإجازة', icon: Icon(Icons.beach_access)),
                  Tab(text: 'أذونات الخروج', icon: Icon(Icons.exit_to_app)),
                ],
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
              ),
              _buildFilterRow(),
            ],
          ),
        ),
      ),
      drawer: _buildDrawer(context, user),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildLeaveRequestsList(provider),
          _buildExitPermitsList(provider),
        ],
      ),
      floatingActionButton: user.role == UserRole.employee
          ? FloatingActionButton.extended(
              onPressed: _showRequestTypePicker,
              label: const Text('طلب جديد'),
              icon: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildFilterRow() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: const Color.fromARGB(255, 240, 237, 237).withOpacity(0.1),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _filterChip(null, 'الكل'),
          _filterChip(RequestStatus.pending, 'قيد الانتظار'),
          _filterChip(RequestStatus.approvedBySupervisor, 'موافقة المشرف'),
          _filterChip(RequestStatus.approvedByManager, 'مقبول نهائياً'),
          _filterChip(RequestStatus.rejected, 'مرفوض'),
        ],
      ),
    );
  }

  Widget _filterChip(RequestStatus? status, String label) {
    final isSelected = _selectedStatus == status;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.indigo : Colors.white,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        selected: isSelected,
        onSelected: (selected) {
          setState(() => _selectedStatus = selected ? status : null);
        },
        selectedColor: Colors.white,
        backgroundColor: Colors.white.withOpacity(0.15),
        showCheckmark: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? Colors.white : Colors.white38,
            width: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, User user) {
    final provider = context.read<AppProvider>();
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(user.name),
            accountEmail: Text(user.role.nameArabic),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 40, color: Colors.indigo),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('لوحة التحكم'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('الملف الشخصي'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
          if (user.role == UserRole.admin)
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('إدارة النظام'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ManagementScreen(),
                  ),
                );
              },
            ),
          if (user.role == UserRole.admin)
            ListTile(
              leading: const Icon(Icons.business),
              title: const Text('إعدادات الشركة'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingsScreen(),
                  ),
                );
              },
            ),
          ListTile(
            leading: const Icon(Icons.summarize),
            title: const Text('طباعة ملخص طلباتي'),
            onTap: () {
              Navigator.pop(context);
              final leaves = provider.leaveRequests
                  .where((r) => r.employeeId == user.id)
                  .toList();
              final exits = provider.exitPermitRequests
                  .where((r) => r.employeeId == user.id)
                  .toList();
              PdfService.generateEmployeeSummaryPdf(
                user.name,
                leaves,
                exits,
                provider.companySettings,
              );
            },
          ),
          const Spacer(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'تسجيل الخروج',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () => context.read<AppProvider>().logout(),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _showRequestTypePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'اختر نوع الطلب',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.beach_access)),
              title: const Text('طلب إجازة'),
              subtitle: const Text('سنوية، مرضية، اضطرارية'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LeaveRequestScreen(),
                  ),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.exit_to_app)),
              title: const Text('إذن خروج مباشر'),
              subtitle: const Text('خروج مؤقت أثناء العمل'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ExitPermitScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaveRequestsList(AppProvider provider) {
    var requests = provider.getFilteredLeaves();
    if (_selectedStatus != null) {
      requests = requests.where((r) => r.status == _selectedStatus).toList();
    }

    return Column(
      children: [
        if (provider.currentUser?.role != UserRole.employee)
          _buildStatsHeader(requests),
        Expanded(
          child: requests.isEmpty
              ? const Center(child: Text('لا توجد طلبات إجازة حالياً'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final request = requests[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(
                          '${request.employeeName} - ${request.type}',
                        ),
                        subtitle: Text(
                          'من: ${intl.DateFormat('yyyy-MM-dd').format(request.startDate)}\nإلى: ${intl.DateFormat('yyyy-MM-dd').format(request.endDate)}',
                        ),
                        trailing: _buildStatusChip(request.status),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                RequestDetailScreen(leaveRequest: request),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildExitPermitsList(AppProvider provider) {
    var requests = provider.getFilteredExits();
    if (_selectedStatus != null) {
      requests = requests.where((r) => r.status == _selectedStatus).toList();
    }

    return Column(
      children: [
        if (provider.currentUser?.role != UserRole.employee)
          _buildStatsHeader(requests),
        Expanded(
          child: requests.isEmpty
              ? const Center(child: Text('لا توجد أذونات خروج حالياً'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final request = requests[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(request.employeeName),
                        subtitle: Text(
                          'التاريخ: ${intl.DateFormat('yyyy-MM-dd').format(request.date)}\nالوقت: ${request.startTime} - ${request.endTime}',
                        ),
                        trailing: _buildStatusChip(request.status),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                RequestDetailScreen(exitRequest: request),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildStatsHeader(List<dynamic> requests) {
    final pending = requests
        .where((r) => r.status == RequestStatus.pending)
        .length;
    final approved = requests
        .where((r) => r.status == RequestStatus.approvedByManager)
        .length;

    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.indigo.withOpacity(0.05),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem('الإجمالي', requests.length.toString(), Colors.indigo),
          _statItem('قيد الانتظار', pending.toString(), Colors.orange),
          _statItem('مقبول', approved.toString(), Colors.green),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildStatusChip(RequestStatus status) {
    Color color;
    switch (status) {
      case RequestStatus.pending:
        color = Colors.orange;
        break;
      case RequestStatus.approvedBySupervisor:
        color = Colors.blue;
        break;
      case RequestStatus.approvedByManager:
        color = Colors.green;
        break;
      case RequestStatus.rejected:
        color = Colors.red;
        break;
    }

    return Chip(
      label: Text(
        status.nameArabic,
        style: const TextStyle(color: Colors.white, fontSize: 10),
      ),
      backgroundColor: color,
      padding: EdgeInsets.zero,
    );
  }
}
