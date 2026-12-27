import Numeric
import Particle
import Picture_CPU
import Testing

extension `Particle Tests` {
    @Suite
    struct `Light adds every mote's whole light` {}
}

extension `Particle Tests`.`Light adds every mote's whole light` {
    typealias Tests = `Particle Tests`

    static let frame = Tests.rectangle(0, 0, 120, 80)
    static let color = Picture.Color(red: 1, green: 0.6, blue: 0.3)

    static func close(_ a: SIMD4<Float>, _ b: SIMD4<Float>, within tolerance: Float = 1e-4) -> Bool {
        let scale = Swift.max(abs(b.x), abs(b.y), abs(b.z), abs(b.w), 1e-6)
        return abs(a.x - b.x) <= tolerance * scale && abs(a.y - b.y) <= tolerance * scale
            && abs(a.z - b.z) <= tolerance * scale && abs(a.w - b.w) <= tolerance * scale
    }

    @Test
    func `A mote adds its whole light wherever it falls between pixel centres, of any size`() throws {
        for radius in [0.2, 0.7, 1.5, 6.0] {
            let mote = Particle.Mote(position: Tests.at(40, 30), radius: radius, color: Self.color, strength: 0.8)
            let whole = Particle.Light(frame: Self.frame).total(of: mote)
            for offset in [0.0, 0.13, 0.5, 0.77] {
                var light = Particle.Light(frame: Self.frame)
                var moved = mote
                moved.position = Tests.at(40 + offset, 30 + offset / 3)
                light.add(moved)
                #expect(try Self.close(light.sum, whole))
            }
        }
        let mote = Particle.Mote(position: Tests.at(40, 30), radius: 2, color: Self.color)
        let pixel = Self.color.pixel
        let expected = SIMD4<Float>(pixel.color.red, pixel.color.green, pixel.color.blue, pixel.alpha) * Float(Double.pi * 4 / 3)
        #expect(Self.close(Particle.Light(frame: Self.frame).total(of: mote), expected, within: 1e-6))
    }

    @Test
    func `A sharp mote is about as bright at its centre as the sprite it stands for`() throws {
        var light = Particle.Light(frame: Self.frame)
        light.add(Particle.Mote(position: Tests.at(40.5, 30.5), radius: 8, color: Self.color))
        let center = try #require(light.raster[x: 40, y: 30])
        #expect(abs(center.color.red - Self.color.pixel.color.red) < 0.03 * Self.color.pixel.color.red)
    }

    @Test
    func `A blur spreads a mote's light without changing it`() throws {
        var sharp = Particle.Light(frame: Self.frame)
        var blurred = Particle.Light(frame: Self.frame)
        let mote = Particle.Mote(position: Tests.at(60, 40), radius: 1, color: Self.color)
        sharp.add(mote)
        var wide = mote
        wide.blur = 9
        blurred.add(wide)
        #expect(try Self.close(sharp.sum, blurred.sum))
        #expect(try #require(blurred.raster[x: 60, y: 40]).color.red < #require(sharp.raster[x: 60, y: 40]).color.red / 10)
    }

    @Test
    func `A streak spreads the light of its trail along the way and keeps it`() throws {
        let start = Particle.Mote(position: Tests.at(20.3, 20.1), radius: 1.2, color: Self.color, strength: 1.5)
        for end in [Tests.at(90.7, 61.2), Tests.at(21, 20.1), Tests.at(20.3, 70), Tests.at(100, 20.1)] {
            var finish = start
            finish.position = end
            let trail = (0...6).map { step in
                var mote = start
                let share = Double(step) / 6
                mote.position = Tests.at(start.position[0] + (end[0] - start.position[0]) * share, start.position[1] + (end[1] - start.position[1]) * share)
                return mote
            }
            var streak = Particle.Light(frame: Self.frame)
            streak.add(trail: trail)
            var still = Particle.Light(frame: Self.frame)
            still.add(start)
            #expect(try Self.close(streak.sum, still.sum))
        }
    }

