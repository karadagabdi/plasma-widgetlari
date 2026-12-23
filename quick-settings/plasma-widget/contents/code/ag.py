#!/usr/bin/env python3
"""Hızlı Ayarlar / Quick Settings — Wi-Fi yardımcısı (libnm). Sonucu tek satır JSON olarak yazar.
Wi-Fi helper (libnm). Prints the result as one line of JSON.

    ag.py durum                  durum + son taramadaki ağlar / status + networks from the last scan
    ag.py tara                   yeni tarama ister, bitince durum / requests a scan, then status
    ag.py baglan SSID [HEX]      bağlan; HEX = UTF-8 parolanın onaltılık hâli / connect; HEX = hex of the UTF-8 password
    ag.py kes                    Wi-Fi bağlantısını kes / disconnect Wi-Fi
    ag.py unut SSID              kayıtlı ağı sil / forget the saved network
    ag.py wifi ac|kapat          Wi-Fi radyosu / Wi-Fi radio
    ag.py ucak ac|kapat          uçak modu: Wi-Fi + WWAN radyosu / airplane mode: Wi-Fi + WWAN radio

Parola onaltılık geçer: kabuk tırnaklaması bozamaz. Hata olsa da çıkış kodu 0'dır, ayrıntı "hata" alanındadır.
The password comes as hex so shell quoting can't break it. The exit code is 0 even on failure; see the "hata" field.
"""
import json
import sys

# libnm, durum ve tarama dışında da gerektiği için tembel yüklenir; testler onsuz çalışır
# libnm is loaded lazily, so the pure helpers below can be tested without it
NM = GLib = None

BAGLANMA_SURESI = 40   # sn / s
TARAMA_SURESI = 6      # sn / s


def yukle():
    global NM, GLib
    if NM is None:
        import gi
        gi.require_version("NM", "1.0")
        from gi.repository import GLib as _GLib, NM as _NM
        NM, GLib = _NM, _GLib


# ---- Saf yardımcılar / pure helpers (tests/test_ag.py) ----

def guvenlik(flags, wpa, rsn, ap_sabit):
    """Erişim noktasının güvenlik türü / security type of an access point.

    Döner / returns: "acik" (open), "wep", "psk" (WPA/WPA2 Personal), "sae" (WPA3 Personal),
    "kurumsal" (802.1X), "owe" (Enhanced Open).
    """
    tum = wpa | rsn
    if tum & ap_sabit["KEY_MGMT_802_1X"]:
        return "kurumsal"
    if tum & ap_sabit["KEY_MGMT_SAE"]:
        return "sae"
    if tum & ap_sabit["KEY_MGMT_PSK"]:
        return "psk"
    if tum & ap_sabit.get("KEY_MGMT_OWE", 0):
        return "owe"
    if flags & ap_sabit["PRIVACY"]:
        return "wep"
    return "acik"


def seviye(sinyal):
    """0-100 sinyal → 0-4 çubuk (yardimci.js seviye ile aynı) / signal to bars (same as yardimci.js)."""
    return 4 if sinyal >= 75 else 3 if sinyal >= 50 else 2 if sinyal >= 25 else 1 if sinyal > 0 else 0


def birlestir(noktalar, bagli_ssid, kayitli):
    """Aynı SSID'li erişim noktalarını en güçlüsünde toplar ve sıralar.
    Groups access points by SSID, keeping the strongest, and sorts them.

    noktalar: [{"ssid", "sinyal", "guvenlik"}]; gizli (boş SSID) ağlar atlanır / hidden networks are skipped.
    Sıra: bağlı ağ, kayıtlılar, çubuk sayısı, ad. Ham sinyal değil çubuk: birkaç puanlık oynama satırları
    yerinden oynatmasın. / Order: connected, saved, bars, name. Bars, not raw signal, so small swings
    don't reshuffle the list.
    """
    en_iyi = {}
    for n in noktalar:
        if not n["ssid"]:
            continue
        o = en_iyi.get(n["ssid"])
        if o is None or n["sinyal"] > o["sinyal"]:
            en_iyi[n["ssid"]] = n
    sonuc = []
    for ssid, n in en_iyi.items():
        sonuc.append({
            "ssid": ssid,
            "sinyal": n["sinyal"],
            "guvenlik": n["guvenlik"],
            "kayitli": ssid in kayitli,
            "bagli": ssid == bagli_ssid,
        })
    sonuc.sort(key=lambda a: (not a["bagli"], not a["kayitli"], -seviye(a["sinyal"]), a["ssid"].lower()))
    return sonuc


