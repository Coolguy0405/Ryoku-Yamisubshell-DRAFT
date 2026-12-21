// SPDX-License-Identifier: MIT
import QtQuick
import Quickshell

// Yami keeps no full-desktop extras of its own: the bar, launcher, dock,
// clipboard, power menu, notification card and OSD are separate parts the
// preset selects. This Scene is the full bundle's entry, so the subshell
// can be applied whole and the subshell host has somewhere to land.
Scope {
    id: root

    required property var modelData
}
