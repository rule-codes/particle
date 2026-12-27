import Numeric
import Particle
import Testing

extension `Particle Tests` {
    @Suite
    struct `Cards are paper laid far to near` {}
}

extension `Particle Tests`.`Cards are paper laid far to near` {
    typealias Tests = `Particle Tests`

    static let frame = Tests.rectangle(0, 0, 100, 100)
    static let red = Picture.Color(red: 1, green: 0, blue: 0)
    static let blue = Picture.Color(red: 0, green: 0, blue: 1)

    static func coverage(_ cards: Particle.Cards) throws -> Double {
        try cards.raster.pixels.reduce(0) { $0 + Double($1.alpha) }
    }

    @Test
    func `A card covers its area, sharp or blurred, turned or not`() throws {
        for blur in [0.0, 2.0, 7.0] {
            for cut in Particle.Card.Cut.allCases {
                var cards = Particle.Cards(frame: Self.frame)
                let (c, s) = (Double.cos(0.4), Double.sin(0.4))
                cards.add(Particle.Card(center: Tests.at(50.3, 49.6), across: Vector(x: 12 * c, y: 12 * s), along: Vector(x: -5 * s, y: 5 * c), cut: cut, color: Self.red, blur: blur))
                let area = cut == .rectangle ? 4 * 12 * 5.0 : Double.pi * 12 * 5
                #expect(try abs(Self.coverage(cards) - area) < (cut == .rectangle ? 0.01 : 0.06) * area)
            }
        }
    }

    @Test
    func `A nearer card hides a farther one, whatever order they were added in`() throws {
        let far = Particle.Card(center: Tests.at(50, 50), across: Vector(x: 20, y: 0), along: Vector(x: 0, y: 20), color: Self.blue, distance: 9)
        let near = Particle.Card(center: Tests.at(50, 50), across: Vector(x: 10, y: 0), along: Vector(x: 0, y: 10), color: Self.red, distance: 4)
        for order in [[far, near], [near, far]] {
            var cards = Particle.Cards(frame: Self.frame)
            for element in order { cards.add(element) }
            let middle = try #require(cards.raster[x: 50, y: 50])
            #expect(middle.color.red == 1 && middle.color.blue == 0 && middle.alpha == 1)
            #expect(try cards.raster[x: 35, y: 50]?.color.blue == 1)
        }
    }

    @Test
    func `A piece turned edge-on to the eye is thin, and it is lit by how squarely it faces`() throws {
        let view = Particle.View(camera: try Tests.camera(), viewport: Tests.rectangle(0, 0, 1920, 1080))
        let place = Point<3, Double>(x: 0.3, y: -0.2, z: 0)
        let facing = Particle.Pose(place: place, across: Vector(x: 1, y: 0, z: 0), along: Vector(x: 0, y: 1, z: 0))
        let edge = Particle.Pose(place: place, across: Vector(x: 1, y: 0, z: 0), along: Vector(x: 0, y: 0, z: 1))
        let square = try #require(Particle.Card(facing, width: 1, height: 1, color: Self.red, shade: 0.5, through: view))
        let thin = try #require(Particle.Card(edge, width: 1, height: 1, color: Self.red, shade: 0.5, through: view))
        #expect(abs(square.brightness - 1) < 1e-3)
        #expect(thin.brightness < 0.52)
        let area = { (card: Particle.Card) in abs(card.across.x * card.along.y - card.across.y * card.along.x) }
        #expect(area(thin) < 0.05 * area(square))
    }

    @Test
    func `A piece glints where its normal halves the way between the light and the eye, from either side`() throws {
        let sheen = Particle.Sheen(toward: try Vector<3, Double>(x: 0, y: 1, z: 1).unit, sharpness: 30, strength: 0.9)
        let tilted = Vector<3, Double>(x: 0, y: Double.sin(Double.pi / 8), z: Double.cos(Double.pi / 8))
        let back = Vector<3, Double>(x: -tilted.x, y: -tilted.y, z: -tilted.z)
        #expect(abs(sheen.glint(normal: tilted) - 0.9) < 1e-9)
        #expect(sheen.glint(normal: back) == sheen.glint(normal: tilted))
        #expect(sheen.glint(normal: Vector(x: 0, y: 0, z: 1)) < 0.1)
        #expect(sheen.glint(normal: Vector(x: 1, y: 0, z: 0)) == 0)
        let against = Particle.Sheen(toward: try Vector<3, Double>(x: 0, y: 0, z: -1).unit, sharpness: 1, strength: 0.5)
        #expect(against.glint(normal: Vector(x: 0, y: 0, z: 1)) == 0.5)
        #expect(Particle.Sheen(toward: .z, strength: .infinity).glint(normal: Vector(x: 0, y: 0, z: 1)) == 0)
    }

