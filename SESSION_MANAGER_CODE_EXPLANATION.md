# 📍 Session Manager Implementation - Detailed Code Explanation

## 1️⃣ session_manage.dart - Core Session Management

### Overview
```dart
import 'package:shared_preferences/shared_preferences.dart';

class SessionManage {
  // Constants untuk keys SharedPreferences
  static const String keyUsername = 'username';
  static const String keyEmail = 'email';
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyLoginTime = 'login_time';
  static const String keyFullName = 'full_name';
  // ... lebih banyak keys ...
}
```

### Method 1: Simpan Session
```dart
/// Saat user LOGIN atau REGISTER
/// Panggil method ini untuk simpan data user
static Future<void> saveUserSession(
  String username, {
  String? email,
  String? fullName,
}) async {
  final prefs = await SharedPreferences.getInstance();
  
  // Simpan data wajib
  await prefs.setString(keyUsername, username);
  await prefs.setBool(keyIsLoggedIn, true);
  await prefs.setString(keyLoginTime, DateTime.now().toString());
  
  // Simpan data optional
  if (email != null) {
    await prefs.setString(keyEmail, email);
  }
  if (fullName != null) {
    await prefs.setString(keyFullName, fullName);
  }
}
```
✅ **Digunakan di:**
- login_page.dart → saat login berhasil
- register_page.dart → setelah registrasi (auto-login)

---

### Method 2-5: Ambil Data Session
```dart
/// Ambil username dari session
/// Return: String atau null jika tidak ada
static Future<String?> getUsername() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(keyUsername);
}

/// Ambil email dari session
static Future<String?> getEmail() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(keyEmail);
}

/// Ambil nama lengkap dari session
static Future<String?> getFullName() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(keyFullName);
}

/// Ambil waktu login dari session
/// Return: DateTime atau null jika tidak ada
static Future<DateTime?> getLoginTime() async {
  final prefs = await SharedPreferences.getInstance();
  final timeStr = prefs.getString(keyLoginTime);
  return timeStr != null ? DateTime.parse(timeStr) : null;
}
```
✅ **Digunakan di:**
- home_page.dart → di method `_getUserInfo()` untuk ambil data user

---

### Method 6: Cek Login Status
```dart
/// Cek apakah user sedang login
/// Return: true jika login, false jika belum/logout
static Future<bool> isLoggedIn() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(keyIsLoggedIn) ?? false;
}
```
✅ **Digunakan di:**
- main.dart → untuk determine halaman saat app start
- Bisa juga di home_page.dart untuk security check

---

### Method 7: Logout
```dart
/// Logout - Hapus SEMUA data session
/// Saat user klik logout, panggil method ini
static Future<void> logout() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear(); // Hapus semua data
}
```
✅ **Digunakan di:**
- home_page.dart → di method `_logout()` saat user logout

---

### Method 8: Ambil Semua Data Session (Debug)
```dart
/// Ambil semua data session dalam Map
/// Berguna untuk debugging atau monitoring
static Future<Map<String, dynamic>> getSessionData() async {
  final prefs = await SharedPreferences.getInstance();
  
  return {
    'username': prefs.getString(keyUsername),
    'email': prefs.getString(keyEmail),
    'fullName': prefs.getString(keyFullName),
    'isLoggedIn': prefs.getBool(keyIsLoggedIn) ?? false,
    'loginTime': prefs.getString(keyLoginTime),
  };
}
```
✅ **Cara pakai untuk debug:**
```dart
// Di terminal/console
Map<String, dynamic> data = await SessionManage.getSessionData();
print('Session: $data');
// Output: Session: {username: admin, email: admin@example.com, ...}
```

---

## 2️⃣ main.dart - Session Check di Startup

