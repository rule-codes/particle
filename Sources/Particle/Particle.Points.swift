public import Picture
public import Threefry
public import Vector

extension Particle {
    public struct Points: Sendable, Hashable {
        public let places: [Point<3, Double>]

        public let normal: Vector<3, Double>?

        public init?(_ places: [Point<3, Double>], normal: Vector<3, Double>? = nil) {
            guard !places.isEmpty else { return nil }
            self.places = places
            self.normal = normal
        }
    }
}

extension Particle.Points {
    public init?(_ text: Typesetting.Text, spacing: Double, seed: Threefry.Key? = nil) {
        let points = text.glyphs.flatMap { glyph in
            Picture.Plane.Path(glyph.path).lattice(spacing: spacing, rule: .nonzero) { column, row in
                guard let seed else { return (0.5, 0.5) }
                let cell = Threefry.Block(UInt64(bitPattern: Int64(column)), UInt64(bitPattern: Int64(row)))
                let units = Threefry.block(key: seed, counter: cell).units(as: Double.self)
                return (units.first, units.second)
            }
        }
        let middle = Particle.middle(of: points)
        self.init(points.map { Particle.place(of: $0, around: middle) }, normal: Vector(x: 0, y: 0, z: 1))
    }
}

extension Particle.Points: Particle.Shape {
    public func home(_ draws: Particle.Draws) -> Particle.Home {
        let index = Swift.min(Int(draws[0] * Double(places.count)), places.index(before: places.endIndex))
        return Particle.Home(place: places[index], normal: normal)
    }
}
