public import Picture
import Product_Macro

extension Particle.Shockwave {
    @Memberwise
    public struct Ring: Sendable, Hashable {
        public var radius: Double
        public var pen: Double

        public var softness: Double = 0
        public var light: Double
        public var color: Picture.Color
    }
}

extension Particle.Shockwave.Ring {
    public func light(at distance: Double) -> Double {
        guard pen > 0 else { return 0 }
        return light * Swift.max(0, 1 - (distance - radius).magnitude / pen)
    }
}
