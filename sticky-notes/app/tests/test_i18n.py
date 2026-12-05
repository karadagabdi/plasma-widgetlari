from sticky_notes import i18n


def test_tr_and_en_have_same_keys():
    assert i18n.STRINGS["tr"].keys() == i18n.STRINGS["en"].keys()


def test_language_choice(monkeypatch):
    assert i18n.pick_lang("tr_TR") == "tr"
    assert i18n.pick_lang("en_US") == "en"
    assert i18n.pick_lang("de_DE") == "en"


def test_t_falls_back_to_key():
    assert i18n.t("nope-key") == "nope-key"
