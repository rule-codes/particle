public import Picture

extension Particle.Formation {
    public struct Cast: Sendable {
        public var pose: @Sendable (Particle.Clock) -> Pose
        public var order: @Sendable (Grain) -> Double
        public var behind: @Sendable (Particle.Clock) -> Picture
        public var over: @Sendable (Particle.Clock, Picture) -> Picture

        public init(
            order: @escaping @Sendable (Grain) -> Double,
            behind: @escaping @Sendable (Particle.Clock) -> Picture = { _ in [] },
            over: @escaping @Sendable (Particle.Clock, Picture) -> Picture = { $1 },
            pose: @escaping @Sendable (Particle.Clock) -> Pose
        ) {
            self.pose = pose
            self.order = order
            self.behind = behind
            self.over = over
        }
    }
}
