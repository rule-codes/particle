public import Picture
public import Vector

extension Particles {
    public struct Home: Sendable, Hashable {
        public var place: Point<3, Double>

        public var normal: Vector<3, Double>?

        public init(place: Point<3, Double>, normal: Vector<3, Double>? = nil) {
            self.place = place
            self.normal = normal
        }
    }
}
