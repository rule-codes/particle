public import Picture
public import Threefry

extension Particles {
    public struct Draws: Sendable, Hashable {
        public let seed: Threefry.Key

        public let particle: Ordinal

        public let stream: Ordinal

        public init(seed: Threefry.Key, particle: Ordinal, stream: Ordinal = .zero) {
            self.seed = seed
            self.particle = particle
            self.stream = stream
        }
    }
}

extension Particles.Draws {
    public var threefry: Threefry.Draws {
        Threefry.Draws(key: seed, item: UInt64(particle), stream: UInt64(stream))
    }

    public subscript(index: Ordinal) -> Double {
        threefry.unit(at: UInt64(index), as: Double.self)
    }

    public func pair(_ pair: Ordinal) -> (first: Double, second: Double) {
        threefry.pair(at: UInt64(pair), as: Double.self)
    }

    public func stream(_ stream: Ordinal) -> Self {
        Self(seed: seed, particle: particle, stream: stream)
    }
}
