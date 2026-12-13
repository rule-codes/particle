public import Picture
public import Timeline

extension Particles.Shockwave {
    public struct Style: Sendable {
        public var radius: Double

        public var reach: Double

        public var travel: Easing<Double>

        public var pen: Double

        public var least: Double

        public var soft: Double

        public var softened: Double

        public var color: Picture.Color

        public var finish: Picture.Color

        public var fall: Easing<Double>

        public var trail: Trail?

        public var glow: Picture.Glow?

        public init(
            radius: Double,
            reach: Double,
            travel: Easing<Double> = .linear,
            pen: Double,
            least: Double,
            soft: Double = 0,
            softened: Double = 0,
            color: Picture.Color,
            finish: Picture.Color,
            fall: Easing<Double> = .power(1),
            trail: Trail? = nil,
            glow: Picture.Glow?
        ) {
            self.radius = radius
            self.reach = reach
            self.travel = travel
            self.pen = pen
            self.least = least
            self.soft = soft
            self.softened = softened
            self.color = color
            self.finish = finish
            self.fall = fall
            self.trail = trail
            self.glow = glow
        }
    }
}
