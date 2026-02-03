import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_bottom_nav.dart';
import '../models/account.dart';
import '../services/account_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Account> _accounts = [];
  Account? _current;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  Future<void> _loadAccounts() async {
    await AccountService.instance.ensureDefaultAccount();
    final accounts = await AccountService.instance.getAccounts();
    final current = await AccountService.instance.getCurrentAccount();
    setState(() {
      _accounts = accounts;
      _current = current;
      _loading = false;
    });
  }

  Future<void> _setCurrent(String id) async {
    await AccountService.instance.setCurrentAccount(id);
    await _loadAccounts();
  }

  Future<void> _onEditProfile() async {
    final res = await Navigator.pushNamed(context, '/edit_profile');
    if (res == true) await _loadAccounts();
  }

  Future<void> _onAddAccount() async {
    final res = await Navigator.pushNamed(context, '/add_account');
    if (res == true) await _loadAccounts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Profile',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: const Color(0xFF6366F1).withOpacity(0.1),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF6366F1).withOpacity(0.2),
                            spreadRadius: 5,
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.person,
                        size: 60,
                        color: Color(0xFF6366F1),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      _current?.name ?? 'Unknown',
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _current?.email ?? '',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Accounts',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._accounts.map((a) {
                      final active = _current?.id == a.id;
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          title: Text(a.name,
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600)),
                          subtitle: Text(a.email, style: GoogleFonts.poppins()),
                          trailing: active
                              ? Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.green[50],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text('Active',
                                      style: GoogleFonts.poppins(
                                          color: Colors.green)),
                                )
                              : TextButton(
                                  onPressed: () => _setCurrent(a.id),
                                  child: const Text('Switch'),
                                ),
                        ),
                      );
                    }),
                    const SizedBox(height: 16),
                    CustomButton(
                      text: 'Edit Profile',
                      onPressed: _onEditProfile,
                    ),
                    const SizedBox(height: 16),
                    CustomButton(
                      text: 'Add Account',
                      onPressed: _onAddAccount,
                      backgroundColor: Colors.white,
                      textColor: const Color(0xFF6366F1),
                      isOutlined: true,
                    ),
                    const SizedBox(height: 16),
                    CustomButton(
                      text: 'Sign Out',
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/sign_in');
                      },
                      backgroundColor: Colors.red[50],
                      textColor: Colors.red,
                    ),
                  ],
                ),
              ),
      ),
      bottomNavigationBar: const CustomBottomNav(currentIndex: 2),
    );
  }
}
