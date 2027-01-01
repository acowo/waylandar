pragma Singleton
import QtQuick

QtObject {
    readonly property string family:
        Theme.fontFamily !== undefined ? Theme.fontFamily : "SF Pro"

    readonly property string headerFamily:
        Theme.headerFontFamily !== undefined
            ? Theme.headerFontFamily
            : family

    readonly property string timeFamily:
        Theme.timeFontFamily !== undefined
            ? Theme.timeFontFamily
            : "Fira Code"

    readonly property real scale:
        Theme.fontScale !== undefined ? Theme.fontScale : 1.0

    function px(size) {
        return Math.round(size * scale)
    }
}
