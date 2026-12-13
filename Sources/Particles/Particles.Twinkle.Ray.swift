import Picture

extension Particles.Twinkle {
    public struct Ray: Sendable, Hashable {
        public var angle: Double
        public var length: Double
        public var width: Double

        public init(angle: Double, length: Double, width: Double) {
            self.angle = angle
            self.length = length
            self.width = width
        }
    }
}
