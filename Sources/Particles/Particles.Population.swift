public import Picture
public import Threefry

extension Particles {
    public struct Population: Sendable, Hashable {
        public var seed: Threefry.Key

        public var count: Cardinal

        public init(seed: Threefry.Key, count: Cardinal) {
            self.seed = seed
            self.count = count
        }
    }
}

extension Particles.Population {
    public func draws(of particle: Ordinal, stream: Ordinal = .zero) -> Particles.Draws {
        Particles.Draws(seed: seed, particle: particle, stream: stream)
    }

    public var particles: some Swift.Sequence<Ordinal> {
        (0..<Int(clamping: count)).lazy.map { Ordinal(UInt($0)) }
    }
}
