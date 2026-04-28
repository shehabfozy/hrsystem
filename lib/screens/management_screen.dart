import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/user.dart';
import '../models/branch.dart';
import '../models/user_role.dart';
// import 'package:uuid/uuid.dart'; // Removed unused import

class ManagementScreen extends StatefulWidget {
  const ManagementScreen({super.key});

  @override
  State<ManagementScreen> createState() => _ManagementScreenState();
}

class _ManagementScreenState extends State<ManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة النظام'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'الموظفين', icon: Icon(Icons.people)),
            Tab(text: 'الفروع', icon: Icon(Icons.business)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildUsersList(), _buildBranchesList()],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildUsersList() {
    final provider = context.watch<AppProvider>();
    final users = provider.users;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        final branch = provider.branches.firstWhere(
          (b) => b.id == user.branchId,
          orElse: () => Branch(id: '', name: 'غير معروف'),
        );
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _getRoleColor(user.role),
              child: const Icon(Icons.person, color: Colors.white),
            ),
            title: Text(user.name),
            subtitle: Text('${user.role.nameArabic} - ${branch.name}'),
            trailing: const Icon(Icons.edit, size: 20),
            onTap: () => _showAddUserDialog(user: user),
          ),
        );
      },
    );
  }

  Widget _buildBranchesList() {
    final provider = context.watch<AppProvider>();
    final branches = provider.branches;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: branches.length,
      itemBuilder: (context, index) {
        final branch = branches[index];
        return Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.location_on)),
            title: Text(branch.name),
            trailing: const Icon(Icons.edit, size: 20),
            onTap: () => _showAddBranchDialog(branch: branch),
          ),
        );
      },
    );
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return Colors.red;
      case UserRole.supervisor:
        return Colors.blue;
      case UserRole.employee:
        return Colors.green;
    }
  }

  void _showAddDialog() {
    if (_tabController.index == 0) {
      _showAddUserDialog();
    } else {
      _showAddBranchDialog();
    }
  }

  void _showAddUserDialog({User? user}) {
    final nameController = TextEditingController(text: user?.name);
    final emailController = TextEditingController(text: user?.email);
    final passController = TextEditingController(); // Don't show password
    UserRole selectedRole = user?.role ?? UserRole.employee;
    String? selectedBranchId =
        user?.branchId ??
        (context.read<AppProvider>().branches.isNotEmpty
            ? context.read<AppProvider>().branches.first.id
            : null);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(user == null ? 'إضافة موظف' : 'تعديل موظف'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'الاسم'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: 'البريد الإلكتروني',
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                if (user == null)
                  TextField(
                    controller: passController,
                    decoration: const InputDecoration(labelText: 'كلمة المرور'),
                    obscureText: true,
                  ),
                const SizedBox(height: 16),
                DropdownButtonFormField<UserRole>(
                  value: selectedRole,
                  items: UserRole.values
                      .map(
                        (r) => DropdownMenuItem(
                          value: r,
                          child: Text(r.nameArabic),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => selectedRole = v!),
                  decoration: const InputDecoration(labelText: 'الدور'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value:
                      (context.read<AppProvider>().branches.any(
                        (b) => b.id == selectedBranchId,
                      ))
                      ? selectedBranchId
                      : null,
                  items: context
                      .read<AppProvider>()
                      .branches
                      .map(
                        (b) =>
                            DropdownMenuItem(value: b.id, child: Text(b.name)),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => selectedBranchId = v),
                  decoration: const InputDecoration(labelText: 'الفرع'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                final provider = context.read<AppProvider>();
                if (user == null) {
                  provider.addUser(
                    User(
                      id: '', // Will be set by Firebase Auth or generated
                      name: nameController.text,
                      email: emailController.text,
                      role: selectedRole,
                      branchId: selectedBranchId!,
                    ),
                    passController.text,
                  );
                } else {
                  provider.updateUser(
                    User(
                      id: user.id,
                      name: nameController.text,
                      email: emailController.text,
                      role: selectedRole,
                      branchId: selectedBranchId!,
                    ),
                  );
                }
                Navigator.pop(context);
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddBranchDialog({Branch? branch}) {
    final nameController = TextEditingController(text: branch?.name);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(branch == null ? 'إضافة فرع' : 'تعديل فرع'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: 'اسم الفرع'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              final provider = context.read<AppProvider>();
              if (branch == null) {
                provider.addBranch(
                  Branch(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: nameController.text,
                  ),
                );
              } else {
                provider.updateBranch(
                  Branch(id: branch.id, name: nameController.text),
                );
              }
              Navigator.pop(context);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}
