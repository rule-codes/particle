import Numeric
public import Picture
import Vector

extension Particle {
    public struct Disc: Sendable, Hashable {
        public var center: Point<3, Double>

        public var radius: Double

        public init(center: Point<3, Double>, radius: Double) {
            self.center = center
            self.radius = radius
        }
    }
}

extension Particle.Disc: Particle.Shape {
    public func home(_ draws: Particle.Draws) -> Particle.Home {
        let pair = draws.pair(0)
        let distance = radius * pair.first.squareRoot()
        let angle = 2 * Double.pi * pair.second
        return Particle.Home(
            place: Point(x: center.x + distance * Double.cos(angle), y: center.y + distance * Double.sin(angle), z: center.z),
            normal: Vector(x: 0, y: 0, z: 1)
        )
    }
}