### Proses Complete
```dart
import 'package:flutter/material.dart';
import 'home_page.dart';
import 'login_page.dart';
import 'session_manage.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  /// Method ini dipanggil saat app start
  /// Tujuan: tentukan halaman mana yang ditampilkan
  /// based on apakah user sudah login atau belum
  Future<Widget> _getHome() async {
    // ✅ LANGKAH 1: Cek apakah user sudah login
    bool loggedIn = await SessionManage.isLoggedIn();
    
    // ✅ LANGKAH 2: Update last access time untuk tracking
    if (loggedIn) {
      await SessionManage.updateLastAccessTime();
    }
    
    // ✅ LANGKAH 3: Return halaman sesuai status
    return loggedIn ? const HomePage() : const LoginPage();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Authentication App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      // ✅ FutureBuilder: tunggu hasil _getHome()
      home: FutureBuilder<Widget>(
        future: _getHome(),
        builder: (context, snapshot) {
          // Jika masih loading, tampilkan spinner
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    const Text('Checking session...'),
                  ],
                ),
              ),
            );
          }
          // Jika sudah selesai, tampilkan halaman
          else {
            return snapshot.data ?? const LoginPage();
          }
        },
      ),
    );
  }
}
```

**Flow:**
1. App start → `main()` dipanggil
2. `MyApp()` build
3. `FutureBuilder` call `_getHome()`
4. `_getHome()` → `isLoggedIn()` → check session
5. Jika session ada → return HomePage
6. Jika session kosong → return LoginPage
7. User bisa langsung ke halaman sesuai status login

---

## 3️⃣ login_page.dart - Save Session on Login

### Login Method Complete
```dart
import 'package:flutter/material.dart';
import 'home_page.dart';
import 'register_page.dart';
import 'session_manage.dart';

class LoginPage extends StatefulWidget {
  // ...
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  /// Login method - dipanggil saat user klik LOGIN button
  void _login() async {
    // ✅ LANGKAH 1: Ambil input dari user
    String username = _usernameController.text.trim();
    String password = _passwordController.text.trim();

    // ✅ LANGKAH 2: Validasi input
    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua field harus diisi')),
      );
      return;
    }

    setState(() => _isLoading = true);

    // ✅ LANGKAH 3: Simulate delay (biasanya ini adalah HTTP request ke server)
    await Future.delayed(const Duration(seconds: 1));

    // ✅ LANGKAH 4: Validasi kredensial
    // DUMMY DATA: username=admin, password=12345
    if (username == 'admin' && password == '12345') {
      // ✅ LANGKAH 5: LOGIN BERHASIL - SIMPAN SESSION
      await SessionManage.saveUserSession(
        username,
        email: 'admin@example.com',
        fullName: 'Admin User',
      );

      setState(() => _isLoading = false);

      // ✅ LANGKAH 6: Navigasi ke HomePage
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login berhasil!')),
      );
    } else {
      // ❌ LOGIN GAGAL
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Username atau password salah')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Column(
        children: [
          TextField(
            controller: _usernameController,
            decoration: const InputDecoration(labelText: 'Username'),
          ),
          TextField(
            controller: _passwordController,
            decoration: const InputDecoration(labelText: 'Password'),
            obscureText: true,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _isLoading ? null : _login, // ← Panggil _login()
            child: const Text('Login'),
          ),
        ],
      ),
    );
  }
}
```

**Key Point:**
```dart
// Paling penting - simpan session saat login berhasil!
await SessionManage.saveUserSession(
  username,
  email: 'admin@example.com',
  fullName: 'Admin User',
);
```

---

## 4️⃣ home_page.dart - Get & Display Session Data

