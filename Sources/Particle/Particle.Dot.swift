public import Picture

extension Particle {
    public struct Dot: Sendable, Hashable {
        public var mote: Particle.Mote

        public var sharp: Bool

        public var place: Point<3, Double>?

        public init(mote: Particle.Mote, sharp: Bool = false, place: Point<3, Double>? = nil) {
            self.mote = mote
            self.sharp = sharp
            self.place = place
        }
    }
}

extension Particle.Dot {
    public init(x: Double, y: Double, radius: Double, color: Picture.Color, strength: Double, shutter: Particle.Dot.Shutter = .smeared, place: Point<3, Double>? = nil) {
        let mote = Particle.Mote(position: Picture.Plane.Point<2>([x, y]), radius: radius, color: color, strength: strength)
        self.init(mote: mote, sharp: shutter == .sharp, place: place)
    }

    public static func dark(at point: Picture.Plane.Point<2>, place: Point<3, Double>? = nil) -> Self {
        Self(x: point[0], y: point[1], radius: 1, color: .white, strength: 0, place: place)
    }

    public func mixed(to other: Self, at share: Double, through passage: Particle.Passage, seen view: Particle.View? = nil) -> Self {
        var mixed = Self(mote: mote.mixed(to: other.mote, at: share, through: passage))
        guard let view, let place, let end = other.place else { return mixed }
        guard let sight = view.sight(of: passage.place(from: place, to: end, share: share)) else { return other }
        mixed.mote.position = sight.position
        return mixed
    }
}

extension Particle.Light {
    public mutating func add(_ dots: [Particle.Dot], persistence: Double = 0, faintest: Double = 0) {
        guard let last = dots.last, dots.contains(where: { $0.mote.strength > faintest }) else { return }
        if dots.contains(where: \.sharp) {
            add(last.mote)
        } else if dots.allSatisfy({ $0.mote == last.mote }) {
            add(last.mote)
        } else {
            additions.append(.trail(dots.map(\.mote), persistence: persistence))
        }
    }
}
