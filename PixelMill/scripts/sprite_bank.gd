extends RefCounted

static var cache := {}

# Preserve local material colour. Separate ramps give leather and skin
# different midtones, while neutral steel picks up cool reflected light.
const RAMPS = [
    ["101322","242937","3b4454","566375","748591","98a8af","becbd0","dee6e4","fff7df"],
    ["1e1724","432932","6b3930","965038","bd7350","da9164","efb082","ffd1a0","ffe9c7"],
    ["171523","38252a","593931","775039","986942","b58756","d7a875","efc992","ffe7c0"],
    ["101526","192d40","25465b","316075","447f89","659ea2","8fbcba","b3d8cd","e5efe1"],
    ["211324","512031","852631","bd3b2a","e95d28","ff8a30","ffb74a","ffdc79","fff9cf"]
]

static func sprite(source: Texture2D, hero: bool) -> Texture2D:
    if cache.has(source): return cache[source]
    var img := source.get_image()
    if img.is_compressed(): img.decompress()
    img.convert(Image.FORMAT_RGBA8)
    var size := img.get_size()
    img.resize(size.x/2,size.y/2,Image.INTERPOLATE_BILINEAR)
    var colors: Array[Color] = []
    for ramp in RAMPS:
        for hex in ramp: colors.append(Color(hex))
    var fx := source.resource_path.contains("arcs")
    for y in img.get_height():
        for x in img.get_width():
            var p := img.get_pixel(x,y)
            if p.a < .24:
                img.set_pixel(x,y,Color.TRANSPARENT)
                continue
            var l := p.r*.299+p.g*.587+p.b*.114
            var ramp := 0
            if p.r-p.b>.055 and p.r>p.g:
                if p.r-p.g>.22 and not hero: ramp=4
                elif hero and p.r-p.g>.055 and p.g-p.b>.025: ramp=1
                else: ramp=2
            elif p.b-p.r>.065 or p.g-p.r>.06: ramp=3
            var level := clampi(int(l*8.6+(.79 if hero else .53)),0,8)
            var paint := colors[ramp*9+level].lerp(p,.32)
            paint.a = p.a if fx else smoothstep(.25,.68,p.a)
            img.set_pixel(x,y,paint)
    img.resize(size.x,size.y,Image.INTERPOLATE_NEAREST)
    var result := ImageTexture.create_from_image(img)
    cache[source] = result
    return result
