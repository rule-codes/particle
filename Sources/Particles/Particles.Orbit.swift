import Numeric
public import Picture

extension Particles {
    public struct Orbit: Sendable, Hashable {
        public var rate: Angle.Radian.Value<Double>

        public var radius: Double

        public var shear: Double

        public init(rate: Angle.Radian.Value<Double>, radius: Double, shear: Double = 0) {
            self.rate = rate
            self.radius = radius
            self.shear = shear
        }
    }
}

extension Particles.Orbit {
    public func angle(at distance: Double, after seconds: Double) -> Double {
        guard shear != 0 else { return rate.underlying * seconds }
        return rate.underlying * seconds * Double.exp(shear * Double.log(radius / Swift.max(distance, 1e-9)))
    }

    public func place(of place: Point<3, Double>, at instant: Rational) -> Point<3, Double> {
        self.place(of: place, after: instant.seconds)
    }

    public func place(of place: Point<3, Double>, after seconds: Double) -> Point<3, Double> {
        let angle = angle(at: (place.x * place.x + place.y * place.y).squareRoot(), after: seconds)
        let (cosine, sine) = (Double.cos(angle), Double.sin(angle))
        return Point(x: cosine * place.x - sine * place.y, y: sine * place.x + cosine * place.y, z: place.z)
    }
}
