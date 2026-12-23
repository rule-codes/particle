import Picture

extension Particle.Shockwave {
    public struct Moment: Sendable, Hashable {
        public var spread: Double

        public init(spread: Double) {
            self.spread = spread
        }
    }
}
