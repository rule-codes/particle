import Numeric
import Picture

extension Particle.Twinkle {
    public struct Moment: Sendable, Hashable {
        public var shone: Double

        public init(shone: Double) {
            self.shone = shone
        }
    }
}

extension Particle.Twinkle.Moment {
    public static let hidden = Self(shone: 0)

    public static let resting = Self(shone: 1)

    public var shine: Double {
        guard shone > 0, shone < 1 else { return 0 }
        return Double.sin(Double.pi * shone)
    }
}
