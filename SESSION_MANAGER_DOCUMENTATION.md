# 📋 Session Manager Implementation Documentation

## 📌 Overview
Dokumentasi lengkap tentang implementasi Session Manager di aplikasi Authentication Flutter menggunakan `SharedPreferences`.

---

## 🎯 Apa itu Session Manager?

**Session Manager** adalah sistem untuk mengelola data pengguna yang sedang login (session) di aplikasi lokal menggunakan `SharedPreferences`. Session digunakan untuk:
- Menyimpan informasi user yang sedang login
- Mengecek apakah user sudah login saat app dijalankan
- Menyediakan data user untuk ditampilkan di halaman
- Logout dan menghapus session

---

## 📁 File-File yang Menggunakan Session Manager

### 1. **session_manage.dart** ⭐ (Core Session Manager)
Lokasi: `lib/session_manage.dart`

**Fungsi Utama:**
- Menyimpan dan mengambil data session dari SharedPreferences
- Mengelola login/logout state
- Tracking waktu login dan aktivitas

**Methods Penting:**

```dart
// Simpan session pengguna (saat login/register)
static Future<void> saveUserSession(
  String username, {
  String? email,
  String? fullName,
}) async { ... }

// Ambil data user
static Future<String?> getUsername() async { ... }
static Future<String?> getEmail() async { ... }
static Future<String?> getFullName() async { ... }
static Future<DateTime?> getLoginTime() async { ... }

// Cek apakah user login
static Future<bool> isLoggedIn() async { ... }

// Logout dan hapus session
static Future<void> logout() async { ... }

// Ambil semua data session
static Future<Map<String, dynamic>> getSessionData() async { ... }

// Cek apakah session masih valid
static Future<bool> isSessionValid({Duration maxAge}) async { ... }

// Update waktu akses terakhir
static Future<void> updateLastAccessTime() async { ... }
```

**Keys yang Disimpan di SharedPreferences:**
- `username` - Username pengguna
- `email` - Email pengguna
- `full_name` - Nama lengkap pengguna
- `is_logged_in` - Status login (boolean)
- `login_time` - Waktu login (DateTime string)
- `session_token` - Token session (untuk backend integration)
- `last_access_time` - Waktu akses terakhir

---

### 2. **main.dart** 🏠 (App Entry Point)
Lokasi: `lib/main.dart`

**Fungsi Session Manager di sini:**
- Mengecek status login saat app start
- Menampilkan loading indicator sambil cek session
- Routing ke HomePage jika sudah login, LoginPage jika belum
- Update last access time

**Kode Penting:**
```dart
Future<Widget> _getHome() async {
  // ✅ Panggil SessionManage untuk cek apakah user login
  bool loggedIn = await SessionManage.isLoggedIn();
  
  // ✅ Update last access time
  if (loggedIn) {
    await SessionManage.updateLastAccessTime();
  }
  
  // ✅ Return halaman sesuai status
  return loggedIn ? const HomePage() : const LoginPage();
}
```

**Proses:**
1. App startup → cek session
2. Jika session valid → tampilkan HomePage
3. Jika session tidak valid → tampilkan LoginPage
4. Update waktu akses untuk tracking

---

### 3. **login_page.dart** 🔐 (Login Process)
Lokasi: `lib/login_page.dart`

**Fungsi Session Manager di sini:**
- Menyimpan session saat user login berhasil
- Menyimpan informasi user untuk digunakan di HomePage

**Kode Penting:**
```dart
void _login() async {
  // ... validasi input ...
  
  if (username == 'admin' && password == '12345') {
    // ✅ SIMPAN SESSION menggunakan SessionManage
    await SessionManage.saveUserSession(
      username,
      email: 'admin@example.com',
      fullName: 'Admin User',
    );
    
    // ✅ Navigasi ke HomePage
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomePage()),
    );
  }
}
```

**Login Flow:**
1. User input username & password
2. Validasi kredensial
3. ✅ **SIMPAN SESSION via `saveUserSession()`**
4. Navigasi ke HomePage
5. Data user tersimpan di local storage

---

