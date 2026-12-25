#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Particle
    import Picture
    import Picture_Coder
    import Testing
    import Threefry

    extension Allocations {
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
            Self.record("Particle.Cards.raster", expected: 1) { Benchmark.consume(cards.raster) }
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
            Self.record("Particle.Light.raster", expected: 1) { Benchmark.consume(light.raster) }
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
            Self.record("Particle.Light.sum", expected: 1) { Benchmark.consume(light.sum) }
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
            Self.record("Particle.Trace.init(_:tolerance:)", expected: 9) { Benchmark.consume(Particle.Trace(path, tolerance: 1.5)) }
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