    @Test
    func `A piece without a sheen does not glint, and a full glint is the light's colour`() throws {
        let view = Particle.View(camera: try Tests.camera(), viewport: Tests.rectangle(0, 0, 1920, 1080))
        let pose = Particle.Pose(place: Point(x: 0.3, y: -0.2, z: 0), across: Vector(x: 1, y: 0, z: 0), along: Vector(x: 0, y: 1, z: 0))
        let plain = try #require(Particle.Card(pose, width: 1, height: 1, color: Self.red, through: view))
        #expect(plain.glint == 0)
        let eye = Particle.Sheen(toward: .z, sharpness: 1, strength: 1, color: Self.blue)
        let lit = try #require(Particle.Card(pose, width: 1, height: 1, color: Self.red, sheen: eye, through: view))
        #expect(lit.glint > 0.99)
        #expect(lit.shine == Self.blue)
        var cards = Particle.Cards(frame: Self.frame)
        cards.add(Particle.Card(center: Tests.at(50, 50), across: Vector(x: 10, y: 0), along: Vector(x: 0, y: 10), color: Self.red, glint: 1, shine: Self.blue))
        let middle = try #require(cards.raster[x: 50, y: 50])
        #expect(middle.color.red == 0 && middle.color.blue == 1 && middle.alpha == 1)
        var half = Particle.Cards(frame: Self.frame)
        half.add(Particle.Card(center: Tests.at(50, 50), across: Vector(x: 10, y: 0), along: Vector(x: 0, y: 10), color: Self.red.faded(by: 0.5), glint: 1, shine: Self.blue))
        #expect(try abs(#require(half.raster[x: 50, y: 50]).color.blue - 0.5) < 1e-6)
    }

    @Test
    func `A card is drawn within its extent, and the disc of its reach holds that extent`() throws {
        let frame = Tests.rectangle(-40, -40, 180, 180)
        for scale in [1.0, 2.5] {
            for (index, particle) in Tests.population.particles.prefix(60).enumerated() {
                let draws = Tests.population.draws(of: particle)
                let angle = 2 * Double.pi * draws[0]
                let skew = 0.6 * (draws[1] - 0.5)
                let (c, s) = (Double.cos(angle), Double.sin(angle))
                let (u, v) = (Double.cos(angle + Double.pi / 2 + skew), Double.sin(angle + Double.pi / 2 + skew))
                let card = Particle.Card(
                    center: Tests.at(10 + 80 * draws[2], 10 + 80 * draws[3]),
                    across: Vector(x: 14 * draws[4] * c, y: 14 * draws[4] * s),
                    along: Vector(x: 9 * draws[5] * u, y: 9 * draws[5] * v),
                    cut: index % 2 == 0 ? .rectangle : .ellipse,
                    color: Self.red,
                    blur: 4 * draws[6] * draws[6]
                )
                var cards = Particle.Cards(frame: frame, scale: scale)
                cards.add(card)
                let extent = card.extent(scale: scale)
                let raster = try cards.raster
                for row in (0..<Int(raster.height.rawValue)) {
                    for column in (0..<Int(raster.width.rawValue)) {
                        guard let pixel = raster[x: Ordinal(UInt(column)), y: Ordinal(UInt(row))], pixel.alpha > 0 else { continue }
                        let (x, y) = (-40 + (Double(column) + 0.5) / scale, -40 + (Double(row) + 0.5) / scale)
                        #expect(x >= extent.llx.underlying && x <= extent.urx.underlying && y >= extent.lly.underlying && y <= extent.ury.underlying)
                    }
                }
                let corner = Tests.at(extent.urx.underlying, extent.ury.underlying)
                let (dx, dy) = (corner[0] - card.center[0], corner[1] - card.center[1])
                #expect(abs((dx * dx + dy * dy).squareRoot() - card.reach(scale: scale)) < 1e-9)
                if card.cut == .rectangle {
                    let area = 4 * abs(card.across.x * card.along.y - card.across.y * card.along.x)
                    #expect(try abs(Self.coverage(cards) / (scale * scale) - area) < 0.01 * area + 1e-6)
                }
            }
        }
    }

    @Test
    func `A faded card fades its paper and its glint alike`() throws {
        let card = Particle.Card(center: Tests.at(50, 50), across: Vector(x: 10, y: 0), along: Vector(x: 0, y: 10), color: Self.red, glint: 0.5, shine: Self.blue)
        #expect(card.faded(by: 1) == card)
        var cards = Particle.Cards(frame: Self.frame)
        cards.add(card.faded(by: 0.25))
        var whole = Particle.Cards(frame: Self.frame)
        whole.add(card)
        let (faded, full) = (try #require(cards.raster[x: 50, y: 50]), try #require(whole.raster[x: 50, y: 50]))
        #expect(abs(faded.alpha - 0.25) < 1e-6)
        #expect(abs(faded.color.red - 0.25 * full.color.red) < 1e-6 && abs(faded.color.blue - 0.25 * full.color.blue) < 1e-6)
    }

    @Test
    func `Of two cards at one distance the one added later is on top`() throws {
        let red = Particle.Card(center: Tests.at(50, 50), across: Vector(x: 20, y: 0), along: Vector(x: 0, y: 20), color: Self.red)
        let blue = Particle.Card(center: Tests.at(50, 50), across: Vector(x: 20, y: 0), along: Vector(x: 0, y: 20), color: Self.blue)
        for order in [[red, blue], [blue, red]] {
            var cards = Particle.Cards(frame: Self.frame)
            for card in order { cards.add(card) }
            #expect(try cards.raster[x: 50, y: 50]?.color.blue == (order[1] == blue ? 1 : 0))
        }
    }
}

extension `Particle Tests`.`Cards are paper laid far to near` {
    static func alone(_ card: Particle.Card) throws -> Raster<Picture.Pixel> {
        var cards = Particle.Cards(frame: frame)
        cards.add(card)
        return try cards.raster
    }

