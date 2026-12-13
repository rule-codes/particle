public import Mesh
import Picture
public import Vector

extension Particles {
    public struct Surface: Sendable {
        public let sampler: Mesh<Point<3, Double>>.Sampler<Double>

        public let normals: [Vector<3, Double>]

        public init?(_ mesh: Mesh<Point<3, Double>>) {
            guard let sampler = Mesh<Point<3, Double>>.Sampler<Double>(mesh) else { return nil }
            self.sampler = sampler
            self.normals = mesh.normals(per: .vertex)
        }
    }
}

extension Particles.Surface: Particles.Shape {
    public func home(_ draws: Particles.Draws) -> Particles.Home {
        let pair = draws.pair(0)
        let location = sampler.location(pair.first, pair.second, draws[2])
        let normal = sampler.interpolate(normals, at: location)
        let length = (normal.x * normal.x + normal.y * normal.y + normal.z * normal.z).squareRoot()
        return Particles.Home(
            place: sampler.position(of: location),
            normal: length > 0 && length.isFinite ? Vector(x: normal.x / length, y: normal.y / length, z: normal.z / length) : nil
        )
    }
}
