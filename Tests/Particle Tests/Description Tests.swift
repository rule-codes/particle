import Particle
import Picture_CPU
import Picture_Coder
import Standard_Library_Extensions
import Synchronization
import Testing

extension `Particle Tests` {
    @Suite
    struct `Light and cards are descriptions, drawn by the renderer that draws them` {}
}

extension `Particle Tests`.`Light and cards are descriptions, drawn by the renderer that draws them` {
    static func at(_ x: Double, _ y: Double) -> Picture.Plane.Point<2> { .init([x, y]) }

    static let frame = Picture.Plane.Rectangle(llx: 0, lly: 0, urx: 120, ury: 80)

    static func mote(_ index: Int) -> Particle.Mote {
        let t = Double(index)
        return Particle.Mote(
            position: at(7.3 + (t * 37.1).truncatingRemainder(dividingBy: 104), 5.9 + (t * 23.7).truncatingRemainder(dividingBy: 70)),
            radius: 0.4 + (t * 0.37).truncatingRemainder(dividingBy: 3),
            color: Picture.Color(red: 1, green: Float(0.3 + (t * 0.13).truncatingRemainder(dividingBy: 0.7)), blue: 0.4),
            strength: 0.5 + (t * 0.21).truncatingRemainder(dividingBy: 1.5),
            blur: (t * 0.31).truncatingRemainder(dividingBy: 2)
        )
    }

    static var light: Particle.Light {
        var light = Particle.Light(frame: frame, scale: 1.5)
        for element in (0..<40).map(mote) { light.add(element) }
        light.add(
            trail: (0..<6).map { step in
                var mote = mote(50)
                mote.position = at(20 + Double(step) * 9.5, 30 + Double(step) * 3.25)
                return mote
            },
            persistence: 0.5
        )
        light.add(trail: [mote(51), mote(52), mote(53), mote(54)])
        var other = Particle.Light(frame: frame, scale: 1.5, footprint: 2)
        for element in (60..<70).map(mote) { other.add(element) }
        do throws(Particle.Light.Error) {
            try light.add(other)
        } catch {
            preconditionFailure("the other light covers the same rectangle at the same scale")
        }
        return light
    }

    static var cards: Particle.Cards {
        var cards = Particle.Cards(frame: frame)
        for (index, t) in (0..<12).map(Double.init).enumerated() {
            let (x, y) = (9 - t * 0.5, t * 0.8)
            cards.add(
                Particle.Card(
                    center: at(10 + (t * 31.3).truncatingRemainder(dividingBy: 100), 8 + (t * 17.9).truncatingRemainder(dividingBy: 64)),
                    across: Vector(x: x, y: y),
                    along: Vector(x: -y * 0.45, y: x * 0.45),
                    cut: index.isMultiple(of: 3) ? .ellipse : .rectangle,
                    color: Picture.Color(red: Float(0.2 + (t * 0.17).truncatingRemainder(dividingBy: 0.8)), green: 0.5, blue: 0.9),
                    brightness: 0.6 + (t * 0.03),
                    blur: (t * 0.4).truncatingRemainder(dividingBy: 2),
                    distance: (t * 7.7).truncatingRemainder(dividingBy: 10)
                )
            )
        }
        return cards
    }

    static func digest(_ raster: Raster<Picture.Pixel>) -> UInt64 {
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for pixel in raster.pixels {
            for component in [pixel.color.red, pixel.color.green, pixel.color.blue, pixel.alpha] {
                let bits = component.bitPattern
                for byte in [bits & 0xff, bits >> 8 & 0xff, bits >> 16 & 0xff, bits >> 24] {
                    hash = (hash ^ UInt64(byte)) &* 0x100_0000_01b3
                }
            }
        }
        return hash
    }

    static func element(_ light: Particle.Light) -> Picture.Element {
        .layer(Picture.Layer([.fill(area, .image(light.image))], operator: .lighter))
    }

    static func element(_ cards: Particle.Cards) -> Picture.Element {
        .fill(area, .image(cards.image))
    }

    static func drawn(_ picture: Picture) throws -> Raster<Picture.Pixel> {
        var raster = Raster<Picture.Pixel>(width: 120, height: 80, repeating: Picture.Color(red: 0.05, green: 0.05, blue: 0.1).pixel)
        try Picture.Renderer.cpu.render(picture, into: &raster)
        return raster
    }

    static let recorded: [String: UInt64] = [
        "bloomed": 18_172_267_169_337_734_766, "cards": 5_932_918_199_839_255_343, "cards drawn": 9_196_228_173_540_443_515,
        "light": 6_805_933_833_124_377_133, "light drawn": 454_025_631_783_596_875,
    ]

    @Test
    func `Light and cards draw the pixels they drew before they were descriptions`() throws {
        let light = Self.light
        let cards = Self.cards
        let drawn: [String: UInt64] = [
            "light": Self.digest(light.raster),
            "light drawn": Self.digest(try Self.drawn([Self.element(light)])),
            "cards": Self.digest(cards.raster),
            "cards drawn": Self.digest(try Self.drawn([Self.element(cards)])),
            "bloomed": Self.digest(try Self.drawn(Picture([Self.element(cards), Self.element(light)]).bloom(in: Self.frame, deviation: 4))),
        ]
        #expect(drawn == Self.recorded, "\(drawn.sorted { $0.key < $1.key })")
    }

