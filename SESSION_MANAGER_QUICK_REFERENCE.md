# 🎯 Session Manager - Quick Reference

## 📍 Lokasi File & Fungsinya

### 1️⃣ **session_manage.dart** (Core)
**Apa:** Class yang mengelola session user menggunakan SharedPreferences  
**Methods:**
- `saveUserSession(username, email?, fullName?)` - Simpan session saat login/register ✅
- `getUsername()` - Ambil username
- `getEmail()` - Ambil email
- `getFullName()` - Ambil nama lengkap
- `getLoginTime()` - Ambil waktu login
- `isLoggedIn()` - Cek apakah user login
- `logout()` - Logout dan hapus session ❌
- `getSessionData()` - Ambil semua data session
- `isSessionValid()` - Cek session valid
- `updateLastAccessTime()` - Update waktu akses

---

### 2️⃣ **main.dart** (App Entry)
**Apa:** Entry point aplikasi  
**Menggunakan Session Manager untuk:**
1. Cek `SessionManage.isLoggedIn()` saat app start
2. Jika login → tampilkan HomePage
3. Jika belum login → tampilkan LoginPage
4. Update `updateLastAccessTime()` untuk tracking

---

### 3️⃣ **login_page.dart** (Login)
**Apa:** Halaman login user  
**Menggunakan Session Manager untuk:**
1. Saat login berhasil → panggil `SessionManage.saveUserSession()`
2. Simpan username, email, full name ke session
3. Navigasi ke HomePage

```dart
// Saat login berhasil
await SessionManage.saveUserSession(
  username,
  email: 'admin@example.com',
  fullName: 'Admin User',
);
```

---

### 4️⃣ **home_page.dart** (Dashboard)
**Apa:** Halaman utama setelah login  
**Menggunakan Session Manager untuk:**
1. Di `initState()` → panggil `_getUserInfo()`
2. `_getUserInfo()` mengambil data dari session:
   - `getUsername()`
   - `getEmail()`
   - `getFullName()`
   - `getLoginTime()`
3. Menampilkan data user di UI
4. Di logout button → panggil `SessionManage.logout()`
5. Hapus session dan navigasi ke LoginPage

```dart
// Di initState
_getUserInfo() async {
  String? username = await SessionManage.getUsername();
  String? email = await SessionManage.getEmail();
  String? fullName = await SessionManage.getFullName();
  DateTime? loginTime = await SessionManage.getLoginTime();
}

// Di logout
_logout() async {
  await SessionManage.logout();
  Navigator.pushReplacement(...LoginPage...);
}
```

---

### 5️⃣ **register_page.dart** (Sign Up)
**Apa:** Halaman registrasi user baru  
**Menggunakan Session Manager untuk:**
1. Simpan user ke database
2. Langsung `SessionManage.saveUserSession()` → auto-login
3. Navigasi ke HomePage (sudah login tanpa perlu login lagi)

```dart
// Setelah simpan ke database
await SessionManage.saveUserSession(
  username,
  email: email,
  fullName: fullName,
);
```

---

## 🔄 Flow Diagram

```
APP START
   ↓
main.dart: isLoggedIn()?
   ├─ YES → HomePage ← (dari session)
   └─ NO → LoginPage
      ├─ LOGIN ✅ → saveUserSession() → HomePage
      ├─ REGISTER ✅ → saveUserSession() → HomePage
      └─ LOGOUT ❌ → logout() → LoginPage
```

---

## 💾 Data yang Disimpan

SharedPreferences menyimpan:
```
username: "admin"
email: "admin@example.com"
full_name: "Admin User"
is_logged_in: true
login_time: "2025-11-18 10:30:45"
last_access_time: "2025-11-18 10:45:30"
```

---

## ⚡ Workflow Summary

| Aksi | Method yang Dipanggil | Efek |
|------|----------------------|------|
| **App Start** | `isLoggedIn()` | Tentukan halaman (HomePage / LoginPage) |
| **User Login** | `saveUserSession()` | Simpan user data ke local storage |
| **View Profile** | `getUsername(), getEmail(), getFullName()` | Tampilkan user info di HomePage |
| **Check Session** | `getSessionData()` | Lihat apa yang tersimpan |
| **User Logout** | `logout()` | Hapus semua data session |
| **Auto-Login Register** | `saveUserSession()` | Langsung login setelah daftar |

---

## 🔑 3 Operasi Utama

### 1. SIMPAN SESSION
```dart
await SessionManage.saveUserSession(
  'username',
  email: 'email@example.com',
  fullName: 'Full Name',
);
```
**Dipakai di:** login_page.dart, register_page.dart

---

### 2. AMBIL DATA SESSION
```dart
String? username = await SessionManage.getUsername();
String? email = await SessionManage.getEmail();
String? fullName = await SessionManage.getFullName();
DateTime? loginTime = await SessionManage.getLoginTime();
```
**Dipakai di:** home_page.dart (di method `_getUserInfo()`)

---

### 3. LOGOUT / HAPUS SESSION
```dart
await SessionManage.logout();
```
**Dipakai di:** home_page.dart (di method `_logout()`)

---

**Status:** ✅ All errors fixed!  
**Ready to run!** 🚀
