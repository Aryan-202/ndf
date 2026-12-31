pragma Singleton
import QtQuick
import Quickshell.Services.Mpris

// Unified MPRIS media service powered by Quickshell's native Mpris module.
QtObject {
    id: root

    readonly property var players: Mpris.players.values

    readonly property var activePlayer: {
        const list = players;
        if (!list || list.length === 0)
            return null;
        // Prefer actively playing player, else first player with track metadata
        for (let i = 0; i < list.length; i++) {
            if (list[i] && list[i].isPlaying)
                return list[i];
        }
        for (let j = 0; j < list.length; j++) {
            if (list[j] && (list[j].trackTitle || "").length > 0)
                return list[j];
        }
        return list[0] || null;
    }

    readonly property bool hasMedia: activePlayer !== null && (title.length > 0 || isPlaying)
    readonly property bool isPlaying: activePlayer ? Boolean(activePlayer.isPlaying) : false
    readonly property string title: activePlayer ? (activePlayer.trackTitle || "") : ""
    readonly property string artist: activePlayer ? (activePlayer.trackArtist || "") : ""
    readonly property string album: activePlayer ? (activePlayer.trackAlbum || "") : ""
    readonly property string artUrl: activePlayer ? (activePlayer.trackArtUrl || "") : ""
    readonly property string identity: activePlayer ? (activePlayer.identity || "Media") : ""
    readonly property bool canTogglePlaying: activePlayer ? Boolean(activePlayer.canTogglePlaying) : false
    readonly property bool canGoNext: activePlayer ? Boolean(activePlayer.canGoNext) : false
    readonly property bool canGoPrevious: activePlayer ? Boolean(activePlayer.canGoPrevious) : false
    readonly property real position: activePlayer ? (activePlayer.position || 0) : 0
    readonly property real length: activePlayer ? (activePlayer.length || 0) : 0
    readonly property real progress: length > 0 ? Math.max(0.0, Math.min(1.0, position / length)) : 0.0

    function togglePlaying() {
        if (activePlayer && activePlayer.canTogglePlaying)
            activePlayer.togglePlaying();
    }

    function next() {
        if (activePlayer && activePlayer.canGoNext)
            activePlayer.next();
    }

    function previous() {
        if (activePlayer && activePlayer.canGoPrevious)
            activePlayer.previous();
    }
}
