import QtQuick

// Paint a small, static feathered ellipse, then animate only its opacity.
Canvas {
    required property color tint
    property real core: 0
    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        ctx.scale(width / 2, height / 2)
        const gradient = ctx.createRadialGradient(1, 1, core, 1, 1, 1)
        gradient.addColorStop(0, tint)
        gradient.addColorStop(1, Qt.rgba(tint.r, tint.g, tint.b, 0))
        ctx.fillStyle = gradient
        ctx.fillRect(0, 0, 2, 2)
    }
}
