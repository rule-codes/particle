public import Picture
import Product_Macro

extension Particle.Twinkle {
    @Memberwise
    public struct Style: Sendable, Hashable {
        public var rays: [Ray]
        public var color: Picture.Color
        public var core: Picture.Color
        public var base: Double = 0
        public var radius: Double
        public var turn: Double
    }
}