    @Test
    func `A persistence brightens a streak by a power of how much its length dims it, and 1 keeps its middle as bright as the still mote`() throws {
        let mote = Particle.Mote(position: Tests.at(20.5, 40.5), radius: 4, color: Self.color)
        var end = mote
        end.position = Tests.at(100.5, 40.5)
        var still = Particle.Light(frame: Self.frame)
        var centred = mote
        centred.position = Tests.at(60.5, 40.5)
        still.add(centred)
        let full = still.gain(of: [mote, end], persistence: 1)
        #expect(abs(full - 15 * 80 / (16 * 4.0)) < 1e-9)
        #expect(still.gain(of: [mote, mote], persistence: 1) == 1)
        #expect(still.gain(of: [mote, end], persistence: 0) == 1)
        for persistence in [0.0, 0.6, 1] {
            var streak = Particle.Light(frame: Self.frame)
            streak.add(trail: [mote, end], persistence: persistence)
            let gain = Float(Double.exp(persistence * Double.log(full)))
            #expect(try Self.close(streak.sum, still.sum * gain, within: 1e-3))
        }
        var kept = Particle.Light(frame: Self.frame)
        kept.add(trail: [mote, end], persistence: 1)
        let (middle, centre) = (try #require(kept.raster[x: 60, y: 40]).color.red, try #require(still.raster[x: 60, y: 40]).color.red)
        #expect(abs(middle - centre) < 0.05 * centre)
        var nearer = end
        nearer.position = Tests.at(50.5, 40.5)
        #expect(still.gain(of: [mote, nearer], persistence: 1) < full)
    }

    @Test
    func `A long streak shows no dashes along its way`() throws {
        let start = Particle.Mote(position: Tests.at(10, 40.5), radius: 0.6, color: Self.color)
        var end = start
        end.position = Tests.at(110, 40.5)
        var light = Particle.Light(frame: Self.frame)
        light.add(trail: [start, end])
        let raster = try light.raster
        let row = (20...100).compactMap { raster[x: Ordinal(UInt($0)), y: 40]?.color.red }
        let mean = row.reduce(0, +) / Float(row.count)
        #expect(row.allSatisfy { abs($0 - mean) < 0.01 * mean })
    }

    @Test
    func `Dots that are not sharp and have moved leave the streak of their motes`() throws {
        let start = Particle.Mote(position: Tests.at(20, 40), radius: 1.2, color: Self.color)
        var end = start
        end.position = Tests.at(90, 40)
        var dotted = Particle.Light(frame: Self.frame)
        dotted.add([Particle.Dot(mote: start), Particle.Dot(mote: end)], persistence: 0.25)
        var streak = Particle.Light(frame: Self.frame)
        streak.add(trail: [start, end], persistence: 0.25)
        #expect(try dotted.raster == streak.raster)
    }

    @Test
    func `A still particle draws as a point`() throws {
        let mote = Particle.Mote(position: Tests.at(33.4, 21.9), radius: 1.1, color: Self.color, strength: 0.7, blur: 0.4)
        var point = Particle.Light(frame: Self.frame)
        point.add(mote)
        var trail = Particle.Light(frame: Self.frame)
        trail.add(trail: Array(repeating: mote, count: 6))
        #expect(try point.raster == trail.raster)
    }

    @Test
    func `Light is the same raster whatever the renderer's thread count`() throws {
        var light = Particle.Light(frame: Self.frame)
        for particle in Tests.population.particles {
            let draws = Tests.population.draws(of: particle)
            let at = Tests.at(120 * draws[0], 80 * draws[1])
            var end = Particle.Mote(position: at, radius: 0.3 + 2 * draws[2], color: Self.color, strength: 0.2)
            let start = end
            end.position = Tests.at(at[0] + 10 * (draws[3] - 0.5), at[1] + 10 * (draws[4] - 0.5))
            light.add(trail: [start, end])
        }
        let picture: Picture = [light.element]
        let rasters = try (0..<2).map { _ in
            var raster = try Raster<Picture.Pixel>(width: 120, height: 80, repeating: Picture.Pixel(color: .init(red: 0.01, green: 0.02, blue: 0.03), alpha: 1))
            try Picture.Renderer.cpu.render(picture, into: &raster)
            return raster
        }
        #expect(rasters.allSatisfy { $0 == rasters[0] })
        let lit = try #require(rasters[0][x: 60, y: 40])
        #expect(lit.alpha == 1)
    }

    @Test
    func `Light drawn into a picture adds to what is behind`() throws {
        var light = Particle.Light(frame: Self.frame)
        light.add(Particle.Mote(position: Tests.at(60.5, 40.5), radius: 5, color: Self.color))
        let backdrop = Picture.Pixel(color: .init(red: 0.1, green: 0.1, blue: 0.1), alpha: 1)
        var raster = try Raster<Picture.Pixel>(width: 120, height: 80, repeating: backdrop)
        try Picture.Renderer.cpu.render([light.element], into: &raster)
        let own = try #require(light.raster[x: 60, y: 40])
        let drawn = try #require(raster[x: 60, y: 40])
        #expect(abs(drawn.color.red - (0.1 + own.color.red)) < 1e-5)
        #expect(raster[x: 5, y: 5] == backdrop)
    }
}

extension `Particle Tests`.`Light adds every mote's whole light` {
    @Test
    func `Light spread in parts adds up to the light spread at once`() throws {
        let motes = Tests.population.particles.map { particle in
            let draws = Tests.population.draws(of: particle)
            return Particle.Mote(position: Tests.at(120 * draws[0], 80 * draws[1]), radius: 2 * draws[2], color: Self.color)
        }
        var whole = Particle.Light(frame: Self.frame)
        for element in motes { whole.add(element) }
        var parts = Particle.Light(frame: Self.frame)
        for chunk in stride(from: 0, to: motes.count, by: 300) {
            var part = Particle.Light(frame: Self.frame)
            for element in motes[chunk..<min(chunk + 300, motes.count)] { part.add(element) }
            try parts.add(part)
        }
        #expect(try Self.close(parts.sum, whole.sum))
        #expect(throws: Particle.Light.Error.mismatch) { try parts.add(Particle.Light(frame: Tests.rectangle(0, 0, 10, 10))) }
    }
}

extension `Particle Tests`.`Light adds every mote's whole light` {
    @Test
    func `A frame whose pixels cannot be counted has no raster, and the renderer is told why`() throws {
        let frames = [
            Tests.rectangle(0, 0, 1e19, 1), Tests.rectangle(0, 0, 1, .infinity), Tests.rectangle(.nan, 0, 1, 1), Tests.rectangle(0, 0, 4e9, 4e9),
        ]
        for frame in frames {
            let light = Particle.Light(frame: frame)
            #expect(throws: Raster<Picture.Pixel>.Error.count) { try light.raster }
            #expect(throws: Raster<Picture.Pixel>.Error.count) { try light.sum }
            #expect(throws: Picture.Renderer.Error.drawing(Picture.Image.Failure(Raster<Picture.Pixel>.Error.count))) {
                try light.raster(through: .absent)
            }
        }
        #expect(try Particle.Light(frame: Tests.rectangle(5, 5, -3, 2)).raster.isEmpty)
    }

