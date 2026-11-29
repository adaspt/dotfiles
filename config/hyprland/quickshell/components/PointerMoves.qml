import QtQuick

// Where the pointer moves to over a menu's rows. Qt also sends hover events for a still
// pointer: when the window opens, when rows appear under it, and about every 0.5 s while
// a text cursor blinks. Those come as entered and positionChanged too, so only a changed
// position counts. reset() when the menu opens.
HoverHandler {
    signal moved(point position) // in the parent's coordinates

    property point last: Qt.point(NaN, NaN)

    function reset(): void {
        last = Qt.point(NaN, NaN);
    }

    onPointChanged: {
        const p = point.scenePosition;
        const real = !isNaN(last.x) && (p.x !== last.x || p.y !== last.y);
        last = p;
        if (real && hovered)
            moved(point.position);
    }
}
