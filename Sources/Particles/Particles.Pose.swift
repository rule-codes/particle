public import Picture
public import Vector

extension Particles {
    public struct Pose: Sendable, Hashable {
        public var place: Point<3, Double>

        public var across: Vector<3, Double>

        public var along: Vector<3, Double>

        public init(place: Point<3, Double>, across: Vector<3, Double>, along: Vector<3, Double>) {
            self.place = place
            self.across = across
            self.along = along
        }
    }
}

extension Particles.Pose {
    public var normal: Vector<3, Double> {
        Vector(
            x: across.y * along.z - across.z * along.y,
            y: across.z * along.x - across.x * along.z,
            z: across.x * along.y - across.y * along.x
        )
    }
}
