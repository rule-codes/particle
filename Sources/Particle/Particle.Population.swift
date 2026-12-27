public import Picture
public import Threefry

extension Particle {
    public struct Population: Sendable, Hashable {
        public var seed: Threefry.Key

        public var count: Cardinal

        public init(seed: Threefry.Key, count: Cardinal) {
            self.seed = seed
            self.count = count
        }
    }
}

extension Particle.Population {
    public func draws(of particle: Ordinal, stream: Ordinal = .zero) -> Particle.Draws {
        Particle.Draws(seed: seed, particle: particle, stream: stream)
    }

    public var particles: some Swift.Sequence<Ordinal> {
        (0..<Int(clamping: count).magnitude).lazy.map { Ordinal($0) }
    }
}