    @Test
    func `A mote or a streak past any edge, however far, adds nothing`() throws {
        for (x, y) in [(1e300, 40), (-1e300, 40), (60, 1e300), (60, -1e300), (1e19, 40), (60, -1e19), (.nan, 40), (60, .infinity), (-1e6, -1e6)] as [(Double, Double)] {
            var light = Particle.Light(frame: Self.frame)
            let mote = Particle.Mote(position: Tests.at(x, y), radius: x == -1e6 ? 1.2e6 : 2, color: Self.color)
            var end = mote
            end.position = Tests.at(x + 3, y + 3)
            light.add(mote)
            light.add(trail: [mote, end])
            #expect(try light.sum == .zero)
        }
        var light = Particle.Light(frame: Self.frame)
        let start = Particle.Mote(position: Tests.at(-1e300, 40), radius: 2, color: Self.color)
        var end = start
        end.position = Tests.at(1e300, 40)
        light.add(trail: [start, end])
        #expect(try light.sum == .zero)
    }

    @Test
    func `A mote that only reaches into the first or the last row or column still lights it`() throws {
        for (x, y) in [(60.5, -0.6), (60.5, 80.6), (-0.6, 40.5), (120.6, 40.5)] {
            var light = Particle.Light(frame: Self.frame)
            light.add(Particle.Mote(position: Tests.at(x, y), radius: 1, color: Self.color))
            #expect(try light.sum.w > 0)
        }
    }

    @Test
    func `A mote far larger than the frame lights it evenly, as brightly as its middle`() throws {
        for radius in [8000.0, 1e12] {
            var light = Particle.Light(frame: Self.frame)
            light.add(Particle.Mote(position: Tests.at(60, 40), radius: radius, color: Self.color))
            let pixel = Self.color.pixel.color
            #expect(try light.raster.pixels.allSatisfy { abs($0.color.red - pixel.red) < 1e-3 && abs($0.color.blue - pixel.blue) < 1e-3 })
        }
    }

