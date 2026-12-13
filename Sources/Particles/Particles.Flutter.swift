public import Picture

extension Particles {
    public struct Flutter: Sendable, Hashable {
        public var spin: Angle.Radian.Value<Double>

        public var spinning: Angle.Radian.Value<Double>

        public var tumble: Angle.Radian.Value<Double>

        public var tumbling: Angle.Radian.Value<Double>

        public var sway: Double

        public var swaying: Angle.Radian.Value<Double>

        public var phase: Angle.Radian.Value<Double>

        public init(
            spin: Angle.Radian.Value<Double> = .zero,
            spinning: Angle.Radian.Value<Double> = .zero,
            tumble: Angle.Radian.Value<Double> = .zero,
            tumbling: Angle.Radian.Value<Double> = .zero,
            sway: Double = 0,
            swaying: Angle.Radian.Value<Double> = .zero,
            phase: Angle.Radian.Value<Double> = .zero
        ) {
            self.spin = spin
            self.spinning = spinning
            self.tumble = tumble
            self.tumbling = tumbling
            self.sway = sway
            self.swaying = swaying
            self.phase = phase
        }
    }
}

extension Particles.Flutter {
    public static var still: Self { Self() }
}
