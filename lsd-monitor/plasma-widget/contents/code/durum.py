#!/usr/bin/env python3
"""LSD Sistem İzleyici / LSD System Monitor — sistem durumunu JSON olarak yazar.
Prints system status as JSON.

    python3 durum.py [disk_yolu / disk_path]      (varsayılan / default: /home)

cpu: /proc/stat'taki ham sayaçlar [toplam, boşta]; yüzde iki ölçüm farkından widget'ta hesaplanır.
cpu: raw /proc/stat counters [total, idle]; the widget computes the percentage from two samples.
Okunamayan değerler null olur / values that can't be read are null.
"""
import getpass
import glob
import json
import os
import sys

# İşlemci sıcaklığı için hwmon sürücüleri, öncelik sırasıyla
# hwmon drivers for the CPU temperature, in order of preference
SICAKLIK_SURUCULERI = ("k10temp", "zenpower", "coretemp", "cpu_thermal", "acpitz")
# Bu etiketli sensör varsa o kullanılır (Tdie: ofsetsiz AMD, Package: Intel paket)
# A sensor with one of these labels wins (Tdie: AMD without offset, Package: Intel package)
TERCIH_ETIKETLER = ("Tdie", "Package id 0", "Tctl")


def oku(yol):
    try:
        with open(yol) as f:
            return f.read().strip()
    except OSError:
        return None


def cpu():
    with open("/proc/stat") as f:
        alanlar = [int(x) for x in f.readline().split()[1:]]
    return [sum(alanlar[:8]), alanlar[3] + alanlar[4]]  # boşta = idle + iowait


def ram():
    m = {}
    with open("/proc/meminfo") as f:
        for satir in f:
            ad, deger = satir.split(":", 1)
            m[ad] = int(deger.split()[0])
    toplam = m["MemTotal"]
    bos = m.get("MemAvailable", m["MemFree"] + m.get("Buffers", 0) + m.get("Cached", 0))
    return round(100 * (toplam - bos) / toplam)


def hwmon_sicaklik(hw):
    """Etiketi tercih edilen sensör, yoksa en düşük numaralı sensör (°C).
    The sensor with a preferred label, otherwise the lowest-numbered one (°C)."""
    girdiler = sorted(glob.glob(hw + "/temp*_input"), key=lambda y: int(y.split("temp")[-1].split("_")[0]))
    etiketli = {oku(g.replace("_input", "_label")): g for g in girdiler}
    for etiket in TERCIH_ETIKETLER:
        if etiket in etiketli:
            girdiler.insert(0, etiketli[etiket])
            break
    for g in girdiler:
        t = oku(g)
        if t:
            return round(int(t) / 1000)
    return None


def sicaklik():
    # Önce işlemci sensörleri (AMD, Intel, ARM), sonra ACPI, en son thermal_zone0
    # CPU sensors first (AMD, Intel, ARM), then ACPI, thermal_zone0 last
    hwmonlar = sorted(glob.glob("/sys/class/hwmon/hwmon*"))
    for surucu in SICAKLIK_SURUCULERI:
        for hw in hwmonlar:
            if oku(hw + "/name") == surucu:
                t = hwmon_sicaklik(hw)
                if t is not None:
                    return t
    t = oku("/sys/class/thermal/thermal_zone0/temp")
    return round(int(t) / 1000) if t else None


def pil():
    # conky temasındaki gibi ilk pil / the first battery, as in the conky theme
    for b in sorted(glob.glob("/sys/class/power_supply/BAT*")):
        c = oku(b + "/capacity")
        if c is not None:
            return int(c)
    return None


def disk(yol):
    """conky'nin fs_used'ı gibi kullanılan bayt / used bytes, like conky's fs_used."""
    try:
        s = os.statvfs(yol)
    except OSError:
        return None
    return (s.f_blocks - s.f_bfree) * s.f_frsize


def kullanici():
    try:
        return getpass.getuser()
    except (OSError, KeyError):
        return ""


if __name__ == "__main__":
    print(json.dumps({
        "kullanici": kullanici(),
        "cpu": cpu(),
        "ram": ram(),
        "sicaklik": sicaklik(),
        "pil": pil(),
        "disk": disk(sys.argv[1] if len(sys.argv) > 1 else "/home"),
    }))
