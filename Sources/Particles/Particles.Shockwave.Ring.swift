public import Picture

extension Particles.Shockwave {
    public struct Ring: Sendable, Hashable {
        public var radius: Double
        public var pen: Double

        public var softness: Double
        public var light: Double
        public var color: Picture.Color

        public init(radius: Double, pen: Double, softness: Double = 0, light: Double, color: Picture.Color) {
            self.radius = radius
            self.pen = pen
            self.softness = softness
            self.light = light
            self.color = color
        }
    }
}

extension Particles.Shockwave.Ring {
    public func light(at distance: Double) -> Double {
        guard pen > 0 else { return 0 }
        return light * Swift.max(0, 1 - Swift.abs(distance - radius) / pen)
    }
}
