# Laporan Rilis Guyub (v0.2.0+2)

| Sasaran | Perintah | Ukuran hasil | Berjalan? | Masalah yang hanya muncul di rilis | Keterbatasan sasaran ini |
| --- | --- | --- | --- | --- | --- |
| Web | `flutter build web --release --base-href /pbp-studio-243401001/` | 39.9 MB (`main.dart.js` 2.4 MB, `canvaskit` 36.1 MB) | Build berhasil (perlu cek di GitHub Pages setelah push) | `--base-href` harus sama persis dengan nama repository (`/pbp-studio-243401001/`) agar `main.dart.js` tidak 404 | Ukuran unduhan awal besar karena membawa mesin render CanvasKit (~36.1 MB) dan hanya berjalan lewat browser |
| Android | `flutter build apk --release --split-per-abi` | 17.3 MB (`app-arm64-v8a-release.apk`; `armeabi-v7a` 14.7 MB; `x86_64` 18.7 MB) | Build berhasil (belum dipasang/diuji di HP fisik) | Izin `android.permission.INTERNET` hanya ada di manifest `debug`/`profile`, sehingga harus ditambahkan ke `android/app/src/main/AndroidManifest.xml` | Perlu mengizinkan pemasangan dari sumber tidak dikenal saat pasang APK langsung, dan perlu `--split-per-abi` agar ukuran APK kecil |
| Desktop (Windows) | `flutter build windows --release` | - | Tidak (tidak bisa di-build di komputer ini) | `flutter doctor` menunjukkan Visual Studio 2022 dengan beban kerja *Desktop development with C++* belum terpasang di komputer ini; di macOS juga perlu `com.apple.security.network.client` di `Release.entitlements` | Membutuhkan toolchain native OS (Visual Studio C++ di Windows) dan aplikasi hanya berjalan jika seluruh isi folder `Release/` ikut dibawa, bukan hanya berkas `.exe` |

Alamat GitHub Pages: https://hokojons.github.io/pbp-studio-243401001/
