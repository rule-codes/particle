public import Picture
public import Vector

extension Particles {
    public struct Box: Sendable, Hashable {
        public var center: Point<3, Double>

        public var size: Vector<3, Double>

        public init(center: Point<3, Double>, size: Vector<3, Double>) {
            self.center = center
            self.size = size
        }
    }
}

extension Particles.Box: Particles.Shape {
    public func home(_ draws: Particles.Draws) -> Particles.Home {
        let pair = draws.pair(0)
        return Particles.Home(
            place: Point(
                x: center.x + size.x * (pair.first - 0.5),
                y: center.y + size.y * (pair.second - 0.5),
                z: center.z + size.z * (draws[2] - 0.5)
            )
        )
    }
}
