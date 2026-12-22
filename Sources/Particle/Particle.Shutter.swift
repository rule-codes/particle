public import Picture

extension Particle {
    public struct Shutter: Sendable, Hashable {
        public var open: Rational

        public var samples: Cardinal

        public init(open: Rational, samples: Cardinal) {
            self.open = open
            self.samples = samples
        }
    }
}

extension Particle.Shutter {
    public static var closed: Self { Self(open: .zero, samples: 1) }

    public func instants(closing instant: Rational) -> [Rational] {
        sampled(closing: instant) { $0 }
    }

    public func seconds(closing instant: Rational) -> [Double] {
        sampled(closing: instant) { $0.approximation(as: Double.self) }
    }

    private func sampled<Value>(closing instant: Rational, _ value: (Rational) -> Value) -> [Value] {
        let count = Int(clamping: samples)
        guard count > 1, open.polarity == .positive else { return [value(instant)] }
        let gap: Rational
        do throws(Rational.Error) {
            gap = try open.divided(by: Rational(count - 1))
        } catch {
            preconditionFailure("More than one sample leaves a gap")
        }
        let opened = instant - open
        return (0..<count).map { value(opened + Rational($0) * gap) }
    }
}
