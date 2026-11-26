# ReCoin

**Tema:** Platform jual sampah anorganik. Pengguna menjual sampah (plastik, kertas, logam, elektronik), petugas menjemput ke rumah, lalu pengguna mendapat **saldo** dan **poin hijau**. Saldo bisa **ditarik ke e-wallet** (GoPay, OVO, DANA, ShopeePay, dll.) dan poin bisa **ditukar jadi voucher belanja**.

**Alasan memilih tema:** Pemilahan sampah rumah tangga masih jarang dilakukan karena orang tidak tahu sampahnya bernilai dan malas membawanya sendiri. ReCoin membuat prosesnya mudah: pilih jenis sampah, jadwalkan penjemputan, dan langsung lihat uang serta poin yang didapat.


## Pemetaan data

| Jenis data | Model | File | Penjelasan |
|---|---|---|---|
| Data utama | `WasteType` | `lib/domain/models/waste_type.dart` | Jenis sampah dengan kategori (Plastik, Kertas, Logam, Elektronik) dan harga per kg |
| Data aksi | `PickupRequest` | `lib/domain/models/pickup_request.dart` | Permintaan penjemputan yang dibuat dari form jual lengkap dengan checklist persiapan (`checkedCount` = bonus poin). Saat selesai (`copyWith`), saldo & poin ikut berubah |
| Data informasi | `EcoInfo` | `lib/domain/models/eco_info.dart` | Tips pemilahan, promo, dan pengumuman |
| Data wallet | `Voucher`, `WithdrawDestination`, `Withdrawal` | `lib/domain/models/voucher.dart`, `withdrawal.dart` | Voucher yang bisa ditukar dengan poin, tujuan penarikan saldo, dan riwayat penarikan |

## Halaman (4 tab dalam satu `NavigationBar`)

1. **Beranda** - saldo & poin (kartu saldo/poin bisa diketuk untuk langsung ke tarik saldo / tukar voucher), harga sampah per kategori terpilih (data utama), dan penjemputan belum selesai (data aksi). Dari sini petugas bisa dilacak. Badge di tab Beranda menunjukkan jumlah penjemputan aktif.
2. **Jual Sampah** - daftar jenis sampah dengan `SegmentedButton` (4 kategori). Tombol *Jual* membuka form: berat, alamat, waktu, dan **Checklist Persiapan Sampah** (`CheckboxListTile`, pertanyaannya menyesuaikan kategori, misalnya sudah dibilas, sudah kering, sudah dipisah). Tiap item yang dicentang memberi **+10 poin bonus** yang masuk saat penjemputan selesai. Lalu *Jadwalkan Penjemputan*.
3. **Saldo** - kartu saldo & poin, dengan dua sub-tab:
   - **Tarik E-Wallet**: pilih nominal (Rp25.000 / 50.000 / 100.000 / Semua, minimal Rp20.000) dan tujuan (GoPay, OVO, DANA, ShopeePay, LinkAja yang perlu dihubungkan dulu, Transfer Bank), konfirmasi, lalu saldo berkurang dan riwayat bertambah.
   - **Tukar Voucher**: tukar poin hijau dengan voucher (Alfamart, Indomaret, Tokopedia, Gojek, PLN, Kopi Kenangan). Poin berkurang, kode voucher muncul dan tersimpan di *Voucher Saya*.
4. **Info Hijau (fitur buatan sendiri)** - daftar tips, promo, dan pengumuman dengan filter kategori dan detail per item. Data berasal dari `EcoInfoRepository` sendiri.

Tambahan: layar **Lacak Petugas** (simulasi pergerakan petugas di peta, dibuka dari Beranda). Saat petugas tiba dan menimbang, penjemputan ditandai selesai dan saldo, poin, serta bonus checklist masuk.



## Screenshot Tiap Tab

### 1. Halaman Awal / Beranda

![Halaman recoin](assets/beranda.png)

### 2. Halaman Jual Sampah

![Halaman recoin](assets/jual.png)

### 3. Halaman Saldo

![Halaman recoin](assets/saldo.png)

### 4. Halaman Info Hijau

![Halaman recoin](assets/info.png)



## Screenshot Beranda Sebelum dan Sesudah Item Dicentang

### Sebelum
![Halaman recoin](assets/sebelum.png)

### Sesudah
![Halaman recoin](assets/sesudah.png)



## Hasil Flutter Test
![Halaman recoin](assets/flutter.png)



## Video Presentasi dan Demo
https://drive.google.com/file/d/1tAQzRAYte1hNyBQViZmNvdUwAuYBiOQd/view?usp=sharing 