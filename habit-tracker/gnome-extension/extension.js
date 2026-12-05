// Habit Tracker desktop helper for GNOME Shell.
//
// The app itself runs on X11/XWayland and already asks to be kept below other
// windows, on all workspaces and out of the taskbar. GNOME's "show desktop"
// (Super+D on Ubuntu) would still hide it, so this extension takes over that
// shortcut: it minimizes every normal window except the desktop apps, and
// puts them back on the second press. App windows that get minimized any other way
// are restored right away.
import GLib from 'gi://GLib';
import Gio from 'gi://Gio';
import Meta from 'gi://Meta';
import Shell from 'gi://Shell';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';

// Window classes of the desktop apps (both are exempt, whichever helper runs).
const OUR_CLASSES = ['habit-tracker', 'habit-tracker'];

const BUS_NAME = 'io.github.karadagabdi.HabitTracker.Shell';
const BUS_PATH = '/io/github/karadagabdi/HabitTracker/Shell';
const TEST_IFACE = `
<node>
  <interface name="${BUS_NAME}">
    <method name="WindowStates"><arg type="s" direction="out" name="json"/></method>
    <method name="ToggleShowDesktop"/>
    <method name="MinimizeAll"/>
    <method name="Screenshot"><arg type="s" direction="in" name="path"/></method>
  </interface>
</node>`;

function isOurs(win) {
    if (!win)
        return false;
    const cls = win.get_wm_class() ?? '';
    const inst = win.get_wm_class_instance?.() ?? '';
    return OUR_CLASSES.includes(cls) || OUR_CLASSES.includes(inst);
}

export default class HabitTrackerHelper extends Extension {
    enable() {
        this._tracked = new Map();   // MetaWindow -> [signal ids]
        this._hidden = [];           // windows minimized by our "show desktop"
        this._createdId = global.display.connect('window-created',
            (_d, win) => this._maybeTrack(win));
        for (const actor of global.get_window_actors())
            this._maybeTrack(actor.meta_window);

        Main.wm.setCustomKeybindingHandler('show-desktop',
            Shell.ActionMode.NORMAL | Shell.ActionMode.OVERVIEW,
            () => this._toggleShowDesktop());

        if (GLib.getenv('KARADAG_EXT_TEST') === '1')
            this._exportTestInterface();
    }

    disable() {
        Meta.keybindings_set_custom_handler('show-desktop', null);
        global.display.disconnect(this._createdId);
        for (const [win, ids] of this._tracked)
            ids.forEach(id => win.disconnect(id));
        this._tracked.clear();
        this._hidden = [];
        if (this._dbus) {
            this._dbus.unexport();
            this._dbus = null;
        }
        if (this._ownerId) {
            Gio.bus_unown_name(this._ownerId);
            this._ownerId = 0;
        }
    }

    // ---- our windows ----------------------------------------------------
    _maybeTrack(win) {
        if (!win || this._tracked.has(win))
            return;
        if (isOurs(win)) {
            this._track(win);
            return;
        }
        // X11 may set WM_CLASS just after the window appears
        const id = win.connect('notify::wm-class', () => {
            win.disconnect(id);
            if (isOurs(win))
                this._track(win);
        });
    }

    _track(win) {
        const ids = [
            win.connect('notify::minimized', () => {
                if (win.minimized)
                    GLib.idle_add(GLib.PRIORITY_DEFAULT, () => {
                        if (this._tracked.has(win) && win.minimized)
                            win.unminimize();
                        return GLib.SOURCE_REMOVE;
                    });
            }),
            win.connect('unmanaged', () => {
                ids.forEach(i => win.disconnect(i));
                this._tracked.delete(win);
            }),
        ];
        this._tracked.set(win, ids);
        if (!win.is_on_all_workspaces())
            win.stick();
        if (win.minimized)
            win.unminimize();
    }

    // ---- show desktop ---------------------------------------------------
    _toggleShowDesktop() {
        const alive = this._hidden.filter(w => w.get_compositor_private() && w.minimized);
        this._hidden = [];
        if (alive.length) {
            alive.forEach(w => w.unminimize());
            return;
        }
        this._minimizeOthers();
    }

    _minimizeOthers() {
        const ws = global.workspace_manager.get_active_workspace();
        for (const actor of global.get_window_actors()) {
            const w = actor.meta_window;
            if (isOurs(w) || w.minimized || w.skip_taskbar || !w.located_on_workspace(ws))
                continue;
            const type = w.get_window_type();
            if (type !== Meta.WindowType.NORMAL && type !== Meta.WindowType.DIALOG &&
                type !== Meta.WindowType.MODAL_DIALOG && type !== Meta.WindowType.UTILITY)
                continue;
            if (!w.can_minimize())
                continue;
            w.minimize();
            this._hidden.push(w);
        }
    }

    // ---- test-only D-Bus interface (CI) ----------------------------------
    _exportTestInterface() {
        const impl = {
            WindowStates: () => JSON.stringify(global.get_window_actors().map(a => {
                const w = a.meta_window;
                return {
                    title: w.get_title(),
                    wmClass: w.get_wm_class(),
                    ours: isOurs(w),
                    sticky: w.is_on_all_workspaces(),
                    skipTaskbar: w.skip_taskbar,
                    below: w.get_layer() === Meta.StackLayer.BOTTOM,
                    minimized: w.minimized,
                    visible: a.visible,
                };
            })),
            ToggleShowDesktop: () => this._toggleShowDesktop(),
            MinimizeAll: () => {
                for (const a of global.get_window_actors())
                    if (a.meta_window.can_minimize())
                        a.meta_window.minimize();
            },
            Screenshot: path => {
                // GNOME opens the overview at login; the desktop is what we check
                Main.overview.hide();
                GLib.timeout_add(GLib.PRIORITY_DEFAULT, 800, () => {
                    const stream = Gio.File.new_for_path(path)
                        .replace(null, false, Gio.FileCreateFlags.NONE, null);
                    new Shell.Screenshot().screenshot(false, stream, (obj, res) => {
                        try {
                            obj.screenshot_finish(res);
                        } catch (e) {
                            logError(e, 'test screenshot');
                        }
                        stream.close(null);
                    });
                    return GLib.SOURCE_REMOVE;
                });
            },
        };
        this._dbus = Gio.DBusExportedObject.wrapJSObject(TEST_IFACE, impl);
        this._dbus.export(Gio.DBus.session, BUS_PATH);
        this._ownerId = Gio.bus_own_name(Gio.BusType.SESSION, BUS_NAME,
            Gio.BusNameOwnerFlags.NONE, null, null, null);
    }
}
