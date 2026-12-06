#!/data/data/com.termux/files/usr/bin/bash
# ==========================================================
# combo_airplane_hotspot.sh
# Fungsi: Refresh IP seluler (airplane ON -> OFF), lalu buka
#         kunci layar, nyalakan hotspot, dan cek status.
# Target: Realme 10 (RMX3630 - 1080x2400)
# ==========================================================

# Pastikan izin root
if [ "$(id -u)" -ne 0 ]; then
    exec su -c "sh '$0' \"\$@\""
fi

DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=========================================================="
echo "   COMBO: Refresh IP (Airplane) + Hotspot ON"
echo "=========================================================="

# Simpan status WiFi agar bisa dipulihkan setelah airplane mode
WIFI_WAS_ENABLED=$(cmd wifi status 2>/dev/null | grep -c "Wifi is enabled")

echo "[1/4] Refresh IP lewat Mode Pesawat (tanpa mematikan WiFi)..."
AIRPLANE_OK=false
if sh "$DIR/toggle_airplane.sh"; then
    AIRPLANE_OK=true
else
    echo "[!] Refresh IP gagal/dilewati. Lanjut ke Hotspot." >&2
fi

# Pulihkan WiFi bila tadi aktif dan ikut mati karena airplane mode
if [ "$WIFI_WAS_ENABLED" -gt 0 ]; then
    if ! cmd wifi status 2>/dev/null | grep -q "Wifi is enabled"; then
        echo "[*] WiFi ikut mati. Menyalakan ulang WiFi..."
        cmd wifi set-wifi-enabled enabled >/dev/null 2>&1 || svc wifi enable >/dev/null 2>&1
        sleep 2
    fi
fi

echo "[2/4] Buka kunci layar..."
if ! sh "$DIR/unlock_screen.sh"; then
    echo "[ERROR] Gagal membuka kunci layar. Combo dihentikan." >&2
    exit 1
fi

echo "[3/4] Nyalakan Hotspot Pribadi..."
if ! sh "$DIR/enable_hotspot.sh"; then
    echo "[ERROR] Gagal menyalakan Hotspot. Combo dihentikan." >&2
    exit 1
fi

echo "[4/4] Cek status akhir..."
sh "$DIR/check_status.sh"

echo ""
echo "=========================================================="
if [ "$AIRPLANE_OK" = true ]; then
    echo "[✓] SUKSES: Jaringan di-refresh & Hotspot telah AKTIF kembali!"
else
    echo "[!] Hotspot AKTIF, tetapi refresh IP seluler tidak terverifikasi."
fi
echo "=========================================================="
exit 0
