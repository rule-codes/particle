extension Particle.Formation {
    public struct Step: Sendable {
        public var form: any Particle.Form<Grain, Setting, Failure>
        public var passage: (@Sendable (Setting) -> Particle.Passage)?
        public var dimming: @Sendable (Grain, Double) -> Double
        public var sharp: Bool
        public var solid: Bool

        public init(
            _ form: some Particle.Form<Grain, Setting, Failure>,
            by passage: (@Sendable (Setting) -> Particle.Passage)? = nil,
            sharp: Bool = false,
            solid: Bool = false,
            dimming: @escaping @Sendable (Grain, Double) -> Double = { _, _ in 1 }
        ) {
            self.form = form
            self.passage = passage
            self.sharp = sharp
            self.solid = solid
            self.dimming = dimming
        }
    }
}