### Get User Info Method
```dart
import 'package:flutter/material.dart';
import 'session_manage.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Variables untuk simpan data user dari session
  String _username = 'Loading...';
  String _email = 'Loading...';
  String _fullName = 'Loading...';
  String _loginTime = 'Loading...';
  bool _isLoading = true;

  /// Dipanggil saat widget pertama kali di-mount
  @override
  void initState() {
    super.initState();
    _getUserInfo(); // ← Ambil data user dari session
  }

  /// Method untuk ambil data user dari SessionManage
  /// Kemudian update state untuk tampilkan di UI
  Future<void> _getUserInfo() async {
    try {
      // ✅ Ambil semua data dari session
      final username = await SessionManage.getUsername() ?? 'Unknown';
      final email = await SessionManage.getEmail() ?? 'No email';
      final fullName = await SessionManage.getFullName() ?? 'Unknown User';
      final loginTime = await SessionManage.getLoginTime();

      // Format waktu login jadi readable
      String formattedTime = 'Unknown';
      if (loginTime != null) {
        formattedTime =
            '${loginTime.day}/${loginTime.month}/${loginTime.year} ${loginTime.hour}:${loginTime.minute}';
      }

      // ✅ Update state dengan data yang diambil
      setState(() {
        _username = username;
        _email = email;
        _fullName = fullName;
        _loginTime = formattedTime;
        _isLoading = false;
      });
    } catch (e) {
      print('Error: $e');
      setState(() => _isLoading = false);
    }
  }

  /// Method untuk logout
  void _logout() async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Apakah Anda yakin ingin logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                // ✅ LANGKAH 1: Logout dan hapus session
                await SessionManage.logout();

                // ✅ LANGKAH 2: Close dialog
                Navigator.pop(context);

                // ✅ LANGKAH 3: Navigate ke LoginPage
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                );

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Logout berhasil')),
                );
              },
              child: const Text('Logout', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            onPressed: _logout, // ← Panggil _logout()
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  // ✅ Tampilkan data user dari session
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Text('Welcome, $_fullName!'),
                            Text('Username: $_username'),
                            Text('Email: $_email'),
                            Text('Login Time: $_loginTime'),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // ... UI lainnya ...
                ],
              ),
            ),
    );
  }
}
```

**Key Points:**
```dart
// Di initState
_getUserInfo(); // Ambil data saat widget load

// Di _getUserInfo
await SessionManage.getUsername()  // Ambil dari session
await SessionManage.getEmail()
await SessionManage.getFullName()
await SessionManage.getLoginTime()

// Di UI build
Text('$_username') // Tampilkan data yang diambil
```

---

## 5️⃣ register_page.dart - Auto-Login on Register

### Register & Auto-Login
```dart
import 'package:flutter/material.dart';
import 'models/user.dart';
import 'db/db_helper.dart';
import 'session_manage.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  /// Register method - dipanggil saat user klik DAFTAR button
  void _register() async {
    // ✅ LANGKAH 1: Ambil input dari user
    String fullName = _fullNameController.text.trim();
    String email = _emailController.text.trim();
    String username = _usernameController.text.trim();
    String password = _passwordController.text.trim();

    // ✅ LANGKAH 2: Validasi input
    if (fullName.isEmpty || email.isEmpty || username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua field harus diisi')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // ✅ LANGKAH 3: Buat object User dan simpan ke database
      user newUser = user(username: username, password: password);
      await DBHelper().insertUser(newUser);

      // ✅ LANGKAH 4: AUTO-LOGIN - Simpan session tanpa perlu login lagi
      await SessionManage.saveUserSession(
        username,
        email: email,
        fullName: fullName,
      );

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registrasi berhasil! Selamat datang!')),
      );

      // ✅ LANGKAH 5: Navigate ke HomePage (sudah login otomatis)
      Future.delayed(const Duration(seconds: 1), () {
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Column(
        children: [
          TextField(
            controller: _fullNameController,
            decoration: const InputDecoration(labelText: 'Nama Lengkap'),
          ),
          TextField(
            controller: _emailController,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          TextField(
            controller: _usernameController,
            decoration: const InputDecoration(labelText: 'Username'),
          ),
          TextField(
            controller: _passwordController,
            decoration: const InputDecoration(labelText: 'Password'),
            obscureText: true,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _isLoading ? null : _register, // ← Panggil _register()
            child: const Text('Daftar'),
          ),
        ],
      ),
    );
  }
}
```

**Key Point:**
```dart
// Langsung simpan session setelah registrasi
// User tidak perlu login lagi!
await SessionManage.saveUserSession(
  username,
  email: email,
  fullName: fullName,
);

// Navigate ke HomePage - user sudah login
Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
```

---

## 🎯 Summary

| File | Fungsi Utama | Method Session Manager |
|------|-------------|----------------------|
| session_manage.dart | Manage all session operations | saveUserSession, getUsername, getEmail, getFullName, getLoginTime, isLoggedIn, logout |
| main.dart | Check session on app start | isLoggedIn, updateLastAccessTime |
| login_page.dart | Save session on login | saveUserSession |
| home_page.dart | Display user info & logout | getUsername, getEmail, getFullName, getLoginTime, logout |
| register_page.dart | Auto-login on register | saveUserSession |

---

**Status:** ✅ All implementation complete and documented!
