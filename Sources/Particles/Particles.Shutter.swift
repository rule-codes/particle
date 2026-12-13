public import Picture

extension Particles {
    public struct Shutter: Sendable, Hashable {
        public var open: Rational

        public var samples: Cardinal

        public init(open: Rational, samples: Cardinal) {
            self.open = open
            self.samples = samples
        }
    }
}

extension Particles.Shutter {
    public static var closed: Self { Self(open: .zero, samples: 1) }

    public func instants(closing instant: Rational) -> [Rational] {
        guard Int(clamping: samples) > 1, open.polarity == .positive else { return [instant] }
        return Timeline.instants(samples, from: instant - open, to: instant, weights: Swift.repeatElement(Rational.one, count: Int(clamping: samples) - 1))
    }

    public func seconds(closing instant: Rational) -> [Double] {
        instants(closing: instant).map { $0.approximation(as: Double.self) }
    }
}
