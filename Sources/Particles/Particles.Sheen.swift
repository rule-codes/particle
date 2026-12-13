import Numeric
public import Picture
public import Vector

extension Particles {
    public struct Sheen: Sendable, Hashable {
        public let direction: Vector<3, Double>.Unit

        public var sharpness: Double

        public var strength: Double

        public var color: Picture.Color

        let halfway: Vector<3, Double>.Unit

        public init(toward direction: Vector<3, Double>.Unit, sharpness: Double = 24, strength: Double = 1, color: Picture.Color = .white) {
            self.direction = direction
            self.sharpness = sharpness
            self.strength = strength
            self.color = color
            do throws(Vector<3, Double>.Error) {
                self.halfway = try (direction.vector + Vector<3, Double>.Unit.z.vector).unit
            } catch {
                self.halfway = .z
            }
        }
    }
}

extension Particles.Sheen {
    public func glint(normal: Vector<3, Double>) -> Double {
        let aligned = Swift.abs(normal.dot(halfway.vector))
        guard aligned > 0 else { return 0 }
        let glint = strength * Double.exp(Swift.max(sharpness, 0) * Double.log(Swift.min(aligned, 1)))
        return glint.isFinite ? Swift.min(Swift.max(glint, 0), 1) : 0
    }
}
