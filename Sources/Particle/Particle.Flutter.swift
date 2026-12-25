public import Picture
import Product_Macro

extension Particle {
    @Memberwise
    public struct Flutter: Sendable, Hashable {
        public var spin: Angle.Radian.Value<Double> = .zero

        public var spinning: Angle.Radian.Value<Double> = .zero

        public var tumble: Angle.Radian.Value<Double> = .zero

        public var tumbling: Angle.Radian.Value<Double> = .zero

        public var sway: Double = 0

        public var swaying: Angle.Radian.Value<Double> = .zero

        public var phase: Angle.Radian.Value<Double> = .zero
    }
}

extension Particle.Flutter {
    public static var still: Self { Self() }
}
