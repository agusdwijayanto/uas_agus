"""Gambar ikon aplikasi InOutGudang (tema gudang + QR) lalu pasang sebagai
launcher icon Android untuk semua ukuran mipmap.

Jalankan:  python3 tool/buat_ikon.py
Hasil:     android/app/src/main/res/mipmap-*/ic_launcher.png
"""

import os

from PIL import Image, ImageDraw

MASTER = 1024
BIRU = (21, 101, 192)
PUTIH = (255, 255, 255)
RES = {
    "mdpi": 48,
    "hdpi": 72,
    "xhdpi": 96,
    "xxhdpi": 144,
    "xxxhdpi": 192,
}
AKAR = os.path.join(os.path.dirname(__file__), "..", "android", "app", "src", "main", "res")


def gambar_master():
    img = Image.new("RGBA", (MASTER, MASTER), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    d.rounded_rectangle([0, 0, MASTER - 1, MASTER - 1], radius=220, fill=BIRU)

    # Gudang: atap rata yang menonjol, badan lebar, pintu gulung.
    d.rectangle([210, 330, 660, 386], fill=PUTIH)
    d.rectangle([245, 386, 625, 700], fill=PUTIH)
    d.rectangle([385, 500, 485, 700], fill=BIRU)

    # QR dipisahkan dari badan gudang oleh cincin biru supaya dua bentuk
    # putih tidak menempel jadi satu blok saat ikon mengecil. Modulnya
    # sengaja besar dengan zona kosong lebar, bentuk QR asli tetap jadi
    # bubur di ukuran 48 px.
    d.rounded_rectangle([640, 560, 860, 780], radius=56, fill=BIRU)
    d.rounded_rectangle([662, 582, 838, 758], radius=40, fill=PUTIH)
    for x, y in ((674, 594), (786, 594), (674, 706)):
        d.rectangle([x, y, x + 40, y + 40], fill=PUTIH, outline=BIRU, width=12)
        d.rectangle([x + 14, y + 14, x + 26, y + 26], fill=BIRU)
    d.rectangle([786, 706, 826, 746], fill=BIRU)

    return img


def main():
    master = gambar_master()
    for nama, ukuran in RES.items():
        folder = os.path.join(AKAR, f"mipmap-{nama}")
        os.makedirs(folder, exist_ok=True)
        path = os.path.join(folder, "ic_launcher.png")
        master.resize((ukuran, ukuran), Image.Resampling.LANCZOS).save(path)
        print("tulis", os.path.relpath(path), ukuran)


if __name__ == "__main__":
    main()