    @Test
    func `Cards on a frame whose pixels cannot be counted have no raster, and the renderer is told why`() throws {
        for frame in [Tests.rectangle(0, 0, 1e19, 1), Tests.rectangle(0, .nan, 1, 1), Tests.rectangle(0, 0, 4e9, 4e9)] {
            let cards = Particle.Cards(frame: frame)
            #expect(throws: Raster<Picture.Pixel>.Error.count) { try cards.raster }
            #expect(throws: Picture.Renderer.Error.drawing(Picture.Image.Failure(Raster<Picture.Pixel>.Error.count))) {
                try cards.raster(through: .absent)
            }
        }
        for scale in [0, -2, .infinity, .nan] as [Double] { #expect(Particle.Cards(frame: Self.frame, scale: scale).scale == 1) }
    }

    @Test
    func `A card without area, at no place or outside the frame draws nothing`() throws {
        let flat = Vector<2, Double>(x: 0, y: 0)
        let (wide, high) = (Vector<2, Double>(x: 9, y: 0), Vector<2, Double>(x: 0, y: 9))
        let cards = [
            Particle.Card(center: Tests.at(50, 50), across: flat, along: high, color: Self.red),
            Particle.Card(center: Tests.at(50, 50), across: wide, along: flat, color: Self.red),
            Particle.Card(center: Tests.at(50, 50), across: Vector(x: .infinity, y: 0), along: high, color: Self.red),
            Particle.Card(center: Tests.at(.nan, 50), across: wide, along: high, color: Self.red),
            Particle.Card(center: Tests.at(50, .infinity), across: wide, along: high, color: Self.red),
            Particle.Card(center: Tests.at(-1e300, 50), across: wide, along: high, color: Self.red),
            Particle.Card(center: Tests.at(50, 1e300), across: wide, along: high, color: Self.red),
            Particle.Card(center: Tests.at(50, 50), across: wide, along: Vector(x: 5, y: 0), cut: .ellipse, color: Self.red),
        ]
        for card in cards { #expect(try Self.alone(card).pixels.allSatisfy { $0 == .transparent }) }
    }

    @Test
    func `A glint that is no number is none`() throws {
        var card = Particle.Card(center: Tests.at(50, 50), across: Vector(x: 9, y: 0), along: Vector(x: 0, y: 9), color: Self.red, shine: Self.blue)
        let plain = try Self.alone(card)
        card.glint = .nan
        #expect(try Self.alone(card) == plain)
    }

    @Test
    func `An ellipse covers the pixel at its very centre whole, and one thinner than a pixel in part`() throws {
        let round = Particle.Card(center: Tests.at(50.5, 50.5), across: Vector(x: 9, y: 0), along: Vector(x: 0, y: 9), cut: .ellipse, color: Self.red)
        #expect(try Self.alone(round)[x: 50, y: 50]?.alpha == 1)
        let thin = Particle.Card(center: Tests.at(50.5, 50.5), across: Vector(x: 9, y: 0), along: Vector(x: 0, y: 0.125), cut: .ellipse, color: Self.red)
        #expect(try Self.alone(thin)[x: 50, y: 50]?.alpha == 0.25)
    }

    @Test
    func `A card's edge is at least half a pixel soft, at a scale that is no scale as at 1, and no piece is seen from behind`() throws {
        let card = Particle.Card(center: Tests.at(50, 50), across: Vector(x: 9, y: 0), along: Vector(x: 0, y: 9), color: Self.red)
        #expect(card.softness(scale: 2) == 0.25)
        for scale in [0, -1, .infinity, .nan] as [Double] { #expect(card.softness(scale: scale) == 0.5) }
        let view = Particle.View(camera: try Tests.camera(), viewport: Tests.rectangle(0, 0, 1920, 1080))
        let behind = Particle.Pose(place: Point(x: 0.3, y: -0.2, z: 20), across: Vector(x: 1, y: 0, z: 0), along: Vector(x: 0, y: 1, z: 0))
        #expect(Particle.Card(behind, width: 1, height: 1, color: Self.red, through: view) == nil)
        let near = Point<3, Double>(x: 0.3, y: -0.2, z: 8.8)
        #expect(view.sight(of: near) == nil)
    }
}
