public import Picture

extension Particles.Glint {
    public struct Style: Sendable, Hashable {
        public var color: Picture.Color
        public var strength: Double
        public var width: Double
        public var slant: Double
        public var glow: Picture.Glow?

        public init(color: Picture.Color, strength: Double, width: Double, slant: Double, glow: Picture.Glow?) {
            self.color = color
            self.strength = strength
            self.width = width
            self.slant = slant
            self.glow = glow
        }
    }
}
