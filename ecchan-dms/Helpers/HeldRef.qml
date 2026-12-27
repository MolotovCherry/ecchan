import QtQml

/**
 * Hold refs on a refcounted service while `active`, and release only what was taken.
 *
 * Popout content can be created hidden or visible depending on the dux version, so
 * calling removeRef() from a plain onVisibleChanged can drop refs owned by someone else.
 */
QtObject {
    id: root

    // Anything with addRef([string]) and removeRef([string])
    required property var service
    required property var names
    property bool active: false

    // What we currently hold, or null. Kept so release matches even if names changed since.
    property var _held: null
    // Bindings fire change handlers before every property is set
    property bool _ready: false

    function _sync() {
        if (!_ready) {
            return;
        }

        const old = _held;
        const wanted = active ? names : null;
        if (JSON.stringify(old) === JSON.stringify(wanted)) {
            return;
        }

        _held = wanted;

        // add before remove so names in both lists never drop to zero
        if (wanted) {
            service.addRef(wanted);
        }

        if (old) {
            service.removeRef(old);
        }
    }

    onActiveChanged: _sync()
    onNamesChanged: _sync()

    Component.onCompleted: {
        _ready = true;
        _sync();
    }

    Component.onDestruction: {
        _ready = false;

        if (_held) {
            service.removeRef(_held);
            _held = null;
        }
    }
}
