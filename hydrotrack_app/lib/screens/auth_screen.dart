import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_state.dart';
import '../theme/aquapulse_theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool register = false;
  bool obscure = true;
  final name = TextEditingController();
  final email = TextEditingController(text: 'maya.lin@pacific.edu');
  final password = TextEditingController(text: 'ocean2026');
  final goal = TextEditingController(text: '2000');
  String? error;

  Future<void> submit() async {
    setState(() => error = null);
    if (!email.text.contains('@') || password.text.length < 6) {
      setState(
        () => error =
            'Enter a valid university email and a 6-character password.',
      );
      return;
    }
    try {
      if (register) {
        final credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
              email: email.text.trim(),
              password: password.text,
            );
        if (name.text.trim().isNotEmpty) {
          await credential.user?.updateDisplayName(name.text.trim());
        }
        final parsedGoal = int.tryParse(goal.text) ?? 2000;
        if (!mounted) return;
        await context.read<AppState>().setGoal(parsedGoal.clamp(500, 5000));
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );
      }
    } on FirebaseAuthException catch (e) {
      setState(() => error = e.message ?? 'Authentication failed.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AquaPulseColors.mist,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 180,
                decoration: const BoxDecoration(
                  color: Color(0x75A5E9E5),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AquaPulseColors.mist,
                        border: Border.all(
                          color: AquaPulseColors.oceanLight,
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.pets,
                        size: 48,
                        color: AquaPulseColors.oceanDeep,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'AquaPulse',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Text('Your campus hydration companion'),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AquaPulseColors.seafoamPale,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AquaPulseColors.oceanLight),
                ),
                child: Row(
                  children: [
                    _AuthTab(
                      label: 'Sign In',
                      selected: !register,
                      onTap: () => setState(() => register = false),
                    ),
                    _AuthTab(
                      label: 'Create Account',
                      selected: register,
                      onTap: () => setState(() => register = true),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (error != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AquaPulseColors.cream,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AquaPulseColors.creamWarm),
                  ),
                  child: Text(error!),
                ),
              if (register)
                _Field(
                  label: 'Student name',
                  icon: Icons.person,
                  controller: name,
                ),
              _Field(
                label: 'University email',
                icon: Icons.school,
                controller: email,
              ),
              _Field(
                label: 'Password',
                icon: Icons.lock,
                controller: password,
                obscure: obscure,
                suffix: IconButton(
                  icon: Icon(obscure ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => obscure = !obscure),
                ),
              ),
              if (register)
                _Field(
                  label: 'Daily hydration goal (ml)',
                  icon: Icons.water_drop,
                  controller: goal,
                  keyboard: TextInputType.number,
                ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: submit,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: const StadiumBorder(),
                  backgroundColor: AquaPulseColors.ocean,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(register ? 'Create Account' : 'Dive Into Sanctuary'),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AquaPulseColors.seafoamPale,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AquaPulseColors.oceanLight),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.verified_user, color: AquaPulseColors.ocean),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Private student account & offline sync',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Your hydration logs are encrypted per account and cached offline for lecture halls, resyncing automatically.',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthTab extends StatelessWidget {
  const _AuthTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AquaPulseColors.ocean : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AquaPulseColors.oceanDark,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.icon,
    required this.controller,
    this.obscure = false,
    this.suffix,
    this.keyboard,
  });
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final bool obscure;
  final Widget? suffix;
  final TextInputType? keyboard;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            obscureText: obscure,
            keyboardType: keyboard,
            decoration: InputDecoration(
              prefixIcon: Icon(icon),
              suffixIcon: suffix,
              filled: true,
              fillColor: AquaPulseColors.mist,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AquaPulseColors.oceanLight),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
