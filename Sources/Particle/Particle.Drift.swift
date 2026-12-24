import Numeric
public import Picture

extension Particle {
    public struct Drift: Sendable, Hashable {
        public var population: Particle.Population
        public var box: Picture.Plane.Rectangle
        public var across: Spread
        public var down: Spread
        public var sway: Sway
        public var twinkle: Twinkle
        public var radius: Spread
        public var color: Picture.Color
        public var strength: Double

        public init(
            _ population: Particle.Population,
            in box: Picture.Plane.Rectangle,
            across: Spread,
            down: Spread,
            sway: Sway,
            twinkle: Twinkle,
            radius: Spread,
            color: Picture.Color,
            strength: Double = 1
        ) {
            self.population = population
            self.box = box
            self.across = across
            self.down = down
            self.sway = sway
            self.twinkle = twinkle
            self.radius = radius
            self.color = color
            self.strength = strength
        }
    }
}

extension Particle.Drift: Particle.Form {
    public typealias Grain = Particle.Draws
    public typealias Setting = Void
    public typealias Failure = Never

    public func cast(_ grains: [Particle.Draws], in setting: Void) -> Particle.Formation<Particle.Draws, Void, Never>.Cast {
        Particle.Formation<Particle.Draws, Void, Never>.Cast(
            order: { _ in 0 },
            pose: { clock in
                Particle.Formation<Particle.Draws, Void, Never>.Pose { draws in
                    Particle.Dot(mote: mote(of: draws, after: clock.seconds))
                }
            }
        )
    }
}

extension Particle.Drift {
    public var grains: [Particle.Draws] {
        population.particles.map { population.draws(of: $0) }
    }

    public func mote(of draws: Particle.Draws, after seconds: Double) -> Particle.Mote {
        let (left, top) = (box.llx.underlying, box.lly.underlying)
        let (width, height) = (box.urx.underlying - left, box.ury.underlying - top)
        let x = Self.wrapped(width * draws[0] + seconds * across.value(draws[1]), within: width)
        let y = Self.wrapped(height * draws[2] + seconds * down.value(draws[3]), within: height)
        let swayed = sway.reach * Double.sin(sway.rate * seconds + 2 * Double.pi * draws[6])
        let shine = twinkle.least + twinkle.depth * Double.sin(twinkle.rate * seconds + twinkle.phase * draws[4])
        return Particle.Mote(
            position: Picture.Plane.Point<2>([left + x + swayed, top + y]),
            radius: radius.value(draws[5]),
            color: color,
            strength: strength * shine
        )
    }

    public func motes(after seconds: Double) -> [Particle.Mote] {
        population.particles.map { mote(of: population.draws(of: $0), after: seconds) }
    }

    public func motes(at instant: Rational) -> [Particle.Mote] {
        motes(after: instant.seconds)
    }

    static func wrapped(_ value: Double, within length: Double) -> Double {
        guard length > 0 else { return 0 }
        let rest = value.truncatingRemainder(dividingBy: length)
        return rest < 0 ? rest + length : rest
    }
}
