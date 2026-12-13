extension Particles.Spiral {
    public struct Polar: Sendable, Hashable {
        public var distance: Double

        public var arm: Ordinal

        public var aside: Double

        public var height: Double

        public init(distance: Double, arm: Ordinal, aside: Double, height: Double) {
            self.distance = distance
            self.arm = arm
            self.aside = aside
            self.height = height
        }
    }
}