### 4. **home_page.dart** 🎨 (Display User Info)
Lokasi: `lib/home_page.dart`

**Fungsi Session Manager di sini:**
- Mengambil data user dari session
- Menampilkan user info di header
- Logout dan menghapus session

**Kode Penting:**
```dart
@override
void initState() {
  super.initState();
  _getUserInfo(); // Ambil data user saat page load
}

Future<void> _getUserInfo() async {
  // ✅ Ambil data user dari SessionManage
  final username = await SessionManage.getUsername() ?? 'Unknown';
  final email = await SessionManage.getEmail() ?? 'No email';
  final fullName = await SessionManage.getFullName() ?? 'Unknown User';
  final loginTime = await SessionManage.getLoginTime();
  
  // ✅ Update state untuk tampilkan data
  setState(() {
    _username = username;
    _email = email;
    _fullName = fullName;
    _isLoading = false;
  });
}

void _logout() async {
  // ✅ HAPUS SESSION
  await SessionManage.logout();
  
  // ✅ Navigasi ke LoginPage
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => const LoginPage()),
  );
}
```

**User Info Display:**
- Username
- Email
- Full Name
- Login Time
- Session Information Card

---

### 5. **register_page.dart** 📝 (User Registration)
Lokasi: `lib/register_page.dart`

**Fungsi Session Manager di sini:**
- Auto-login user setelah registrasi berhasil
- Menyimpan data user baru ke session

**Kode Penting:**
```dart
void _register() async {
  // ... validasi input ...
  
  try {
    // Simpan user ke database
    user newUser = user(username: username, password: password);
    await DBHelper().insertUser(newUser);
    
    // ✅ AUTO-LOGIN: Simpan session pengguna
    await SessionManage.saveUserSession(
      username,
      email: email,
      fullName: fullName,
    );
    
    // ✅ Navigasi ke HomePage (sudah login)
    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
  } catch (e) {
    // Handle error
  }
}
```

**Registration Flow:**
1. User isi data registrasi
2. Validasi input
3. Simpan ke database
4. ✅ **AUTO-LOGIN via `saveUserSession()`**
5. Navigasi langsung ke HomePage

---

## 🔄 Data Flow Diagram

```
┌─────────────────────────────────────────────────┐
│         APP START (main.dart)                   │
│  - Check: SessionManage.isLoggedIn()            │
└──────────────┬──────────────────────────────────┘
               │
        ┌──────┴──────┐
        │             │
    ✅ YES         ❌ NO
    (Login)      (Not Login)
        │             │
        ↓             ↓
    ┌────────┐   ┌──────────┐
    │ HOME   │   │  LOGIN   │
    │ PAGE   │   │  PAGE    │
    └────────┘   └──────────┘
        │             │
        │        ┌────┴─────┬──────────┐
        │        │           │          │
        │    ✅LOGIN    📝REGISTER   ❌ERROR
        │        │           │
        │        └────┬──────┘
        │             │
        │    ✅ saveUserSession()
        │             │
        │             ↓
        │        ┌──────────┐
        │        │ HOME     │
        │        │ PAGE     │
        │        └──────────┘
        │             │
        │        ┌────┴─────────────┐
        │        │                  │
        │    View Info        ❌ LOGOUT
        │    (from session)        │
        │                    ✅ SessionManage.logout()
        │                          │
        │                          ↓
        │                      ┌──────────┐
        └──────────────────────→ LOGIN    │
                                │ PAGE    │
                                └──────────┘
```

---

## 💾 SharedPreferences Data Storage

**Data yang disimpan di local storage:**

```json
{
  "username": "admin",
  "email": "admin@example.com",
  "full_name": "Admin User",
  "is_logged_in": true,
  "login_time": "2025-11-18 10:30:45.123456",
  "last_access_time": "2025-11-18 10:45:30.654321",
  "session_token": "token_value_here"
}
```

---

## 🔐 Session Management Methods

### Menyimpan Session
```dart
// Saat login
await SessionManage.saveUserSession(
  'admin',
  email: 'admin@example.com',
  fullName: 'Admin User',
);
```

