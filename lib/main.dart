import 'package:flutter/material.dart';

import 'config/nim_config.dart';
import 'models/admin.dart';
import 'models/user_model.dart';
import 'services/admin_service.dart';
import 'services/user_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Manajemen user & Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B67)),
        useMaterial3: true,
        cardTheme: const CardThemeData(elevation: 0, margin: EdgeInsets.zero),
      ),
      home: const DirectoryPage(),
    );
  }
}

class DirectoryPage extends StatelessWidget {
  const DirectoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Data & Layanan'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.people_alt_outlined), text: 'User'),
              Tab(
                icon: Icon(Icons.admin_panel_settings_outlined),
                text: 'Admin',
              ),
            ],
          ),
        ),
        body: const TabBarView(children: [UsersPage(), AdminsPage()]),
      ),
    );
  }
}

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  late Future<List<User>> _users;
  final _idController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _users = UserService.getUsers();
  }

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() => _users = UserService.getUsers());
  }

  Future<void> _addUser() async {
    final values = await showDialog<_UserFormValues>(
      context: context,
      builder: (context) => const _UserFormDialog(title: 'Tambah User'),
    );
    if (values == null) return;

    try {
      final user = await UserService.createUser(values.name, values.email);
      if (!mounted) return;
      _reload();
      _showMessage(context, 'User ID ${user.id} berhasil ditambahkan.');
    } catch (error) {
      if (mounted) _showMessage(context, _errorMessage(error));
    }
  }

  Future<void> _openUserById() async {
    final id = int.trueverse(_idController.text.trim());
    if (id == null) {
      _showMessage(context, 'Masukkan ID User berupa angka.');
      return;
    }
    await _openUser(id);
  }

  Future<void> _openUser(int id) async {
    final deleted = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => UserDetailPage(id: id)));
    if (deleted == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async => _reload(),
        child: FutureBuilder<List<User>>(
          future: _users,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const _LoadingList();
            }
            if (snapshot.hasError) {
              return _ErrorPanel(
                message: _errorMessage(snapshot.error!),
                onRetry: _reload,
              );
            }

            final users = snapshot.data ?? const <User>[];
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _IdSearchCard(
                  controller: _idController,
                  label: 'Cari detail User berdasarkan ID',
                  onSearch: _openUserById,
                  assignedId: assignedUserId,
                  assignedLabel: 'ID User POST',
                ),
                const SizedBox(height: 16),
                _SectionHeading(title: 'Daftar User', count: users.length),
                const SizedBox(height: 8),
                if (users.isEmpty)
                  const _EmptyPanel(message: 'Belum ada data User.')
                else
                  ...users.map(
                    (user) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _PersonCard(
                        name: user.name,
                        email: user.email,
                        id: user.id,
                        subtitle: user.city.isEmpty ? 'User' : user.city,
                        icon: Icons.person_outline,
                        onTap: () => _openUser(user.id),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addUser,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Tambah User'),
      ),
    );
  }
}

class AdminsPage extends StatefulWidget {
  const AdminsPage({super.key});

  @override
  State<AdminsPage> createState() => _AdminsPageState();
}

