import Picture

extension Particle.Glint {
    public struct Moment: Sendable, Hashable {
        public var swept: Double
        public var light: Double

        public init(swept: Double, light: Double = 1) {
            self.swept = swept
            self.light = light
        }
    }
}

extension Particle.Glint.Moment {
    public static let hidden = Self(swept: 0)

    public static let resting = Self(swept: 1)
}
