"""Gambar mockup wireframe (hitam putih) untuk laporan UAS.

Jalankan:  python3 tool/buat_mockup.py
Hasil:     docs/mockup/<nama>.png, satu gambar per halaman aplikasi.
Isi tiap gambar disamakan dengan halaman Flutter yang sudah jadi.
"""

import os

from PIL import Image, ImageDraw, ImageFont

W, H = 480, 880
M = 24
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
FONT_B = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"

F_TITLE = ImageFont.truetype(FONT_B, 18)
F_BODY = ImageFont.truetype(FONT, 15)
F_SMALL = ImageFont.truetype(FONT, 13)
F_TINY = ImageFont.truetype(FONT, 11)

OUT = os.path.join(os.path.dirname(__file__), "..", "docs", "mockup")


def kanvas(judul, aksi=None):
    img = Image.new("L", (W, H), 255)
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, W - 1, H - 1], outline=0, width=3)
    d.rectangle([0, 0, W - 1, 58], fill=0)
    d.text((M, 20), judul, font=F_TITLE, fill=255)
    if aksi:
        d.text((W - M - 46, 22), aksi, font=F_BODY, fill=255)
    return img, d


def tengah(d, y, teks, font, x0=M, x1=W - M, fill=0):
    d.text(((x0 + x1 - d.textlength(teks, font=font)) / 2, y), teks, font=font, fill=fill)


def teks(d, x, y, s, font=F_BODY, fill=0):
    d.text((x, y), s, font=font, fill=fill)


def kotak(d, y, h, radius=8, isi=None, lebar=2, x0=M, x1=W - M):
    d.rounded_rectangle([x0, y, x1, y + h], radius=radius, outline=0, width=lebar, fill=isi)


def isian(d, y, label, h=54, nilai=None):
    kotak(d, y, h)
    teks(d, M + 12, y + 6, label, F_TINY, 90)
    teks(d, M + 12, y + 24, nilai or "", F_BODY)
    return y + h


def tombol(d, y, label, utama=True, h=48, x0=M, x1=W - M):
    d.rounded_rectangle([x0, y, x1, y + h], radius=8, fill=0 if utama else None, outline=0, width=2)
    tengah(d, y + 14, label, F_BODY, x0, x1, 255 if utama else 0)
    return y + h


def baris(d, y, judul, sub=None, ikon="kotak", tinggi=62):
    d.line([M, y + tinggi, W - M, y + tinggi], fill=170, width=1)
    if ikon == "bulat":
        d.ellipse([M, y + 10, M + 40, y + 50], outline=0, width=2)
    elif ikon == "masuk":
        d.rectangle([M, y + 12, M + 36, y + 48], outline=0, width=2)
        d.line([M + 10, y + 30, M + 26, y + 30], fill=0, width=2)
    elif ikon == "keluar":
        d.rectangle([M, y + 12, M + 36, y + 48], outline=0, width=2)
        d.line([M + 10, y + 30, M + 26, y + 30], fill=0, width=2)
        d.line([M + 22, y + 24, M + 26, y + 30], fill=0, width=2)
        d.line([M + 22, y + 36, M + 26, y + 30], fill=0, width=2)
    elif ikon == "peringatan":
        d.polygon([(M + 18, y + 12), (M + 36, y + 46), (M, y + 46)], outline=0, width=2)
    teks(d, M + 54, y + (12 if sub else 22), judul, F_BODY)
    if sub:
        teks(d, M + 54, y + 32, sub, F_SMALL, 80)


def qr(d, x, y, ukuran):
    d.rectangle([x, y, x + ukuran, y + ukuran], outline=0, width=2)
    s = ukuran // 7
    for bx, by in ((1, 1), (4, 1), (1, 4)):
        d.rectangle(
            [x + bx * s, y + by * s, x + bx * s + 2 * s, y + by * s + 2 * s],
            outline=0,
            width=2,
        )
    for i in range(3, 6):
        d.rectangle(
            [x + i * s, y + i * s, x + i * s + s - 2, y + i * s + s - 2], fill=0
        )
        d.rectangle(
            [x + i * s, y + (8 - i) * s, x + i * s + s - 2, y + (8 - i) * s + s - 2],
            fill=0,
        )


def simpan(img, nama):
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, nama + ".png")
    img.save(path)
    print("tulis", os.path.relpath(path))


