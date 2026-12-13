import Numeric
public import Picture
import Vector

extension Particles {
    public struct Disc: Sendable, Hashable {
        public var center: Point<3, Double>

        public var radius: Double

        public init(center: Point<3, Double>, radius: Double) {
            self.center = center
            self.radius = radius
        }
    }
}

extension Particles.Disc: Particles.Shape {
    public func home(_ draws: Particles.Draws) -> Particles.Home {
        let pair = draws.pair(0)
        let distance = radius * pair.first.squareRoot()
        let angle = 2 * Double.pi * pair.second
        return Particles.Home(
            place: Point(x: center.x + distance * Double.cos(angle), y: center.y + distance * Double.sin(angle), z: center.z),
            normal: Vector(x: 0, y: 0, z: 1)
        )
    }
}