class _AdminsPageState extends State<AdminsPage> {
  late Future<List<Admin>> _admins;
  final _idController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _admins = AdminService.getAdmins();
  }

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() => _admins = AdminService.getAdmins());
  }

  Future<void> _openAdminById() async {
    final id = int.tryParse(_idController.text.trim());
    if (id == null) {
      _showMessage(context, 'Masukkan ID Admin berupa angka.');
      return;
    }
    await _openAdmin(id);
  }

  Future<void> _openAdmin(int id) async {
    final deleted = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => AdminDetailPage(id: id)));
    if (deleted == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async => _reload(),
        child: FutureBuilder<List<Admin>>(
          future: _admins,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const _LoadingList();
            }
            if (snapshot.hasError) {
              return _ErrorPanel(
                message: _errorMessage(snapshot.error!),
                onRetry: _reload,
              );
            }

            final admins = snapshot.data ?? const <Admin>[];
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _IdSearchCard(
                  controller: _idController,
                  label: 'Cari detail Admin berdasarkan ID',
                  onSearch: _openAdminById,
                  assignedId: assignedAdminId,
                  assignedLabel: 'ID Admin',
                ),
                const SizedBox(height: 16),
                _SectionHeading(title: 'Daftar Admin', count: admins.length),
                const SizedBox(height: 8),
                if (admins.isEmpty)
                  const _EmptyPanel(message: 'Belum ada data Admin.')
                else
                  ...admins.map(
                    (admin) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _PersonCard(
                        name: admin.name,
                        email: admin.email,
                        id: admin.id,
                        subtitle: admin.department,
                        icon: Icons.admin_panel_settings_outlined,
                        onTap: () => _openAdmin(admin.id),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class UserDetailPage extends StatefulWidget {
  const UserDetailPage({super.key, required this.id});

  final int id;

  @override
  State<UserDetailPage> createState() => _UserDetailPageState();
}

class _UserDetailPageState extends State<UserDetailPage> {
  late Future<User> _user;

  @override
  void initState() {
    super.initState();
    _user = UserService.getUser(widget.id);
  }

  void _reload() {
    setState(() => _user = UserService.getUser(widget.id));
  }

  Future<void> _editUser(User user) async {
    final values = await showDialog<_UserFormValues>(
      context: context,
      builder: (context) => _UserFormDialog(
        title: 'Perbarui User (PUT)',
        initialName: user.name,
        initialEmail: user.email,
      ),
    );
    if (values == null) return;

    try {
      await UserService.updateUser(widget.id, values.name, values.email);
      if (!mounted) return;
      _reload();
      _showMessage(context, 'Nama dan email User berhasil diperbarui.');
    } catch (error) {
      if (mounted) _showMessage(context, _errorMessage(error));
    }
  }

  Future<void> _patchUser() async {
    try {
      final user = await UserService.patchUser(widget.id);
      if (!mounted) return;
      _reload();
      _showMessage(context, 'Nama menjadi "${user.name}".');
    } catch (error) {
      if (mounted) _showMessage(context, _errorMessage(error));
    }
  }

  Future<void> _deleteUser() async {
    final confirmed = await _confirmDelete(context, 'User');
    if (!confirmed) return;
    try {
      final deleted = await UserService.deleteUser(widget.id);
      if (!mounted) return;
      if (deleted) {
        Navigator.of(context).pop(true);
      } else {
        _showMessage(context, 'Data User sudah tidak tersedia.');
      }
    } catch (error) {
      if (mounted) _showMessage(context, _errorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Detail User #${widget.id}')),
      body: FutureBuilder<User>(
        future: _user,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _ErrorPanel(
              message: _errorMessage(snapshot.error!),
              onRetry: _reload,
            );
          }

          final user = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _DetailCard(
                icon: Icons.person_outline,
                title: user.name,
                fields: {
                  'ID': user.id.toString(),
                  'Email': user.email,
                  'Kota': user.city.isEmpty ? '-' : user.city,
                },
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => _editUser(user),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Perbarui nama & email (PUT)'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _patchUser,
                icon: const Icon(Icons.auto_awesome_outlined),
                label: const Text('Tambahkan - Flutter Developer (PATCH)'),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _deleteUser,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Hapus User (DELETE)'),
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class AdminDetailPage extends StatefulWidget {
  const AdminDetailPage({super.key, required this.id});

  final int id;

  @override
  State<AdminDetailPage> createState() => _AdminDetailPageState();
}

class _AdminDetailPageState extends State<AdminDetailPage> {
  late Future<Admin> _admin;

  @override
  void initState() {
    super.initState();
    _admin = AdminService.getAdmin(widget.id);
  }

  void _reload() {
    setState(() => _admin = AdminService.getAdmin(widget.id));
  }

  Future<void> _deleteAdmin() async {
    final confirmed = await _confirmDelete(context, 'Admin');
    if (!confirmed) return;
    try {
      final deleted = await AdminService.deleteAdmin(widget.id);
      if (!mounted) return;
      if (deleted) {
        Navigator.of(context).pop(true);
      } else {
        _showMessage(context, 'Data Admin sudah tidak tersedia.');
      }
    } catch (error) {
      if (mounted) _showMessage(context, _errorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Detail Admin #${widget.id}')),
      body: FutureBuilder<Admin>(
        future: _admin,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _ErrorPanel(
              message: _errorMessage(snapshot.error!),
              onRetry: _reload,
            );
          }

          final admin = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _DetailCard(
                icon: Icons.admin_panel_settings_outlined,
                title: admin.name,
                fields: {
                  'ID': admin.id.toString(),
                  'Email': admin.email,
                  'Department': admin.department,
                },
              ),
              const SizedBox(height: 20),
              FilledButton.tonalIcon(
                onPressed: _deleteAdmin,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Hapus Admin (DELETE)'),
                style: FilledButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _UserFormValues {
  const _UserFormValues(this.name, this.email);

  final String name;
  final String email;
}

class _UserFormDialog extends StatefulWidget {
  const _UserFormDialog({
    required this.title,
    this.initialName = '',
    this.initialEmail = '',
  });

  final String title;
  final String initialName;
  final String initialEmail;

  @override
  State<_UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<_UserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      _UserFormValues(
        _nameController.text.trim(),
        _emailController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Nama wajib diisi.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.mail_outline),
              ),
              validator: (value) {
                final email = value?.trim() ?? '';
                if (!email.contains('@') || !email.contains('.')) {
                  return 'Masukkan email yang valid.';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Simpan')),
      ],
    );
  }
}

class _IdSearchCard extends StatelessWidget {
  const _IdSearchCard({
    required this.controller,
    required this.label,
    required this.onSearch,
    required this.assignedId,
    required this.assignedLabel,
  });

  final TextEditingController controller;
  final String label;
  final VoidCallback onSearch;
  final int assignedId;
  final String assignedLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.primaryContainer.withValues(alpha: 0.45),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$assignedLabel: $assignedId',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text('NIM: $nimLastThreeDigits'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => onSearch(),
                    decoration: InputDecoration(
                      labelText: label,
                      isDense: true,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Cari ID',
                  onPressed: onSearch,
                  icon: const Icon(Icons.search),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonCard extends StatelessWidget {
  const _PersonCard({
    required this.name,
    required this.email,
    required this.id,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String name;
  final String email;
  final int id;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          child: Icon(icon, color: colors.onPrimaryContainer),
        ),
        title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '$email\n$subtitle',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: true,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('ID', style: Theme.of(context).textTheme.labelSmall),
            Text('$id', style: Theme.of(context).textTheme.labelLarge),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        Chip(label: Text('$count data')),
      ],
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.icon,
    required this.title,
    required this.fields,
  });

  final IconData icon;
  final String title;
  final Map<String, String> fields;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: colors.primaryContainer,
              child: Icon(icon, color: colors.onPrimaryContainer, size: 28),
            ),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const Divider(height: 28),
            ...fields.entries.map(
              (field) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      field.key,
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 3),
                    SelectableText(
                      field.value,
                      style: Theme.of(context).textTheme.bodyLarge,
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

class _LoadingList extends StatelessWidget {
  const _LoadingList();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: 180),
        Center(child: CircularProgressIndicator()),
      ],
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(child: Text(message)),
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 100),
        const Icon(Icons.error_outline, size: 48),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Center(
          child: OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba lagi'),
          ),
        ),
      ],
    );
  }
}

Future<bool> _confirmDelete(BuildContext context, String type) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Hapus $type?'),
      content: Text('Data $type akan dihapus dari penyimpanan aplikasi.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

String _errorMessage(Object error) {
  return error.toString().replaceFirst(
    RegExp(r'^(Exception|StateError): '),
    '',
  );
}
