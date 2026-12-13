public import Picture

extension Particles {
    public struct Mote: Sendable, Hashable {
        public var position: Picture.Plane.Point<2>

        public var radius: Double

        public var color: Picture.Color

        public var strength: Double

        public var blur: Double

        public init(position: Picture.Plane.Point<2>, radius: Double, color: Picture.Color, strength: Double = 1, blur: Double = 0) {
            self.position = position
            self.radius = radius
            self.color = color
            self.strength = strength
            self.blur = blur
        }
    }
}

extension Particles.Mote {
    public init(_ sight: Particles.View.Sight, size: Double, color: Picture.Color, strength: Double = 1) {
        self.init(position: sight.position, radius: size * sight.scale, color: color, strength: strength, blur: sight.blur)
    }

    public var spread: Double {
        (radius * radius + blur * blur).squareRoot()
    }

    public func faded(by opacity: Double) -> Self {
        var mote = self
        mote.strength *= opacity
        return mote
    }
}

extension Particles.Mote {
    public func mixed(to other: Self, at share: Double, through passage: Particles.Passage? = nil) -> Self {
        guard share > 0 else { return self }
        guard share < 1 else { return other }
        let rest = 1 - share
        let position: Picture.Plane.Point<2>
        if let passage {
            let place = passage.place(
                from: Point(x: self.position[0], y: self.position[1], z: 0),
                to: Point(x: other.position[0], y: other.position[1], z: 0),
                share: share
            )
            position = Picture.Plane.Point<2>([place.x, place.y])
        } else {
            position = Picture.Plane.Point<2>([
                self.position[0] * rest + other.position[0] * share,
                self.position[1] * rest + other.position[1] * share,
            ])
        }
        return Self(
            position: position,
            radius: radius * rest + other.radius * share,
            color: color.interpolated(inSRGBTo: other.color, at: share),
            strength: strength * rest + other.strength * share,
            blur: blur * rest + other.blur * share
        )
    }
}