def parola_coz(hex_metin):
    """Onaltılık UTF-8 parolayı çözer / decodes the hex UTF-8 password. Hatalıysa None / None if invalid."""
    try:
        return bytes.fromhex(hex_metin).decode("utf-8")
    except (ValueError, UnicodeDecodeError):
        return None


def yaz(veri):
    print(json.dumps(veri, ensure_ascii=False))


# ---- libnm ----

def ap_sabitleri():
    # GI bu enum'ları rakamla başladıkları için "80211..." adıyla verir / GI exposes them as "80211..."
    guv = getattr(NM, "80211ApSecurityFlags")
    bay = getattr(NM, "80211ApFlags")
    return {
        "KEY_MGMT_802_1X": int(guv.KEY_MGMT_802_1X),
        "KEY_MGMT_SAE": int(guv.KEY_MGMT_SAE),
        "KEY_MGMT_PSK": int(guv.KEY_MGMT_PSK),
        "KEY_MGMT_OWE": int(getattr(guv, "KEY_MGMT_OWE", 0)),
        "PRIVACY": int(bay.PRIVACY),
    }


def ssid_metni(gbytes):
    if gbytes is None:
        return ""
    return NM.utils_ssid_to_utf8(gbytes.get_data()) or ""


def wifi_aygiti(istemci):
    for a in istemci.get_devices():
        if a.get_device_type() == NM.DeviceType.WIFI and a.get_managed():
            return a
    return None


def kayitli_baglantilar(istemci):
    """{ssid: [bağlantı/connection]} — Wi-Fi profilleri / Wi-Fi profiles."""
    sonuc = {}
    for b in istemci.get_connections():
        k = b.get_setting_wireless()
        if k is None or k.get_mode() not in (None, "infrastructure"):
            continue
        ssid = ssid_metni(k.get_ssid())
        if ssid:
            sonuc.setdefault(ssid, []).append(b)
    return sonuc


def durum(istemci):
    aygit = wifi_aygiti(istemci)
    kablolu = any(
        a.get_device_type() == NM.DeviceType.ETHERNET and a.get_state() == NM.DeviceState.ACTIVATED
        for a in istemci.get_devices()
    )
    veri = {
        "wifiVar": aygit is not None,
        "wifiAcik": bool(istemci.wireless_get_enabled()),
        "wifiDonanim": bool(istemci.wireless_hardware_get_enabled()),
        "wwanAcik": bool(istemci.wwan_get_enabled()),
        "kablolu": kablolu,
        "bagli": None,
        "sinyal": 0,
        "baglaniyor": False,
        "aglar": [],
    }
    if aygit is None:
        return veri
    durum_ = aygit.get_state()
    veri["baglaniyor"] = NM.DeviceState.PREPARE <= durum_ < NM.DeviceState.ACTIVATED
    etkin = aygit.get_active_access_point()
    if etkin is not None and durum_ == NM.DeviceState.ACTIVATED:
        veri["bagli"] = ssid_metni(etkin.get_ssid())
        veri["sinyal"] = int(etkin.get_strength())
    sabit = ap_sabitleri()
    noktalar = [{
        "ssid": ssid_metni(ap.get_ssid()),
        "sinyal": int(ap.get_strength()),
        "guvenlik": guvenlik(int(ap.get_flags()), int(ap.get_wpa_flags()), int(ap.get_rsn_flags()), sabit),
    } for ap in aygit.get_access_points()]
    veri["aglar"] = birlestir(noktalar, veri["bagli"], kayitli_baglantilar(istemci))
    return veri


