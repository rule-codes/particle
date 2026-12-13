public import Picture

extension Particles.Twinkle {
    public struct Style: Sendable, Hashable {
        public var rays: [Ray]
        public var color: Picture.Color
        public var core: Picture.Color
        public var base: Double
        public var radius: Double
        public var turn: Double

        public init(rays: [Ray], color: Picture.Color, core: Picture.Color, base: Double = 0, radius: Double, turn: Double) {
            self.rays = rays
            self.color = color
            self.core = core
            self.base = base
            self.radius = radius
            self.turn = turn
        }
    }
}
