public import Matrix
public import Picture
public import Vector

extension Particle {
    public struct View: Sendable {
        public let camera: Picture.Scene.Camera

        public let viewport: Picture.Plane.Rectangle

        public let model: Matrix<4, 4, Double>

        public let focus: Picture.Scene.Camera.Focus?

        let map: Matrix<4, 4, Double>

        let eye: Matrix<4, 4, Double>

        let reach: Double

        public init(
            camera: Picture.Scene.Camera,
            viewport: Picture.Plane.Rectangle,
            model: Matrix<4, 4, Double> = .identity,
            focus: Picture.Scene.Camera.Focus? = nil
        ) {
            self.camera = camera
            self.viewport = viewport
            self.model = model
            self.focus = focus
            self.map = camera.map(of: model)
            self.eye = camera.eye(of: model)
            let lens = Picture.Scene.Camera(projection: camera.projection).map(of: .identity)
            self.reach = lens[1, 1] * (viewport.ury.underlying - viewport.lly.underlying) / 2
        }
    }
}

extension Particle.View {
    public func sight(of place: Point<3, Double>) -> Sight? {
        let clip = Picture.Scene.Camera.clip(place, through: map)
        guard clip[3] > 0 else { return nil }
        let normalized = Point<3, Double>([clip[0] / clip[3], clip[1] / clip[3], clip[2] / clip[3]])
        guard normalized[2] >= camera.projection.depth.range.lowerBound else { return nil }
        let distance = Picture.Scene.Camera.distance(of: place, through: eye)
        return Sight(
            position: Picture.Scene.Position(normalized, in: viewport).point,
            depth: normalized[2],
            distance: distance,
            scale: reach / clip[3],
            blur: focus?.blur(at: distance) ?? 0
        )
    }

    public func direction(_ vector: Vector<3, Double>) -> Vector<3, Double> {
        Picture.Scene.Camera.direction(vector, through: eye)
    }
}

extension Particle.View: Swift.Equatable {}
extension Particle.View: Swift.Hashable {}
