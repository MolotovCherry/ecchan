import QtQuick
import qs.Modules.Plugins

import "./Services"

PluginSettings {
    id: root
    pluginId: "ecchan"

    StringSetting {
        settingKey: "socket"
        label: "Socket"
        description: "Path to ecchan server socket"
        placeholder: Data.defaultSocket
        defaultValue: Data.defaultSocket
    }

    StringSetting {
        settingKey: "gpuPciBusId"
        label: "GPU PCI Bus ID"
        description: "Required for certain GPU functions such as vram stats"
        placeholder: ""
        defaultValue: ""
    }
}
