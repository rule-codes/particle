#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import ISO_14496_22
    import Mesh
    import Particle
    import Picture
    import Picture_Coder
    import Rate
    import Testing
    import Threefry
    import Typesetting
    import Vector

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

        static let frame = Picture.Plane.Rectangle(llx: 0, lly: 0, urx: 1000, ury: 600)

        static func camera() throws -> Picture.Scene.Camera {
            try .init(distance: 1600, scale: 1, viewport: frame, near: 40, far: 20000, depth: .unit)
        }

        static func font() -> ISO.`14496`.`22`.FontFile {
            let square: [UInt8] = [
                0, 1, 0, 0, 0, 0, 1, 144, 2, 188, 0, 3, 0, 0, 1, 1, 1, 1,
                0, 0, 1, 144, 0, 0, 254, 112, 0, 0, 0, 0, 2, 188, 0, 0,
            ]
            return ISO.`14496`.`22`.FontFile(
                data: [],
                head: ISO.`14496`.`22`.HeadTable(unitsPerEm: 1000),
                hhea: ISO.`14496`.`22`.HheaTable(
                    ascender: 800,
                    descender: -200,
                    lineGap: 100,
                    advanceWidthMax: 500,
                    numberOfHMetrics: 2
                ),
                hmtx: ISO.`14496`.`22`.HmtxTable(
                    hMetrics: [.init(advanceWidth: 500, leftSideBearing: 0), .init(advanceWidth: 500, leftSideBearing: 0)],
                    leftSideBearings: [],
                    numberOfHMetrics: 2
                ),
                maxp: ISO.`14496`.`22`.MaxpTable(numGlyphs: 2),
                cmap: ISO.`14496`.`22`.CmapTable(version: 0, encodingRecords: [], unicodeMapping: [0x41: 1]),
                name: ISO.`14496`.`22`.NameTable(format: 0, nameRecords: [], strings: [:]),
                post: ISO.`14496`.`22`.PostTable(
                    version: ISO.`14496`.`22`.Fixed(integer: 3, fraction: 0),
                    italicAngle: 0,
                    underlinePosition: -100,
                    underlineThickness: 50,
                    isFixedPitch: false
                ),
                os2: nil,
                loca: ISO.`14496`.`22`.LocaTable(offsets: [0, 0, 34]),
                glyf: ISO.`14496`.`22`.GlyfTable(data: square.map(Byte.init(_:)), tableOffset: 0),
                kern: nil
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

        @Test
        func `Formation and step making by hand`() throws {
            let rate = try Rate(24)
            let row = Row(height: 0)
            Self.record("Particle.Formation.Step.init(_:by:sharp:solid:dimming:)", expected: 0) {
                Benchmark.consume(Particle.Formation<Int, Double, Never>.Step(row))
            }
            let steps = [Particle.Formation<Int, Double, Never>.Step(row)]
            Self.record("Particle.Formation.init(_:rate:)", expected: 0) {
                Benchmark.consume(Particle.Formation<Int, Double, Never>(steps, rate: rate))
            }
        }

        @Test
        func `Walk seeing by hand`() throws {
            let walk = Particle.Formation<Int, Double, Never>.Walk(try Self.formation(), [1], in: 1)
            let clock = walk.clock(Rational(1))
            Self.record("Particle.Formation.Walk.clock(_:opened:)", expected: 0) { Benchmark.consume(walk.clock(Rational(1))) }
            Self.record("Particle.Formation.Walk.poses(_:)", expected: 5) { Benchmark.consume(walk.poses(clock)) }
            Self.record("Particle.Formation.Walk.behind(_:)", expected: 0) { Benchmark.consume(walk.behind(clock)) }
            Self.record("Particle.Formation.Walk.over(_:_:)", expected: 2) { Benchmark.consume(walk.over(clock, [])) }
        }

        @Test
        func `Surface home by hand`() throws {
            let mesh = Mesh<Point<3, Double>>.box(lower: Point(x: -1, y: -1, z: -1), upper: Point(x: 1, y: 1, z: 1))
            let surface = try #require(Particle.Surface(mesh))
            let draws = Particle.Draws(seed: Threefry.Key(1, 1), particle: 1)
            Self.record("Particle.Surface.home(_:)", expected: 1) { Benchmark.consume(surface.home(draws)) }
        }

        @Test
        func `Text homes by hand`() throws {
            let text = try Typesetting.Text("A", font: Self.font(), size: 100)
            let origin = Picture.Plane.Point<2>([10, 200])
            Self.record("Particle.Points.init(_:spacing:seed:)", expected: 17) {
                Benchmark.consume(Particle.Points(text, spacing: 3))
            }
            Self.record("Particle.Trace.init(filling:at:spacing:column:gap:seed:)", expected: 35) {
                Benchmark.consume(
                    Particle.Trace(filling: text, at: origin, spacing: 3, column: 4, gap: 8, seed: Threefry.Key(1, 2))
                )
            }
        }

        @Test
        func `View by hand`() throws {
            let camera = try Self.camera()
            Self.record("Particle.View.init(camera:viewport:model:focus:)", expected: 0) {
                Benchmark.consume(Particle.View(camera: camera, viewport: Self.frame))
            }
            let view = Particle.View(camera: camera, viewport: Self.frame)
            Self.record("Particle.View.sight(of:)", expected: 0) {
                Benchmark.consume(view.sight(of: Point(x: 0, y: 0, z: 0)))
            }
            Self.record("Particle.View.direction(_:)", expected: 0) {
                Benchmark.consume(view.direction(Vector(x: 0, y: 0, z: 1)))
            }
            let pose = Particle.Pose(
                place: Point(x: 0, y: 0, z: 0),
                across: Vector(x: 1, y: 0, z: 0),
                along: Vector(x: 0, y: 1, z: 0)
            )
            Self.record("Particle.Card.init(_:width:height:cut:color:shade:sheen:through:)", expected: 0) {
                Benchmark.consume(Particle.Card(pose, width: 10, height: 10, color: .white, through: view))
            }
        }

        @Test
        func `Confetti cards by hand`() throws {
            let view = Particle.View(camera: try Self.camera(), viewport: Self.frame)
            let confetti = Particle.Confetti(
                pieces: Particle.Confetti.burst(
                    from: Point(x: 0, y: 0, z: 0),
                    Particle.Population(seed: Threefry.Key(5, 1), count: 1),
                    colours: [.white]
                )
            )
            Self.record("Particle.Confetti.cards(after:through:clearing:)", expected: 1) {
                Benchmark.consume(confetti.cards(after: 0.2, through: view))
            }
        }
    }
#endif
