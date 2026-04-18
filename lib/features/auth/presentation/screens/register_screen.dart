import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../../domain/entities/user_entity.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPassController = TextEditingController();
  final _rollController = TextEditingController();
  bool _obscurePassword = true;
  UserRole _selectedRole = UserRole.student;
  String? _selectedDepartment;
  int? _selectedYear;

  final List<String> _departments = [
    'MBBS', 'BDS', 'Pharmacy', 'Nursing', 'Allied Health Sciences', 'Public Health',
  ];

  void _onRegister() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(AuthSignUpRequested(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
            role: _selectedRole,
            department: _selectedDepartment,
            year: _selectedYear,
            rollNumber: _rollController.text.trim(),
          ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          if (state.user.isTeacher) {
            context.go('/teacher/dashboard');
          } else {
            context.go('/student/home');
          }
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppColors.heroBg),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTopBar(context),
                    const SizedBox(height: 24),
                    _buildTitle(),
                    const SizedBox(height: 28),
                    _buildRoleSelector(),
                    const SizedBox(height: 20),
                    _buildFields(),
                    const SizedBox(height: 28),
                    _buildSubmitButton(),
                    const SizedBox(height: 20),
                    _buildLoginLink(context),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary, size: 20),
        ),
      ],
    );
  }

  Widget _buildTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Create Account',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 26,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Join KMU Digital Practical Notebook',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildRoleSelector() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF30363D)),
      ),
      child: Row(
        children: [
          _roleTab(UserRole.student, 'Student', Icons.school_outlined),
          _roleTab(UserRole.teacher, 'Faculty', Icons.person_outline),
        ],
      ),
    );
  }

  Widget _roleTab(UserRole role, String label, IconData icon) {
    final isSelected = _selectedRole == role;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedRole = role),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.kmuGreen : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: isSelected ? Colors.white : AppColors.textSecondary),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFields() {
    return Column(
      children: [
        _field(id: 'reg_name', controller: _nameController, label: AppStrings.fullName, icon: Icons.person_outline),
        const SizedBox(height: 14),
        _field(id: 'reg_email', controller: _emailController, label: AppStrings.email, icon: Icons.email_outlined, keyboard: TextInputType.emailAddress),
        const SizedBox(height: 14),
        if (_selectedRole == UserRole.student) ...[
          _field(id: 'reg_roll', controller: _rollController, label: AppStrings.rollNumber, icon: Icons.badge_outlined, required: false),
          const SizedBox(height: 14),
          _departmentDropdown(),
          const SizedBox(height: 14),
          _yearDropdown(),
          const SizedBox(height: 14),
        ],
        _passwordField(id: 'reg_password', controller: _passwordController, label: AppStrings.password),
        const SizedBox(height: 14),
        _passwordField(id: 'reg_confirm_password', controller: _confirmPassController, label: AppStrings.confirmPassword, confirm: true),
      ],
    );
  }

  Widget _field({
    required String id,
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboard = TextInputType.text,
    bool required = true,
  }) {
    return TextFormField(
      key: Key(id),
      controller: controller,
      keyboardType: keyboard,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
      validator: required
          ? (v) => (v == null || v.isEmpty) ? AppStrings.fieldRequired : null
          : null,
    );
  }

  Widget _passwordField({
    required String id,
    required TextEditingController controller,
    required String label,
    bool confirm = false,
  }) {
    return TextFormField(
      key: Key(id),
      controller: controller,
      obscureText: _obscurePassword,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: !confirm
            ? IconButton(
                icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              )
            : null,
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return AppStrings.fieldRequired;
        if (!confirm && v.length < 8) return AppStrings.passwordTooShort;
        if (confirm && v != _passwordController.text) return AppStrings.passwordMismatch;
        return null;
      },
    );
  }

  Widget _departmentDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedDepartment,
      dropdownColor: AppColors.bgCard,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
      decoration: const InputDecoration(
        labelText: AppStrings.department,
        prefixIcon: Icon(Icons.business_outlined),
      ),
      items: _departments
          .map((d) => DropdownMenuItem(value: d, child: Text(d)))
          .toList(),
      onChanged: (v) => setState(() => _selectedDepartment = v),
    );
  }

  Widget _yearDropdown() {
    return DropdownButtonFormField<int>(
      value: _selectedYear,
      dropdownColor: AppColors.bgCard,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
      decoration: const InputDecoration(
        labelText: AppStrings.year,
        prefixIcon: Icon(Icons.calendar_today_outlined),
      ),
      items: List.generate(5, (i) => i + 1)
          .map((y) => DropdownMenuItem(value: y, child: Text('Year $y')))
          .toList(),
      onChanged: (v) => setState(() => _selectedYear = v),
    );
  }

  Widget _buildSubmitButton() {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final isLoading = state is AuthLoading;
        return SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: isLoading ? null : _onRegister,
            child: isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                  )
                : const Text(AppStrings.register),
          ),
        );
      },
    );
  }

  Widget _buildLoginLink(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Already have an account? ', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
        TextButton(
          onPressed: () => context.pop(),
          child: const Text('Sign In', style: TextStyle(color: AppColors.kmuGold, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPassController.dispose();
    _rollController.dispose();
    super.dispose();
  }
}
