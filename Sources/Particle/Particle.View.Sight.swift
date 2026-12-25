public import Picture
import Product_Macro

extension Particle.View {
    @Memberwise
    public struct Sight: Sendable, Hashable {
        public var position: Picture.Plane.Point<2>

        public var depth: Double

        public var distance: Double

        public var scale: Double

        public var blur: Double
    }
}