def login():
    img, d = kanvas("InOutGudang")
    d.rectangle([W // 2 - 36, 96, W // 2 + 36, 168], outline=0, width=3)
    d.polygon([(W // 2 - 44, 96), (W // 2, 68), (W // 2 + 44, 96)], outline=0, width=3)
    d.line([W // 2 - 16, 168, W // 2 - 16, 132], fill=0, width=3)
    d.line([W // 2 + 16, 168, W // 2 + 16, 132], fill=0, width=3)
    tengah(d, 192, "Masuk untuk mulai mengelola stok", F_BODY)
    y = isian(d, 232, "Email")
    y = isian(d, y + 16, "Password", nilai="••••••••")
    tombol(d, y + 28, "Login")
    tombol(d, y + 88, "Daftar Akun Baru", utama=False)
    simpan(img, "01-login")


def daftar():
    img, d = kanvas("Daftar Akun")
    y = isian(d, 96, "Email")
    y = isian(d, y + 16, "Password (minimal 6 karakter)", nilai="••••••••")
    tombol(d, y + 28, "Daftar dan Masuk")
    simpan(img, "02-daftar")


def dashboard():
    img, d = kanvas("InOutGudang", aksi="Keluar")
    teks(d, M, 76, "Masuk sebagai demo@inoutgudang.app", F_SMALL)
    kartu = (W - 2 * M - 16) // 3
    for i, (angka, label) in enumerate((("4", "Barang"), ("3", "Kemasan"), ("2500", "Pcs"))):
        x = M + i * (kartu + 8)
        d.rounded_rectangle([x, 104, x + kartu, 186], radius=8, outline=0, width=2)
        tengah(d, 120, angka, F_TITLE, x, x + kartu)
        tengah(d, 154, label, F_SMALL, x, x + kartu)
    teks(d, M, 206, "Stok menipis", F_TITLE)
    baris(d, 236, "SCR-M5-16 — Screw M5x16", "Stok minimum 250 pcs  ·  0 pcs", "peringatan")
    grid_y = 320
    sel_w = (W - 2 * M - 12) // 2
    menu = ("Dashboard", "Barang", "Terima Barang", "Scan Keluar", "Riwayat", "Profil")
    for i, nama in enumerate(menu):
        x = M + (i % 2) * (sel_w + 12)
        y = grid_y + (i // 2) * 112
        d.rounded_rectangle([x, y, x + sel_w, y + 100], radius=8, outline=0, width=2)
        d.rectangle([x + sel_w // 2 - 18, y + 16, x + sel_w // 2 + 18, y + 52], outline=0, width=2)
        tengah(d, y + 66, nama, F_BODY, x, x + sel_w)
    simpan(img, "03-dashboard")


def barang():
    img, d = kanvas("Barang")
    kotak(d, 72, 54)
    teks(d, M + 46, 90, "Cari kode atau nama", F_BODY, 120)
    d.ellipse([M + 14, 88, M + 32, 106], outline=0, width=2)
    d.line([M + 30, 104, M + 38, 112], fill=0, width=2)
    y = 146
    for kode, nama, isi, minimum in (
        ("SCR-M4-10", "Screw M4x10", "1000", "500"),
        ("NUT-M4", "Hex Nut M4", "1000", "500"),
        ("WSH-M4", "Flat Washer M4", "500", "250"),
        ("SCR-M5-16", "Screw M5x16", "500", "250"),
    ):
        baris(d, y, f"{kode} — {nama}", f"Isi/kemasan {isi}  ·  stok min {minimum}", "bulat")
        teks(d, W - M - 12, y + 24, "⋮", F_TITLE)
        y += 62
    d.ellipse([W - M - 72, H - 108, W - M - 24, H - 60], outline=0, width=3)
    teks(d, W - M - 56, H - 92, "+", F_TITLE)
    simpan(img, "04-barang")


def detail_barang():
    img, d = kanvas("SCR-M4-10")
    d.rectangle([M, 74, W - M, 214], outline=0, width=2)
    teks(d, M + 12, 134, "foto barang", F_SMALL, 130)
    teks(d, M, 226, "Screw M4x10", F_TITLE)
    teks(d, M, 254, "Isi per kemasan 1000 pcs  ·  stok min 500 pcs", F_SMALL)
    d.rounded_rectangle([M, 286, W - M, 380], radius=8, outline=0, width=2)
    teks(d, M + 16, 302, "Stok total", F_SMALL)
    teks(d, M + 16, 324, "1 kemasan  ·  1000 pcs", F_TITLE)
    teks(d, M, 400, "Stok per rak", F_TITLE)
    y = 432
    for rak in ("A-01",):
        baris(d, y, rak, "1 kemasan")
        teks(d, W - M - 78, y + 22, "1000 pcs", F_BODY)
        y += 58
    simpan(img, "05-detail-barang")


def terima_barang():
    img, d = kanvas("Terima Barang")
    kotak(d, 74, 54)
    teks(d, M + 12, 80, "Barang", F_TINY, 90)
    teks(d, M + 12, 98, "SCR-M4-10 — Screw M4x10", F_BODY)
    y = isian(d, 144, "Qty (pcs)", 58, "1000")
    teks(d, M + 12, y + 6, "Terisi dari isi per kemasan, boleh diubah", F_TINY, 110)
    rak_y = 232
    kotak(d, rak_y, 54, x0=M, x1=W - M - 62)
    teks(d, M + 12, rak_y + 6, "Rak", F_TINY, 90)
    teks(d, M + 12, rak_y + 24, "A-01", F_BODY)
    d.rounded_rectangle([W - M - 52, rak_y, W - M, rak_y + 54], radius=8, outline=0, width=2)
    teks(d, W - M - 32, rak_y + 14, "+", F_TITLE)
    y = isian(d, rak_y + 70, "Lot (opsional)")
    tombol(d, y + 24, "Simpan dan tampilkan label")
    d.rectangle([60, 470, W - 60, 830], outline=0, width=3)
    teks(d, 76, 486, "Label kemasan", F_TITLE)
    qr(d, W // 2 - 74, 522, 148)
    tengah(d, 690, "SCR-M4-10 — Screw M4x10", F_SMALL, 76, W - 76)
    tengah(d, 710, "Qty 1000 pcs   ·   Rak A-01", F_SMALL, 76, W - 76)
    tengah(d, 760, "Tutup", F_BODY, 76, W - 76)
    simpan(img, "06-terima-barang")


def scan_keluar():
    img, d = kanvas("Scan Keluar")
    d.rectangle([M, 74, W - M, 396], outline=0, width=2)
    for (px, py, dx, dy) in ((M, 74, 1, 1), (W - M, 74, -1, 1), (M, 396, 1, -1), (W - M, 396, -1, -1)):
        d.line([px, py, px + dx * 34, py], fill=0, width=4)
        d.line([px, py, px, py + dy * 34], fill=0, width=4)
    tengah(d, 224, "kamera scanner", F_SMALL, M, W - M, 120)
    y = 428
    teks(d, M, y, "Kemasan hasil scan:", F_SMALL)
    teks(d, M, y + 22, "8f14e45f-ea0b-4d1c-9d3a-2b7c6e5a1f20", F_SMALL)
    y = isian(d, y + 56, "Tujuan (opsional)", 54, "Produksi Line 1")
    setengah = (W - 2 * M - 12) // 2
    tombol(d, y + 22, "Keluar", x0=M, x1=M + setengah + 40)
    tombol(d, y + 22, "Scan lagi", utama=False, x0=M + setengah + 52, x1=W - M)
    teks(d, M, y + 90, "Keluar 1000 pcs. Koordinat tercatat.", F_SMALL, 60)
    simpan(img, "07-scan-keluar")


def riwayat():
    img, d = kanvas("Riwayat")
    y = 84
    data = (
        ("keluar", "SCR-M4-10 · 1000 pcs", "Keluar · Tujuan Produksi Line 2 · 17-12-2026 14:20"),
        ("masuk", "WSH-M4 · 500 pcs", "Masuk · Rak A-03 · 17-12-2026 11:40"),
        ("masuk", "NUT-M4 · 1000 pcs", "Masuk · Rak A-02 · 17-12-2026 09:12"),
        ("masuk", "SCR-M4-10 · 1000 pcs", "Masuk · Rak A-01 · 16-12-2026 16:05"),
        ("keluar", "SCR-M5-16 · 500 pcs", "Keluar · Tujuan Produksi Line 1 · 16-12-2026 10:30"),
        ("masuk", "SCR-M4-10 · 1000 pcs", "Masuk · Rak A-01 · 15-12-2026 08:45"),
        ("masuk", "SCR-M5-16 · 500 pcs", "Masuk · Rak A-04 · 14-12-2026 09:20"),
    )
    for ikon, judul, sub in data:
        baris(d, y, judul, sub, ikon, 68)
        y += 68
    simpan(img, "08-riwayat")


def profil():
    img, d = kanvas("Profil")
    d.ellipse([W // 2 - 40, 92, W // 2 + 40, 172], outline=0, width=3)
    tengah(d, 186, "demo@inoutgudang.app", F_BODY)
    teks(d, M, 240, "Token FCM", F_BODY)
    d.rectangle([M, 268, W - M, 348], outline=0, width=2)
    teks(d, M + 10, 280, "fM3xQ1sT7p...  (potongan token)", F_SMALL, 90)
    tombol(d, 380, "Keluar", utama=False)
    simpan(img, "09-profil")


if __name__ == "__main__":
    login()
    daftar()
    dashboard()
    barang()
    detail_barang()
    terima_barang()
    scan_keluar()
    riwayat()
    profil()
