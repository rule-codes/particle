import Picture

extension Particles.Shockwave {
    public struct Moment: Sendable, Hashable {
        public var spread: Double

        public init(spread: Double) {
            self.spread = spread
        }
    }
}

extension Particles.Shockwave.Moment {
    public static let hidden = Self(spread: -1)

    public static let resting = Self(spread: 1)
}
