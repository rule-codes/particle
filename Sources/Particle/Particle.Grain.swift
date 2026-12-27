public import Picture

extension Particle {
    public struct Grain: Sendable, Hashable {
        public var index: Ordinal
        public var draws: Particle.Draws
        public var radius: Double
        public var brightness: Double
        public var tone: Double
        public var phase: Double
        public var hue: Int

        public init(
            index: Ordinal,
            draws: Particle.Draws,
            radius: Double,
            brightness: Double,
            tone: Double,
            phase: Double,
            hue: some BinaryInteger
        ) {
            self.index = index
            self.draws = draws
            self.radius = radius
            self.brightness = brightness
            self.tone = tone
            self.phase = phase
            self.hue = Int(clamping: hue)
        }
    }
}

extension Particle.Grain {
    public init(_ particle: Ordinal, at index: Ordinal, of population: Particle.Population, style: Style) {
        let draws = population.draws(of: particle)
        let look = draws.stream(1)
        self.init(
            index: index,
            draws: draws,
            radius: style.radius(sort: look[0], size: look[1]),
            brightness: style.brightness.least + style.brightness.spread * look[2],
            tone: style.tone * (look[3] - 0.5),
            phase: 2 * Double.pi * look[4],
            hue: Particle.cell(look[5] * 1000, from: 0, below: 1000)
        )
    }
}
