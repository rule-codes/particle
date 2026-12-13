public import Picture

extension Particles {
    public struct Twinkle: Sendable, Hashable {
        public var place: Picture.Plane.Point<2>
        public var style: Style

        public init(at place: Picture.Plane.Point<2>, style: Style) {
            self.place = place
            self.style = style
        }
    }
}
