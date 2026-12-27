#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Particle
    import Picture
    import Picture_Coder
    import Rate
    import Testing
    import Threefry

    extension Allocations {
        struct Row: Particle.Form {
            let height: Double

            func cast(_ grains: [Int], in setting: Double) -> Particle.Formation<Int, Double, Never>.Cast {
                .init(
                    order: { _ in 0 },
                    pose: { _ in .init { _ in Particle.Dot(x: setting, y: height, radius: 1, color: .white, strength: 1) } }
                )
            }
        }

        static func formation() throws -> Particle.Formation<Int, Double, Never> {
            .init(
                [
                    .init(Row(height: 0)),
                    .init(Row(height: 9), by: { _ in Particle.Passage(from: .zero, to: Rational(2), each: Rational(2)) }),
                ],
                rate: try Rate(24)
            )
        }

        static let trace = Particle.Trace(through: [Point(x: 0, y: 0, z: 0), Point(x: 3, y: 0, z: 0), Point(x: 3, y: 4, z: 0)])

        @Test
        func `Walk making by hand`() throws {
            let formation = try Self.formation()
            Self.record("Particle.Formation.Walk.init(_:_:in:)", expected: 13) {
                Benchmark.consume(Particle.Formation<Int, Double, Never>.Walk(formation, [1], in: 1))
            }
        }

        @Test
        func `Walk dot by hand`() throws {
            let formation = try Self.formation()
            let walk = Particle.Formation<Int, Double, Never>.Walk(formation, [1], in: 1)
            let clock = walk.clock(Rational(1))
            let poses = walk.poses(clock)
            Self.record("Particle.Formation.Walk.dot(_:_:_:)", expected: 0) { Benchmark.consume(walk.dot(0, poses, clock)) }
        }

        @Test
        func `Walk light by hand`() throws {
            let formation = try Self.formation()
            let walk = Particle.Formation<Int, Double, Never>.Walk(formation, [1], in: 1)
            Self.record("Particle.Formation.Walk.light(at:shutter:frame:persistence:faintest:)", expected: 14) {
                Benchmark.consume(walk.light(at: Rational(1), shutter: .closed, frame: .unit, persistence: 0, faintest: 0))
            }
        }

        @Test
        func `Points home by hand`() throws {
            let points = try #require(Particle.Points([Point(x: 0, y: 0, z: 0)]))
            let draws = Particle.Draws(seed: Threefry.Key(1, 1), particle: 1)
            Self.record("Particle.Points.home(_:)", expected: 0) { Benchmark.consume(points.home(draws)) }
        }

        @Test
        func `Trace length by hand`() throws {
            let trace = try #require(Self.trace)
            Self.record("Particle.Trace.length", expected: 0) { Benchmark.consume(trace.length) }
        }

        @Test
        func `Trace place by hand`() throws {
            let trace = try #require(Self.trace)
            Self.record("Particle.Trace.place(along:)", expected: 0) { Benchmark.consume(trace.place(along: 4)) }
        }

        @Test
        func `Trace unbroken by hand`() throws {
            let trace = try #require(Self.trace)
            Self.record("Particle.Trace.unbroken(from:to:)", expected: 0) { Benchmark.consume(trace.unbroken(from: 5, to: 1)) }
        }

        @Test
        func `Trace home by hand`() throws {
            let trace = try #require(Self.trace)
            let draws = Particle.Draws(seed: Threefry.Key(1, 1), particle: 1)
            Self.record("Particle.Trace.home(_:)", expected: 0) { Benchmark.consume(trace.home(draws)) }
        }

        @Test
        func `Cards adding by hand`() {
            var cards = Particle.Cards(frame: .unit)
            let card = Particle.Card(center: .zero, across: .zero, along: .zero, color: .black)
            Self.record("Particle.Cards.add(_:)", expected: 1) { Benchmark.consume(cards.add(card)) }
        }

        @Test
        func `Cards element by hand`() {
            let cards = Particle.Cards(frame: .unit)
            Self.record("Particle.Cards.element", expected: 7) { Benchmark.consume(cards.element) }
        }

        @Test
        func `Cards image by hand`() {
            let cards = Particle.Cards(frame: .unit)
            Self.record("Particle.Cards.image", expected: 1) { Benchmark.consume(cards.image) }
        }

        @Test
        func `Cards raster by hand`() {
            let cards = Particle.Cards(frame: .unit)
            Self.record("Particle.Cards.raster", expected: 1) { do { Benchmark.consume(try cards.raster) } catch {} }
        }

        @Test
        func `Cards raster through a renderer by hand`() {
            let cards = Particle.Cards(frame: .unit)
            let renderer = Picture.Renderer.absent
            Self.record("Particle.Cards.raster(through:)", expected: 1) { do { Benchmark.consume(try cards.raster(through: renderer)) } catch {} }
        }

        @Test
        func `Cards writing by hand`() {
            let cards = Particle.Cards(frame: .unit)
            var writer = Picture.Coder.Writer()
            Self.record("Particle.Cards.write(into:)", expected: 1) { do { Benchmark.consume(try cards.write(into: &writer)) } catch {} }
        }

        @Test
        func `Drift cast by hand`() {
            let spread = Particle.Drift.Spread(least: 1.5, spread: 1.5)
            let drift = Particle.Drift(
                Particle.Population(seed: Threefry.Key(1, 1), count: 1),
                in: .unit,
                across: spread,
                down: spread,
                sway: Particle.Drift.Sway(reach: 1.5, rate: 1.5),
                twinkle: Particle.Drift.Twinkle(least: 1.5, depth: 1.5, rate: 1.5, phase: 1.5),
                radius: spread,
                color: .black
            )
            let draws = drift.grains
            Self.record("Particle.Drift.cast(_:in:)", expected: 1) { Benchmark.consume(drift.cast(draws, in: ())) }
        }

        @Test
        func `Light adding light by hand`() {
            var light = Particle.Light(frame: .unit)
            let other = light
            Self.record("Particle.Light.add(_: Particle.Light)", expected: 1) { do { Benchmark.consume(try light.add(other)) } catch {} }
        }

        @Test
        func `Light adding a mote by hand`() {
            var light = Particle.Light(frame: .unit)
            let mote = Particle.Mote(position: .zero, radius: 1.5, color: .black)
            Self.record("Particle.Light.add(_: Particle.Mote)", expected: 1) { Benchmark.consume(light.add(mote)) }
        }

        @Test
        func `Light adding dots by hand`() {
            var light = Particle.Light(frame: .unit)
            let dots = [Particle.Dot(mote: Particle.Mote(position: .zero, radius: 1.5, color: .black))]
            Self.record("Particle.Light.add(_:persistence:faintest:)", expected: 1) { Benchmark.consume(light.add(dots)) }
        }

        @Test
        func `Light adding a trail by hand`() {
            var light = Particle.Light(frame: .unit)
            let motes = [Particle.Mote(position: .zero, radius: 1.5, color: .black)]
            Self.record("Particle.Light.add(trail:persistence:)", expected: 1) { Benchmark.consume(light.add(trail: motes)) }
        }

        @Test
        func `Light element by hand`() {
            let light = Particle.Light(frame: .unit)
            Self.record("Particle.Light.element", expected: 9) { Benchmark.consume(light.element) }
        }

        @Test
        func `Light image by hand`() {
            let light = Particle.Light(frame: .unit)
            Self.record("Particle.Light.image", expected: 1) { Benchmark.consume(light.image) }
        }

        @Test
        func `Light raster by hand`() {
            let light = Particle.Light(frame: .unit)
            Self.record("Particle.Light.raster", expected: 1) { do { Benchmark.consume(try light.raster) } catch {} }
        }

        @Test
        func `Light raster through a renderer by hand`() {
            let light = Particle.Light(frame: .unit)
            let renderer = Picture.Renderer.absent
            Self.record("Particle.Light.raster(through:)", expected: 1) { do { Benchmark.consume(try light.raster(through: renderer)) } catch {} }
        }

        @Test
        func `Light sum by hand`() {
            let light = Particle.Light(frame: .unit)
            Self.record("Particle.Light.sum", expected: 1) { do { Benchmark.consume(try light.sum) } catch {} }
        }

        @Test
        func `Light writing by hand`() {
            let light = Particle.Light(frame: .unit)
            var writer = Picture.Coder.Writer()
            Self.record("Particle.Light.write(into:)", expected: 1) { do { Benchmark.consume(try light.write(into: &writer)) } catch {} }
        }

        @Test
        func `Trace of a path by hand`() {
            let path = Picture.Plane.Path.circle(center: .zero, radius: 1.5)
            Self.record("Particle.Trace.init(_:tolerance:)", expected: 4) { Benchmark.consume(Particle.Trace(path, tolerance: 1.5)) }
        }

        @Test
        func `Shockwave style by hand`() {
            Self.record(
                "Particle.Shockwave.Style.init(radius:reach:travel:pen:least:soft:softened:color:finish:fall:trail:glow:)",
                expected: 1
            ) {
                Benchmark.consume(
                    Particle.Shockwave.Style(radius: 4, reach: 40, pen: 2, least: 1, color: .white, finish: .black, glow: nil)
                )
            }
        }
    }
#endif
