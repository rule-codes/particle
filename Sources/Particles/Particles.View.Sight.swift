public import Picture

extension Particles.View {
    public struct Sight: Sendable, Hashable {
        public var position: Picture.Plane.Point<2>

        public var depth: Double

        public var distance: Double

        public var scale: Double

        public var blur: Double

        public init(position: Picture.Plane.Point<2>, depth: Double, distance: Double, scale: Double, blur: Double) {
            self.position = position
            self.depth = depth
            self.distance = distance
            self.scale = scale
            self.blur = blur
        }
    }
}
