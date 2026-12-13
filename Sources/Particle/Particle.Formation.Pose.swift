extension Particle.Formation {
    public struct Pose: Sendable {
        public var view: Particle.View?
        public var dot: @Sendable (Grain) -> Particle.Dot

        public init(view: Particle.View? = nil, dot: @escaping @Sendable (Grain) -> Particle.Dot) {
            self.view = view
            self.dot = dot
        }
    }
}
