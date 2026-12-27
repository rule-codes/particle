public import Picture

extension Particle.Formation {
    public struct Walk: Sendable {
        public let formation: Particle.Formation<Grain, Setting, Failure>
        public let grains: [Grain]
        public let casts: [Cast]
        let legs: [Particle.Leg]

        public init(_ formation: Particle.Formation<Grain, Setting, Failure>, _ grains: [Grain], in setting: Setting) throws(Failure) {
            var casts: [Cast] = []
            casts.reserveCapacity(formation.steps.count)
            for step in formation.steps { casts.append(try step.form.cast(grains, in: setting)) }
            self.formation = formation
            self.grains = grains
            self.casts = casts
            self.legs = zip(formation.steps, casts).map { step, cast in Particle.Leg(passage: step.passage?(setting), orders: grains.map { cast.order($0) }) }
        }
    }
}

extension Particle.Formation.Walk {
    public func clock(_ instant: Rational, opened first: Rational? = nil) -> Particle.Clock {
        Particle.Clock(instant, opened: first, rate: formation.rate)
    }

    public func poses(_ clock: Particle.Clock) -> [Particle.Formation<Grain, Setting, Failure>.Pose] {
        casts.map { $0.pose(clock) }
    }

    public func dot(_ grain: Ordinal, _ poses: [Particle.Formation<Grain, Setting, Failure>.Pose], _ clock: Particle.Clock) -> Particle.Dot? {
        guard let place = Int(exactly: grain), place < grains.count else { return nil }
        let seen = grains[place]
        var last = Swift.min(legs.count, poses.count) &- 1
        guard last >= 0 else { return nil }
        while last > 0, legs[last].share(place, after: clock.seconds) < 1 { last -= 1 }
        var dot = poses[last].dot(seen)
        for index in poses.indices where index > last && index < legs.count {
            guard let passage = legs[index].passage, case let share = passage.share(of: legs[index].orders[place], after: clock.seconds), share > 0
            else { continue }
            let step = formation.steps[index]
            dot = dot.mixed(to: poses[index].dot(seen), at: share, through: passage, seen: step.solid ? poses[index].view : nil)
            dot.sharp = step.sharp
            dot.mote.strength *= step.dimming(seen, share)
        }
        return dot
    }

    public func light(
        at instant: Rational,
        shutter: Particle.Shutter,
        frame: Picture.Plane.Rectangle,
        persistence: Double,
        faintest: Double
    ) -> Particle.Light {
        let instants = shutter.instants(closing: instant)
        let clocks = instants.map { clock($0, opened: instants.first) }
        let poses = clocks.map { self.poses($0) }
        var light = Particle.Light(frame: frame)
        for grain in grains.indices.map({ Ordinal($0.magnitude) }) {
            let dots = zip(clocks, poses).compactMap { dot(grain, $1, $0) }
            light.add(dots, persistence: persistence, faintest: faintest)
        }
        return light
    }

    public func behind(_ clock: Particle.Clock) -> Picture {
        var content: Picture = []
        for cast in casts { content.elements.append(contentsOf: cast.behind(clock).elements) }
        return content
    }

    public func over(_ clock: Particle.Clock, _ content: Picture) -> Picture {
        casts.reduce(content) { $1.over(clock, $0) }
    }
}
