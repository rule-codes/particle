public import Rate

extension Particle {
    public struct Formation<Grain: Sendable, Setting: Sendable, Failure: Swift.Error>: Sendable {
        public var steps: [Step]
        public var rate: Rate

        public init(_ steps: [Step], rate: Rate) {
            self.steps = steps
            self.rate = rate
        }
    }
}
