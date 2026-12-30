import 'package:flutter/material.dart';
import '../data.dart';
import '../util.dart';
import 'statement.dart';

class EmployeesPage extends StatefulWidget {
  const EmployeesPage({super.key});
  @override
  State<EmployeesPage> createState() => _EmployeesPageState();
}

class _EmployeesPageState extends State<EmployeesPage> {
  List<Rec>? list;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final r = await fetch('employees', orderBy: 'name');
    if (mounted) setState(() => list = r);
  }

  Future<void> open([Rec? e]) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => EmployeeFormPage(emp: e)));
    load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الموظفون')),
      floatingActionButton: FloatingActionButton.extended(
          onPressed: () => open(), icon: const Icon(Icons.person_add), label: const Text('موظف جديد')),
      body: list == null
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 90),
              itemCount: list!.length,
              itemBuilder: (_, i) {
                final e = list![i];
                final active = e['active'] != false;
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(child: Text('${e['name']}'.isEmpty ? '?' : '${e['name']}'[0])),
                    title: Text('${e['name']}${active ? '' : ' (موقوف)'}'),
                    subtitle: Text('${e['job_title'] ?? ''} • ${permLabels[e['permission']] ?? ''}\n${e['phone'] ?? ''}'),
                    isThreeLine: true,
                    trailing: IconButton(
                      tooltip: 'كشف الحساب',
                      icon: const Icon(Icons.account_balance_wallet),
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => StatementPage(
                                  isCustomer: false, id: e['id'] as String, name: '${e['name']}', phone: e['phone']))),
                    ),
                    onTap: () => open(e),
                  ),
                );
              },
            ),
    );
  }
}

class EmployeeFormPage extends StatefulWidget {
  final Rec? emp;
  const EmployeeFormPage({super.key, this.emp});
  @override
  State<EmployeeFormPage> createState() => _EmployeeFormPageState();
}

class _EmployeeFormPageState extends State<EmployeeFormPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final job = TextEditingController();
  String perm = 'read';
  bool active = true, saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.emp;
    if (e != null) {
      name.text = '${e['name']}';
      phone.text = '${e['phone'] ?? ''}';
      email.text = '${e['email'] ?? ''}';
      job.text = '${e['job_title'] ?? ''}';
      perm = '${e['permission']}';
      active = e['active'] != false;
    }
  }

  Future<void> save() async {
    if (name.text.trim().isEmpty) {
      snack(context, 'أدخل اسم الموظف');
      return;
    }
    setState(() => saving = true);
    final body = {
      'name': name.text.trim(),
      'phone': phone.text.trim(),
      'email': email.text.trim().isEmpty ? null : email.text.trim().toLowerCase(),
      'job_title': job.text.trim(),
      'permission': perm,
      'active': active,
    };
    try {
      if (widget.emp == null) {
        await db.from('employees').insert(body);
      } else {
        await db.from('employees').update(body).eq('id', widget.emp!['id']);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => saving = false);
        snack(context, 'تعذر الحفظ: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.emp == null ? 'موظف جديد' : 'تعديل موظف')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')),
        const SizedBox(height: 12),
        TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الهاتف (واتساب)')),
        const SizedBox(height: 12),
        TextField(
            controller: job,
            decoration: const InputDecoration(labelText: 'المسمى الوظيفي (مثال: موظف تحصيل)')),
        const SizedBox(height: 12),
        TextField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            textDirection: TextDirection.ltr,
            decoration: const InputDecoration(
                labelText: 'بريد الدخول للتطبيق (اتركه فارغاً إذا لا يستخدم التطبيق)')),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: perm,
          decoration: const InputDecoration(labelText: 'الصلاحية'),
          items: permLabels.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
          onChanged: (v) => setState(() => perm = v ?? perm),
        ),
        SwitchListTile(title: const Text('الحساب نشط'), value: active, onChanged: (v) => setState(() => active = v)),
        const SizedBox(height: 12),
        SizedBox(
            height: 48,
            child: FilledButton.icon(onPressed: saving ? null : save, icon: const Icon(Icons.save), label: const Text('حفظ'))),
      ]),
    );
  }
}
