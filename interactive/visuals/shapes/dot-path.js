.pragma library
.import "material-shapes.js" as Material
.import "shapes/morph.js" as Morph
.import "shapes/cubic.js" as Cubic

// Match each of the five outlines to the circle once per engine. Only
// geometry is shared. Each delegate animates its own progress.
var shapes = [Material.getGem, Material.getSunny, Material.getCookie4Sided,
              Material.getVerySunny, Material.getCookie6Sided]
var morphs = []

function path(index, progress, size) {
    if (!morphs[index])
        morphs[index] = new Morph.Morph(shapes[index](), Material.getCircle())

    // Reuse one segment instead of allocating an array of cubics per frame.
    let d = ""
    const segment = new Cubic.MutableCubic(new Array(8))
    morphs[index].forEachCubic(progress, segment, function(c) {
        if (!d)
            d = "M " + c.anchor0X * size + " " + c.anchor0Y * size
        d += " C " + c.control0X * size + " " + c.control0Y * size
           + " " + c.control1X * size + " " + c.control1Y * size
           + " " + c.anchor1X * size + " " + c.anchor1Y * size
    })
    return d + " Z"
}
