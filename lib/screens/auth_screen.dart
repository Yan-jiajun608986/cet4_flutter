import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String? _msg;

  Future<void> _submit() async {
    final u = _userCtrl.text.trim();
    final p = _passCtrl.text.trim();
    if (u.isEmpty || p.isEmpty) { setState(() => _msg = '请填写用户名和密码'); return; }
    final db = DatabaseHelper();
    if (_isLogin) {
      final ok = await db.loginUser(u, p);
      if (ok) {
        if (!mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomeScreen(username: u)));
      } else {
        setState(() => _msg = '用户名或密码错误');
      }
    } else {
      if (p != _confirmCtrl.text.trim()) { setState(() => _msg = '两次密码不一致'); return; }
      final ok = await db.registerUser(u, p);
      if (ok) {
        if (!mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomeScreen(username: u)));
      } else {
        setState(() => _msg = '用户名已存在');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF667eea), Color(0xFF764ba2)])),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 15, offset: Offset(0, 3))]),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('📖', style: TextStyle(fontSize: 48)),
                  const Text('四级背单词', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFF4f46e5))),
                  const Text('每天进步一点点', style: TextStyle(fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 24),
                  Row(children: [
                    Expanded(child: _tabBtn('登录', _isLogin, () => setState(() { _isLogin = true; _msg = null; }))),
                    const SizedBox(width: 12),
                    Expanded(child: _tabBtn('注册', !_isLogin, () => setState(() { _isLogin = false; _msg = null; }))),
                  ]),
                  const SizedBox(height: 20),
                  _field('👤 用户名', _userCtrl),
                  const SizedBox(height: 14),
                  _field('🔒 密码', _passCtrl, obscure: true),
                  if (!_isLogin) ...[const SizedBox(height: 14), _field('🔒 确认密码', _confirmCtrl, obscure: true)],
                  if (_msg != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_msg!, style: TextStyle(fontSize: 13, color: _msg!.contains('成功') ? Colors.green : Colors.red))),
                  const SizedBox(height: 20),
                  SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _submit, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4f46e5), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))), child: Text(_isLogin ? '登 录' : '注 册', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabBtn(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(color: active ? const Color(0xFF4f46e5) : const Color(0xFFf3f4f6), borderRadius: BorderRadius.circular(10)),
        child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: active ? Colors.white : const Color(0xFF6b7280))),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {bool obscure = false}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF6b7280))),
      const SizedBox(height: 6),
      TextField(controller: ctrl, obscureText: obscure, decoration: InputDecoration(contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFe5e7eb))), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFe5e7eb))), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF818cf8), width: 2)), hintStyle: const TextStyle(color: Colors.grey))),
    ]);
  }
}
