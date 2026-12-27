import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../models/event_model.dart';
import '../../state/app_state.dart';

class RegisterScreen extends StatefulWidget {
  final UserRole initialRole;
  const RegisterScreen({super.key, this.initialRole = UserRole.student});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late UserRole _role;
  final _nameCtrl = TextEditingController();
  final _idCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String _selectedCampus = 'UiTM Shah Alam';

  final List<String> _campuses = [
    'UiTM Shah Alam',
    'UiTM Puncak Alam',
    'UiTM Puncak Perdana',
    'UiTM Melaka (Jasin)',
    'UiTM Johor (Segamat)',
  ];

  @override
  void initState() {
    super.initState();
    _role = widget.initialRole;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _idCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _handleRegister() {
    if (_nameCtrl.text.trim().isEmpty || _emailCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in your name and email address.'),
          backgroundColor: AppColors.rose,
        ),
      );
      return;
    }
    AppStateScope.of(context).register(
      role: _role,
      name: _nameCtrl.text,
      id: _idCtrl.text,
      email: _emailCtrl.text,
      campus: _selectedCampus,
    );
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final isStudent = _role == UserRole.student;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: Text(isStudent ? 'Create Account' : 'Register Organiser'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<UserRole>(
              segments: const [
                ButtonSegment(
                  value: UserRole.student,
                  label: Text('Student'),
                  icon: Icon(Icons.school_outlined, size: 18),
                ),
                ButtonSegment(
                  value: UserRole.organiser,
                  label: Text('Organiser'),
                  icon: Icon(Icons.groups_outlined, size: 18),
                ),
              ],
              selected: {_role},
              onSelectionChanged: (s) => setState(() => _role = s.first),
              style: ButtonStyle(
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const SizedBox(height: 20),

            _label(isStudent ? 'Full Name' : 'Club / Organisation Name'),
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                hintText: isStudent
                    ? 'Enter your full name'
                    : 'Enter club or society name',
              ),
            ),
            const SizedBox(height: 14),

            _label(isStudent ? 'UiTM Student ID' : 'Organiser / Advisor ID'),
            TextField(
              controller: _idCtrl,
              decoration: InputDecoration(
                hintText: isStudent ? 'e.g. 2024123456' : 'e.g. UITM-ORG-001',
              ),
            ),
            const SizedBox(height: 14),

            _label(isStudent ? 'UiTM Email' : 'Official UiTM Email'),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: isStudent
                    ? 'e.g. 2024123456@student.uitm.edu.my'
                    : 'e.g. clubname@uitm.edu.my',
              ),
            ),
            const SizedBox(height: 14),

            _label('Campus'),
            DropdownButtonFormField<String>(
              value: _selectedCampus,
              items: _campuses
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedCampus = v);
              },
            ),
            const SizedBox(height: 14),

            _label('Password'),
            TextField(
              controller: _passCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                hintText: 'Create a password (min. 8 characters)',
              ),
            ),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: _handleRegister,
              child: Text(
                isStudent ? 'Create Account' : 'Create Organiser Account',
              ),
            ),
            const SizedBox(height: 14),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  isStudent
                      ? 'Already have an account? '
                      : 'Already registered? ',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Text(
                    'Sign In',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      );
}
