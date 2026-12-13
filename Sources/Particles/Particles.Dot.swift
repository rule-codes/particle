public import Picture

extension Particles {
    public struct Dot: Sendable, Hashable {
        public var mote: Particles.Mote

        public var sharp: Bool

        public var place: Point<3, Double>?

        public init(mote: Particles.Mote, sharp: Bool = false, place: Point<3, Double>? = nil) {
            self.mote = mote
            self.sharp = sharp
            self.place = place
        }
    }
}

extension Particles.Dot {
    public init(x: Double, y: Double, radius: Double, color: Picture.Color, strength: Double, shutter: Particles.Dot.Shutter = .smeared, place: Point<3, Double>? = nil) {
        let mote = Particles.Mote(position: Picture.Plane.Point<2>([x, y]), radius: radius, color: color, strength: strength)
        self.init(mote: mote, sharp: shutter == .sharp, place: place)
    }

    public static func dark(at point: Picture.Plane.Point<2>, place: Point<3, Double>? = nil) -> Self {
        Self(x: point[0], y: point[1], radius: 1, color: .white, strength: 0, place: place)
    }

    public func mixed(to other: Self, at share: Double, through passage: Particles.Passage, seen view: Particles.View? = nil) -> Self {
        var mixed = Self(mote: mote.mixed(to: other.mote, at: share, through: passage))
        guard let view, let place, let end = other.place else { return mixed }
        guard let sight = view.sight(of: passage.place(from: place, to: end, share: share)) else { return other }
        mixed.mote.position = sight.position
        return mixed
    }
}

extension Particles.Light {
    public mutating func add(_ dots: [Particles.Dot], persistence: Double = 0, faintest: Double = 0) {
        guard let last = dots.last, dots.contains(where: { $0.mote.strength > faintest }) else { return }
        if dots.contains(where: \.sharp) {
            add(last.mote)
        } else {
            add(trail: dots.map(\.mote), persistence: persistence)
        }
    }
}
