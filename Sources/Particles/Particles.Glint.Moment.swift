import Picture

extension Particles.Glint {
    public struct Moment: Sendable, Hashable {
        public var swept: Double
        public var light: Double

        public init(swept: Double, light: Double = 1) {
            self.swept = swept
            self.light = light
        }
    }
}

extension Particles.Glint.Moment {
    public static let hidden = Self(swept: 0)

    public static let resting = Self(swept: 1)
}