### Mengambil Data Session
```dart
// Ambil username
String? username = await SessionManage.getUsername();

// Ambil email
String? email = await SessionManage.getEmail();

// Ambil full name
String? fullName = await SessionManage.getFullName();

// Ambil login time
DateTime? loginTime = await SessionManage.getLoginTime();

// Ambil semua data
Map<String, dynamic> sessionData = await SessionManage.getSessionData();
```

### Mengecek Login Status
```dart
// Cek apakah user login
bool isLoggedIn = await SessionManage.isLoggedIn();

// Cek apakah session valid (dengan timeout)
bool isValid = await SessionManage.isSessionValid(
  maxAge: Duration(days: 7),
);
```

### Logout
```dart
// Hapus semua session data
await SessionManage.logout();
```

---

## 🎯 Use Cases

### Use Case 1: User Login
```
1. User buka app
2. main.dart cek: SessionManage.isLoggedIn() = false
3. Tampilkan LoginPage
4. User isi username & password
5. Click Login button
6. Validasi credentials
7. SessionManage.saveUserSession() → simpan session
8. Navigate ke HomePage
9. HomePage load: _getUserInfo() → ambil data dari session
10. Display user info di UI
```

### Use Case 2: User Register
```
1. User click "Daftar di sini" di LoginPage
2. Buka RegisterPage
3. User isi: nama lengkap, email, username, password
4. Click Daftar button
5. Validasi input
6. Simpan user ke database
7. SessionManage.saveUserSession() → auto-login
8. Navigate ke HomePage (sudah login)
9. HomePage menampilkan user info dari session
```

### Use Case 3: App Restart dengan Active Session
```
1. User sudah login sebelumnya
2. Close app dan buka kembali
3. main.dart cek: SessionManage.isLoggedIn() = true
4. Langsung tampilkan HomePage
5. HomePage load data user dari session
6. User bisa langsung pakai app tanpa login lagi
```

### Use Case 4: Logout
```
1. User di HomePage
2. Click logout button
3. Dialog confirm logout
4. Click "Logout"
5. SessionManage.logout() → hapus semua session data
6. Navigate ke LoginPage
7. Session kosong, user harus login lagi
```

---

## ⚙️ Konfigurasi & Setting

### Import SessionManage
```dart
import 'session_manage.dart';
```

### Dependencies (pubspec.yaml)
```yaml
dependencies:
  flutter:
    sdk: flutter
  shared_preferences: ^2.5.3
```

---

## 🐛 Debugging Session

Untuk melihat apa yang tersimpan di session:
```dart
// Di HomePage atau tempat manapun
Map<String, dynamic> sessionData = await SessionManage.getSessionData();
print('Session Data: $sessionData');
```

Output:
```
Session Data: {
  username: admin,
  email: admin@example.com,
  fullName: Admin User,
  isLoggedIn: true,
  loginTime: 2025-11-18 10:30:45.123456
}
```

---

## ✅ Summary

| File | Fungsi | Methods yang Dipakai |
|------|--------|---------------------|
| **session_manage.dart** | Core session management | saveUserSession(), getUsername(), getEmail(), getFullName(), getLoginTime(), isLoggedIn(), logout(), getSessionData() |
| **main.dart** | Check session saat app start | isLoggedIn(), updateLastAccessTime() |
| **login_page.dart** | Save session saat login | saveUserSession() |
| **home_page.dart** | Display user info & logout | getUsername(), getEmail(), getFullName(), getLoginTime(), logout() |
| **register_page.dart** | Auto-login setelah register | saveUserSession() |

---

## 📚 Best Practices

1. **Selalu cek session saat app start** - Gunakan FutureBuilder di main.dart
2. **Simpan session setelah login/register** - Gunakan `saveUserSession()`
3. **Ambil data dari session, bukan hardcode** - Gunakan getter methods
4. **Logout dan clear session** - Gunakan `logout()` untuk security
5. **Validasi session sebelum akses protected pages** - Gunakan `isLoggedIn()`
6. **Track waktu login & akses** - Gunakan login_time dan last_access_time untuk analytics

---

**Created:** November 18, 2025  
**Version:** 1.0  
**Status:** ✅ Complete Implementation