def dongu_bekle(sure, bitti):
    """GLib döngüsünü bitti() doğru olana ya da süre dolana dek çevirir.
    Spins the GLib loop until bitti() is true or the time runs out."""
    baglam = GLib.MainContext.default()
    son = GLib.get_monotonic_time() + int(sure * 1e6)
    while not bitti() and GLib.get_monotonic_time() < son:
        baglam.iteration(False)
        GLib.usleep(20000)
    return bitti()


def tara(istemci):
    aygit = wifi_aygiti(istemci)
    if aygit is None or not istemci.wireless_get_enabled():
        return durum(istemci)
    once = aygit.get_last_scan()
    try:
        aygit.request_scan_async(None, lambda a, s: _sessiz(a.request_scan_finish, s))
    except Exception:
        pass
    dongu_bekle(TARAMA_SURESI, lambda: aygit.get_last_scan() != once)
    return durum(istemci)


def _sessiz(fn, *a):
    # Tarama "çok sık" diye reddedilebilir; son sonuç yine işimizi görür
    # A scan may be refused as "too frequent"; the last results still do
    try:
        return fn(*a)
    except Exception:
        return None


def en_iyi_ap(aygit, ssid):
    aday = [ap for ap in aygit.get_access_points() if ssid_metni(ap.get_ssid()) == ssid]
    return max(aday, key=lambda ap: ap.get_strength()) if aday else None


def etkinlesmeyi_bekle(istemci, etkin):
    """Etkin bağlantı ACTIVATED olursa True, düşerse False / True once activated, False if it drops."""
    def bitti():
        d = etkin.get_state()
        return d in (NM.ActiveConnectionState.ACTIVATED, NM.ActiveConnectionState.DEACTIVATED)
    dongu_bekle(BAGLANMA_SURESI, bitti)
    return etkin.get_state() == NM.ActiveConnectionState.ACTIVATED


def baglan(istemci, ssid, parola):
    aygit = wifi_aygiti(istemci)
    if aygit is None:
        return {"tamam": False, "hata": "aygit-yok"}
    ap = en_iyi_ap(aygit, ssid)
    kayitlar = kayitli_baglantilar(istemci).get(ssid, [])
    sonuc = {}

    def bitir(fn):
        def geri(kaynak, s):
            try:
                sonuc["deger"] = fn(s)
            except Exception as e:
                sonuc["hata"] = str(e)
        return geri

    yeni = False
    if kayitlar and parola is None:
        istemci.activate_connection_async(kayitlar[0], aygit, None, None,
                                          bitir(istemci.activate_connection_finish))
    elif kayitlar:
        # Kayıtlı ağın parolası değişmiş: güncelle, sonra bağlan / saved network with a new password
        b = kayitlar[0]
        g = b.get_setting_wireless_security()
        if g is None:
            return {"tamam": False, "hata": "kurumsal"}
        g.set_property(NM.SETTING_WIRELESS_SECURITY_PSK, parola)
        b.commit_changes(True, None)
        istemci.activate_connection_async(b, aygit, None, None,
                                          bitir(istemci.activate_connection_finish))
    else:
        if ap is None:
            return {"tamam": False, "hata": "bulunamadi"}
        tur = guvenlik(int(ap.get_flags()), int(ap.get_wpa_flags()), int(ap.get_rsn_flags()), ap_sabitleri())
        if tur == "kurumsal":
            return {"tamam": False, "hata": "kurumsal"}
        if tur in ("psk", "sae", "wep") and parola is None:
            return {"tamam": False, "hata": "parola-gerek"}
        kismi = None
        if parola is not None:
            kismi = NM.SimpleConnection.new()
            g = NM.SettingWirelessSecurity.new()
            if tur == "wep":
                g.set_property(NM.SETTING_WIRELESS_SECURITY_KEY_MGMT, "none")
                g.set_wep_key(0, parola)
            else:
                g.set_property(NM.SETTING_WIRELESS_SECURITY_KEY_MGMT, "sae" if tur == "sae" else "wpa-psk")
                g.set_property(NM.SETTING_WIRELESS_SECURITY_PSK, parola)
            kismi.add_setting(g)
        yeni = True
        istemci.add_and_activate_connection_async(kismi, aygit, ap.get_path(), None,
                                                  bitir(istemci.add_and_activate_connection_finish))

    if not dongu_bekle(15, lambda: "deger" in sonuc or "hata" in sonuc) or "hata" in sonuc:
        return {"tamam": False, "hata": sonuc.get("hata", "zaman-asimi")}
    etkin = sonuc["deger"]
    if etkinlesmeyi_bekle(istemci, etkin):
        return {"tamam": True}
    # Yeni eklenen ve tutmayan profili bırakma (Windows gibi) / drop a new profile that failed (as Windows does)
    if yeni:
        b = etkin.get_connection()
        if b is not None:
            _sessiz(b.delete, None)
    return {"tamam": False, "hata": "parola" if parola is not None or kayitlar else "basarisiz"}


