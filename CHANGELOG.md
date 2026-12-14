# Catatan Perubahan

## 1.1.0

### Katalog
- Sumber data diganti ke kategori Wikipedia (`incategory:`), sehingga yang
  tampil hanya model motor klasik. Sebelumnya pencarian teks bebas ikut
  memunculkan artikel balap (MotoGP), majalah, museum, dan logo perusahaan.
- Chip Inggris, Amerika, Eropa, dan Asia kini berisi model motor dari merek
  negara tersebut, bukan artikel perusahaan.
- Motor tanpa foto tidak ditampilkan.
- Jumlah motor dan kategori aktif tampil di atas sorotan.
- Hasil tiap kategori disimpan sementara, jadi berpindah chip lebih cepat.
- Pencarian baru dikirim setelah minimal dua huruf.
- Tampilan kosong dan error bisa ditarik ke bawah untuk memuat ulang.
- Pesan pencarian kosong menyebut kata kunci yang dicari.
- Deskripsi generik seperti "Type of motorcycle" disembunyikan.

### Gambar
- Foto sorotan dan halaman detail memakai lebar 960 px. Lebar 640 px
  ditolak server Wikimedia sehingga gambar tampil buram.
- Halaman detail tidak lagi memuat foto ukuran asli yang bisa beberapa MB.
- Foto diberi label untuk pembaca layar (TalkBack).

### Detail dan Favorit
- Tombol **Salin tautan** di halaman detail.
- Pesan singkat saat motor ditambah atau dihapus dari favorit.
- Tombol **Hapus semua** favorit dengan konfirmasi.
- Pilihan urutan favorit: terbaru atau A–Z.
- Jumlah motor favorit tampil di halaman Profil.

### Lainnya
- Coba ulang otomatis sekali saat Wikipedia membalas 429 (terlalu banyak
  permintaan).
- Tautan "Masuk" dan "Daftar di sini" tidak lagi terpotong di layar sempit.
- Test baru untuk halaman Favorit, halaman Daftar, kolom pencarian, cache
  kategori, dan percobaan ulang 429.
- README berisi deskripsi, fitur, dan cara menjalankan aplikasi.

## 1.0.0

- Rilis pertama: login dan daftar (Firebase), katalog dari Wikipedia, halaman
  detail, favorit (SQLite), dan tema terang/gelap.