    @Test
    func `A streak far longer than the frame lights it as a shorter one of the same light per length does`() throws {
        func streak(_ reach: Double, along: (x: Double, y: Double)) throws -> Raster<Picture.Pixel> {
            var start = Particle.Mote(position: Tests.at(60 - reach * along.x, 40 - reach * along.y), radius: 4, color: Self.color, strength: reach / 1000)
            let first = start
            start.position = Tests.at(60 + reach * along.x, 40 + reach * along.y)
            var light = Particle.Light(frame: Self.frame)
            light.add(trail: [first, start])
            return try light.raster
        }
        for along in [(1.0, 0.0), (0.6, 0.8), (0.0, 1.0)] {
            let (long, short) = (try streak(1e14, along: along), try streak(1000, along: along))
            let middle = try #require(short[x: 60, y: 40]).color.red
            #expect(middle > 0)
            #expect(zip(long.pixels, short.pixels).allSatisfy { abs($0.color.red - $1.color.red) < 0.02 * middle })
        }
    }

    @Test
    func `A light of no true scale has the scale 1, a trail of nothing adds nothing, and a gain past every number is 1`() {
        for scale in [0, -2, .infinity, .nan] as [Double] { #expect(Particle.Light(frame: Self.frame, scale: scale).scale == 1) }
        var light = Particle.Light(frame: Self.frame)
        light.add(trail: [Particle.Mote]())
        light.add([Particle.Dot]())
        #expect(light == Particle.Light(frame: Self.frame))
        let mote = Particle.Mote(position: Tests.at(20, 40), radius: 1, color: Self.color)
        var end = mote
        end.position = Tests.at(100, 40)
        #expect(light.gain(of: [mote, end], persistence: 1e6) == 1)
    }

    @Test
    func `A mote without strength, or of a strength past every number, adds nothing`() throws {
        for strength in [0, .infinity, .nan] as [Double] {
            var light = Particle.Light(frame: Self.frame)
            light.add(Particle.Mote(position: Tests.at(60, 40), radius: 2, color: Self.color, strength: strength))
            #expect(try light.sum == .zero)
        }
    }

    @Test
    func `Dots of which one is sharp leave only the last, a point`() {
        let mote = Particle.Mote(position: Tests.at(20, 40), radius: 1.2, color: Self.color)
        var end = mote
        end.position = Tests.at(90, 40)
        var dotted = Particle.Light(frame: Self.frame)
        dotted.add([Particle.Dot(mote: mote, sharp: true), Particle.Dot(mote: end)])
        var point = Particle.Light(frame: Self.frame)
        point.add(end)
        #expect(dotted == point)
        var faint = Particle.Light(frame: Self.frame)
        faint.add([Particle.Dot(mote: mote), Particle.Dot(mote: end)], faintest: 1)
        #expect(faint == Particle.Light(frame: Self.frame))
    }

    @Test
    func `A still trail and still dots are one mote, and a dot is sharp when its shutter is`() {
        let mote = Particle.Mote(position: Tests.at(20, 40), radius: 1.2, color: Self.color)
        var point = Particle.Light(frame: Self.frame)
        point.add(mote)
        var trail = Particle.Light(frame: Self.frame)
        trail.add(trail: [mote, mote, mote])
        #expect(trail == point)
        var dots = Particle.Light(frame: Self.frame)
        dots.add([Particle.Dot(mote: mote), Particle.Dot(mote: mote)])
        #expect(dots == point)
        #expect(Particle.Dot(x: 1, y: 2, radius: 1, color: .white, strength: 1, shutter: .sharp).sharp)
        #expect(!Particle.Dot(x: 1, y: 2, radius: 1, color: .white, strength: 1).sharp)
    }

    @Test
    func `A step of a quarter of a pixel is a piece of its own, as wide as its own motes`() throws {
        var first = Particle.Mote(position: Tests.at(60, 40.5), radius: 20, color: Self.color)
        let start = first
        first.position = Tests.at(60.25, 40.5)
        let last = Particle.Mote(position: Tests.at(100, 40.5), radius: 1, color: Self.color)
        var light = Particle.Light(frame: Self.frame)
        light.add(trail: [start, first, last])
        #expect(try #require(light.raster[x: 42, y: 40]).alpha > 0)
    }
}