    @Test
    func `An image of light or cards names them and holds no pixels, and equal ones are equal and hash alike`() {
        let (light, other) = (Self.light, Self.light)
        var moved = Self.light
        moved.add(Self.mote(99))
        #expect(light == other && light.hashValue == other.hashValue && light != moved)
        #expect(light.image == other.image && light.image.hashValue == other.image.hashValue)
        #expect(light.image != moved.image)
        guard case .drawing(let named) = light.image.content else {
            Issue.record("a light's image holds pixels")
            return
        }
        #expect(named.drawing(as: Particle.Light.self) == light)
        let (cards, again) = (Self.cards, Self.cards)
        #expect(cards.image == again.image && cards.image.hashValue == again.image.hashValue)
        guard case .drawing(let laid) = cards.image.content else {
            Issue.record("cards' image holds pixels")
            return
        }
        #expect(laid.drawing(as: Particle.Cards.self) == cards)
    }

    @Test
    func `A renderer draws a light's image as the image of its raster, bit for bit`() throws {
        let light = Self.light
        let held = Picture.Image(light.raster, placement: Picture.Transform(rows: [[1 / 1.5, 0, 0], [0, 1 / 1.5, 0]]))
        let element = Picture.Element.layer(Picture.Layer([.fill(Self.area, .image(held))], operator: .lighter))
        #expect(try Self.drawn([Self.element(light)]) == Self.drawn([element]))
        let cards = Self.cards
        let laid = Picture.Element.fill(Self.area, .image(Picture.Image(cards.raster)))
        #expect(try Self.drawn([Self.element(cards)]) == Self.drawn([laid]))
    }

    final class Count: Sendable {
        let drawn = Atomic<Int>(0)

        var value: Int { drawn.load(ordering: .sequentiallyConsistent) }
    }

    struct Counted: Picture.Image.Drawing {
        let light: Particle.Light
        let count: Count

        static func == (first: Self, second: Self) -> Bool { first.light == second.light }

        func hash(into hasher: inout Hasher) { hasher.combine(light) }

        func raster(through renderer: Picture.Renderer) throws(Picture.Renderer.Error) -> Raster<Picture.Pixel> {
            count.drawn.add(1, ordering: .sequentiallyConsistent)
            return try light.raster(through: renderer)
        }
    }

    static func counted(_ count: Count) -> Picture {
        let placements = [0.0, 1, 2].map { shift in Picture.Transform(rows: [[1 / 1.5, 0, shift], [0, 1 / 1.5, 0]]) }
        return Picture(placements.map { placement in Picture.Element.fill(area, .image(Picture.Image(Counted(light: light, count: count), placement: placement))) })
    }

    @Test
    func `Building light draws nothing, and a renderer drawing a picture that shows it three times draws it once`() throws {
        let count = Count()
        let picture = Self.counted(count)
        #expect(picture == Self.counted(count))
        #expect(count.value == 0)
        let renderer = Picture.Renderer.cpu
        var raster = Raster<Picture.Pixel>(width: 120, height: 80, repeating: .transparent)
        try renderer.render(picture, into: &raster)
        #expect(count.value == 1)
    }

    @Test
    func `Every stored property of a light and a mote is written, and lights that differ are written apart`() throws {
        let labels = { (value: Any) in Mirror(reflecting: value).children.map { $0.label ?? "" } }
        #expect(labels(Self.light) == ["frame", "scale", "footprint", "width", "height", "additions"])
        #expect(labels(Self.mote(0)) == ["position", "radius", "color", "strength", "blur"])
        var moved = Self.light
        moved.add(Self.mote(99))
        var trailed = Self.light
        trailed.add(trail: [Self.mote(1), Self.mote(2)], persistence: 0.25)
        let lights = [Self.light, moved, trailed, Particle.Light(frame: Self.frame), Particle.Light(frame: Self.frame, scale: 2)]
        let bytes = try lights.map { try Picture([Self.element($0)]).bytes() }
        #expect(Set(bytes).count == lights.count)
        #expect(try Picture([Self.element(Self.light)]).bytes() == bytes[0])
    }

    @Test func `a light and cards are written in the picture's form and read back as they were`() throws {
        var light = Self.light
        light.add(trail: (1...100).map(Self.mote), persistence: 0.25)
        try light.add(Particle.Light(frame: light.frame, scale: light.scale, footprint: light.footprint))
        var cards = Particle.Cards(frame: Self.frame, scale: 2)
        for index in (0..<100) {
            cards.add(.init(center: Self.at(Double(index), 20), across: Vector([3, 1]), along: Vector([-1, 4]), cut: .ellipse, color: .white, glint: 0.5, blur: 1))
        }
        let picture: Picture = [Self.element(light), .fill(Self.area, .image(cards.image))]
        let bytes = try picture.bytes()
        let read = try Picture(bytes: bytes, drawings: Particle.Light.self, Particle.Cards.self)
        #expect(read == picture)
        #expect(try read.bytes() == bytes)
    }

    static var area: Picture.Plane.Path {
        let corners: [Picture.Plane.Point<2>] = [at(0, 0), at(120, 0), at(120, 80), at(0, 80)]
        let sides = zip(corners, corners.dropFirst() + corners.prefix(1)).map { Picture.Plane.Path.Segment.line(.init(start: $0, end: $1)) }
        return Picture.Plane.Path(subpaths: [.init(start: corners[0], segments: sides, isClosed: true)])
    }
}
