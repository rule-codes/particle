import Numeric
public import Picture
import Vector

extension Particles {
    public struct Spiral: Sendable, Hashable {
        public var arms: Cardinal

        public var inner: Double

        public var reach: Double

        public var concentration: Double

        public var winding: Angle.Radian.Value<Double>

        public var width: Double

        public var stray: Double

        public var thickness: Double

        public init(
            arms: Cardinal,
            inner: Double,
            reach: Double,
            concentration: Double = 1,
            winding: Angle.Radian.Value<Double>,
            width: Double,
            stray: Double = 0,
            thickness: Double = 0
        ) {
            self.arms = arms
            self.inner = inner
            self.reach = reach
            self.concentration = concentration
            self.winding = winding
            self.width = width
            self.stray = stray
            self.thickness = thickness
        }
    }
}

extension Particles.Spiral {
    public func share(at distance: Double) -> Double {
        let span = reach - inner
        return span > 0 ? (distance - inner) / span : 0
    }

    public func turn(at distance: Double) -> Double {
        winding.underlying * share(at: distance)
    }

    public func direction(of arm: Ordinal) -> Double {
        2 * Double.pi * Double(Int(bitPattern: arm)) / Double(Swift.max(Int(clamping: arms), 1))
    }

    public func polar(_ draws: Particles.Draws) -> Polar {
        let count = Swift.max(Int(clamping: arms), 1)
        let place = draws.pair(0)
        let side = draws.pair(1)
        let near = place.first
        let out = near > 0 ? Double.exp(Swift.max(concentration, 0) * Double.log(near)) : 0
        let distance = inner + (reach - inner) * out
        let arm = Swift.min(Int((place.second * Double(count)).rounded(.down)), count - 1)
        let aside: Double
        if side.first < stray {
            let round = side.second
            aside = 2 * Double.pi * (round - round.rounded())
        } else {
            let across = draws.pair(2)
            aside = width * Particles.centred(side.second, across.first, across.second) / Swift.max(distance, width, 1e-9)
        }
        let rise = draws.pair(3)
        let height = Particles.centred(rise.first, rise.second, draws[8])
        return Polar(
            distance: distance,
            arm: Ordinal(UInt(arm)),
            aside: aside,
            height: thickness / 2 * height * (1 - 0.6 * out)
        )
    }

    public func angle(of polar: Polar, turned: Angle.Radian.Value<Double> = .zero, wound: Angle.Radian.Value<Double> = .zero) -> Double {
        direction(of: polar.arm) + (winding.underlying + wound.underlying) * share(at: polar.distance) + polar.aside + turned.underlying
    }

    public func place(of polar: Polar, turned: Angle.Radian.Value<Double> = .zero, wound: Angle.Radian.Value<Double> = .zero) -> Point<3, Double> {
        let angle = angle(of: polar, turned: turned, wound: wound)
        return Point(x: polar.distance * Double.cos(angle), y: polar.distance * Double.sin(angle), z: polar.height)
    }
}

extension Particles.Spiral: Particles.Shape {
    public func home(_ draws: Particles.Draws) -> Particles.Home {
        Particles.Home(place: place(of: polar(draws)), normal: Vector(x: 0, y: 0, z: 1))
    }
}
