# Koleksi `orders` (Firestore)

Dokumen pesanan & reservasi — dibuat otomatis oleh aplikasi.

## Field wajib

| Field | Tipe | Keterangan |
|-------|------|------------|
| `order_type` | string | `reservasi` atau `pickup` |
| `items` | array | Menu, qty, harga, varian |
| `total_price` | number | Total rupiah |
| `created_at` | timestamp | Waktu pesan |
| `status` | string | Disiapkan, Siap, Akan Datang, Selesai |
| `customer_name` | string | Nama pelanggan |
| `customer_email` | string | Email pelanggan |

## Jadwal & reservasi

| Field | Tipe | Keterangan |
|-------|------|------------|
| `scheduled_at` | timestamp | Waktu ambil / reservasi |
| `scheduled_time_label` | string | Contoh `14:30` |
| `reservation_place` | string | Lesehan atas, Kursi, dll. |
| `reservation_seats` | number | Jumlah orang (reservasi) |

## Pembayaran

| Field | Tipe | Keterangan |
|-------|------|------------|
| `payment_method` | string | Tunai, Transfer, QRIS |
| `payment_proof_url` | string | URL bukti (Cloudinary) |
| `payment_completed_at` | timestamp | Setelah bayar |

Tidak perlu buat koleksi manual — cukup deploy `firestore.rules`.
