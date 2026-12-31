pragma ComponentBehavior: Bound
pragma Singleton
import QtQuick
import Quickshell.Services.Notifications

// Native Freedesktop notification daemon backed by Quickshell.Services.Notifications.
// Maintains both transient floating popups and an in-session history list with DND.
QtObject {
    id: root

    property bool dnd: false
    property int unreadCount: 0
    property int maxPopups: 2
    property int maxHistory: 50
    property int defaultTimeoutMs: 4000

    property int _nextSeq: 1
    // Map of internal entryId -> live Quickshell Notification object (kept outside ListModel)
    property var _liveRefs: ({})
    // Map of internal entryId -> Timer object for auto-dismiss
    property var _popupTimers: ({})

    // Active floating toast popups (newest at index 0)
    property ListModel popups: ListModel {}

    // Persistent in-session history (newest at index 0)
    property ListModel history: ListModel {}

    readonly property bool hasPopups: popups.count > 0
    readonly property bool hasHistory: history.count > 0

    // Urgency string helper: "low" | "normal" | "critical"
    function _urgencyName(u) {
        if (u === NotificationUrgency.Critical)
            return "critical";
        if (u === NotificationUrgency.Low)
            return "low";
        return "normal";
    }

    function _formatClockNow() {
        return Qt.formatTime(new Date(), "HH:mm");
    }

    function _extractActions(notif) {
        const list = [];
        if (!notif || !notif.actions)
            return list;
        for (let i = 0; i < notif.actions.length; i++) {
            const a = notif.actions[i];
            if (a && a.text)
                list.push({ id: a.identifier || String(i), label: a.text });
        }
        return list;
    }

    function _findIndex(model, entryId) {
        for (let i = 0; i < model.count; i++) {
            if (model.get(i).entryId === entryId)
                return i;
        }
        return -1;
    }

    function _schedulePopupExpire(entryId, timeoutMs) {
        _stopPopupTimer(entryId);
        let duration = (timeoutMs && timeoutMs > 0) ? timeoutMs : defaultTimeoutMs;
        if (duration < 1500)
            duration = 1500;
        const timer = popupTimerComponent.createObject(root, {
            entryId: entryId,
            interval: duration
        }) as Timer;
        if (timer) {
            _popupTimers[entryId] = timer;
            timer.start();
        }
    }

    function _stopPopupTimer(entryId) {
        const t = _popupTimers[entryId];
        if (t) {
            t.stop();
            t.destroy();
            delete _popupTimers[entryId];
        }
    }

    function pausePopup(entryId) {
        const t = _popupTimers[entryId];
        if (t)
            t.stop();
    }

    function resumePopup(entryId) {
        const t = _popupTimers[entryId];
        if (t)
            t.restart();
    }

    function addEntry(appName, summary, body, urgencyStr, iconStr, timeoutMs, liveNotif) {
        const entryId = _nextSeq++;
        const actionsJson = JSON.stringify(_extractActions(liveNotif));

        const entry = {
            entryId: entryId,
            appName: appName || "System",
            summary: summary || "",
            body: body || "",
            urgency: urgencyStr || "normal",
            icon: iconStr || "",
            timestamp: Date.now(),
            timeLabel: _formatClockNow(),
            actionsJson: actionsJson
        };

        if (liveNotif) {
            liveNotif.tracked = true;
            _liveRefs[entryId] = liveNotif;
        }

        // Insert into history (newest first)
        history.insert(0, entry);
        while (history.count > maxHistory) {
            const oldEntry = history.get(history.count - 1);
            const oldId = oldEntry.entryId;
            history.remove(history.count - 1);
            if (_findIndex(popups, oldId) === -1)
                _releaseLiveRef(oldId);
        }

        // Track unread count if Notification Center isn't currently focused
        if (!(ShellState.controlCenterOpen && ShellState.controlCenterTab === 1))
            unreadCount += 1;

        // Show floating toast unless DND suppresses non-critical notifications
        const showToast = !dnd || urgencyStr === "critical";
        if (showToast) {
            popups.insert(0, entry);
            while (popups.count > maxPopups) {
                const evicted = popups.get(popups.count - 1);
                _stopPopupTimer(evicted.entryId);
                popups.remove(popups.count - 1);
            }
            if (urgencyStr !== "critical")
                _schedulePopupExpire(entryId, timeoutMs);
        }

        return entryId;
    }

    // Convenience helper for internal ndf system notifications (no D-Bus required)
    function pushSystem(appName, summary, body, urgencyStr) {
        return addEntry(appName || "ndf", summary, body, urgencyStr || "normal", "", 4500, null);
    }

    function _releaseLiveRef(entryId) {
        const ref = _liveRefs[entryId];
        if (ref) {
            delete _liveRefs[entryId];
            try {
                ref.tracked = false;
            } catch (e) {}
        }
    }

    function dismissPopup(entryId) {
        _stopPopupTimer(entryId);
        const idx = _findIndex(popups, entryId);
        if (idx !== -1)
            popups.remove(idx);
    }

    function activatePopup(entryId) {
        const ref = _liveRefs[entryId];
        if (ref && ref.actions) {
            for (let i = 0; i < ref.actions.length; i++) {
                const a = ref.actions[i];
                if (a && (a.identifier === "default" || ref.actions.length === 1)) {
                    try { a.invoke(); } catch (e) {}
                    break;
                }
            }
        }
        dismissPopup(entryId);
    }

    function removeHistoryItem(entryId) {
        dismissPopup(entryId);
        const idx = _findIndex(history, entryId);
        if (idx !== -1)
            history.remove(idx);
        const ref = _liveRefs[entryId];
        if (ref) {
            try { ref.dismiss(); } catch (e) {}
            _releaseLiveRef(entryId);
        }
    }

    function clearHistory() {
        for (const id of Object.keys(_popupTimers))
            _stopPopupTimer(id);
        popups.clear();
        history.clear();
        for (const refId of Object.keys(_liveRefs)) {
            try { _liveRefs[refId].dismiss(); } catch (e) {}
        }
        _liveRefs = ({});
        unreadCount = 0;
    }

    function markAllRead() {
        unreadCount = 0;
    }

    function toggleDnd() {
        dnd = !dnd;
        if (dnd) {
            // Hide active non-critical popups immediately when enabling DND
            for (let i = popups.count - 1; i >= 0; i--) {
                const item = popups.get(i);
                if (item.urgency !== "critical") {
                    _stopPopupTimer(item.entryId);
                    popups.remove(i);
                }
            }
        }
    }

    function invokeAction(entryId, actionId) {
        const ref = _liveRefs[entryId];
        if (!ref || !ref.actions)
            return;
        for (let i = 0; i < ref.actions.length; i++) {
            if (ref.actions[i] && ref.actions[i].identifier === actionId) {
                try { ref.actions[i].invoke(); } catch (e) {}
                dismissPopup(entryId);
                return;
            }
        }
    }

    property Component popupTimerComponent: Component {
        Timer {
            id: expireTimer
            property int entryId: -1
            repeat: false
            onTriggered: root.dismissPopup(expireTimer.entryId)
        }
    }

    // D-Bus NotificationServer (org.freedesktop.Notifications)
    property NotificationServer server: NotificationServer {
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: false
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: function(notif) {
            const timeoutMs = notif.expireTimeout > 0 ? notif.expireTimeout : root.defaultTimeoutMs;
            const iconStr = notif.image || notif.appIcon || "";
            root.addEntry(
                notif.appName,
                notif.summary,
                notif.body,
                root._urgencyName(notif.urgency),
                iconStr,
                timeoutMs,
                notif
            );
        }
    }
}
