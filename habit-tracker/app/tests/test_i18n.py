from habit_tracker import i18n


def test_tr_and_en_have_same_keys():
    assert i18n.STRINGS["tr"].keys() == i18n.STRINGS["en"].keys()


def test_widget_keys_present():
    for k in ("prevPeriod", "thisWeek", "nextPeriod", "edit", "doneEditing", "removeDay", "addDay",
              "deleteHabit", "confirmDel", "sure", "newHabit", "addRow", "noHabits", "noHabitsHelp",
              "cantRead", "cantReadHelp", "configure", "folder", "folderHint", "useDefault", "table",
              "tableHint", "noTable", "color", "days", "settings", "quit", "startAtLogin", "choose",
              "gnomeTitle", "gnomeBody", "ok", "version", "appName"):
        assert k in i18n.STRINGS["tr"], k


def test_language_choice():
    assert i18n.pick_lang("tr_TR") == "tr" and i18n.pick_lang("en_GB") == "en"
