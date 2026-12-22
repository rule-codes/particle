#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Particle
    import Picture
    import Testing

    extension Allocations {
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