def kes(istemci):
    aygit = wifi_aygiti(istemci)
    if aygit is not None:
        bitti = []
        aygit.disconnect_async(None, lambda a, s: bitti.append(_sessiz(a.disconnect_finish, s)))
        dongu_bekle(5, lambda: bitti)
    return {"tamam": True}


def unut(istemci, ssid):
    for b in kayitli_baglantilar(istemci).get(ssid, []):
        b.delete(None)
    return {"tamam": True}


def radyo(istemci, ozellik, acik):
    """NetworkManager'ın WirelessEnabled / WwanEnabled özelliğini D-Bus'tan yazar; hata metni ya da None.
    Writes NetworkManager's WirelessEnabled / WwanEnabled over D-Bus; returns an error text or None."""
    sonuc = []

    def geri(c, s):
        try:
            sonuc.append(c.dbus_set_property_finish(s) and None)
        except Exception as e:   # ör. polkit reddi / e.g. polkit refusal
            sonuc.append(str(e))

    istemci.dbus_set_property(NM.DBUS_PATH, NM.DBUS_INTERFACE, ozellik, GLib.Variant("b", acik), -1, None, geri)
    if not dongu_bekle(5, lambda: sonuc):
        return "zaman-asimi"
    return sonuc[0]   # None = başarılı / success


def main(arg):
    if not arg:
        yaz({"hata": "kullanim"})
        return
    yukle()
    istemci = NM.Client.new(None)
    komut = arg[0]
    if komut == "durum":
        yaz(durum(istemci))
    elif komut == "tara":
        yaz(tara(istemci))
    elif komut == "baglan" and len(arg) >= 2:
        parola = None
        if len(arg) >= 3 and arg[2]:
            parola = parola_coz(arg[2])
            if parola is None:
                yaz({"tamam": False, "hata": "parola-bicimi"})
                return
        yaz(baglan(istemci, arg[1], parola))
    elif komut == "kes":
        yaz(kes(istemci))
    elif komut == "unut" and len(arg) >= 2:
        yaz(unut(istemci, arg[1]))
    elif komut in ("wifi", "ucak") and len(arg) >= 2:
        acik = arg[1] == "ac"
        if komut == "wifi":
            hata = radyo(istemci, "WirelessEnabled", acik)
        else:
            # Uçak modu açık = radyolar kapalı / airplane mode on = radios off
            hata = radyo(istemci, "WirelessEnabled", not acik) or radyo(istemci, "WwanEnabled", not acik)
        yaz({"tamam": True} if hata is None else {"tamam": False, "hata": hata})
    else:
        yaz({"hata": "kullanim"})


if __name__ == "__main__":
    try:
        main(sys.argv[1:])
    except Exception as e:  # QML her zaman JSON okusun / QML always gets JSON
        yaz({"tamam": False, "hata": str(e)})
