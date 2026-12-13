public import Picture

extension Particles.Shockwave.Style {
    public struct Trail: Sendable, Hashable {
        public var count: Cardinal
        public var lag: Double
        public var fade: Double

        public init(count: Cardinal, lag: Double, fade: Double) {
            self.count = count
            self.lag = lag
            self.fade = fade
        }
    }
}
