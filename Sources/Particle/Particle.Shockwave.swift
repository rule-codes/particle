public import Picture
import Standard_Library_Extensions
import Timeline

extension Particle {
    public struct Shockwave: Sendable {
        public var place: Picture.Plane.Point<2>
        public var style: Style

        public init(at place: Picture.Plane.Point<2>, style: Style) {
            self.place = place
            self.style = style
        }
    }
}

extension Particle.Shockwave {
    public func rings(at moment: Moment) -> [Ring] {
        let style = self.style
        guard moment.spread >= 0, moment.spread < 1 else { return [] }
        let trail = style.trail ?? Style.Trail(count: .zero, lag: 0, fade: 1)
        var rings: [Ring] = []
        var echo = 0
        let lag = Swift.max(trail.lag, 0)
        rings.reserveCapacity(Particle.cell(1 / lag, from: 0, below: Int(clamping: trail.count)) &+ 2)
        var spread = moment.spread * (1 + Double(Int(clamping: trail.count)) * lag)
        var light = 1.0
        while spread >= 0, echo <= Int(clamping: trail.count) {
            if spread < 1 {
                let left = (light * style.fall.progress(1 - spread, 1)).clamped(to: 0...1)
                rings.append(
                    Ring(
                        radius: style.radius + style.reach * style.travel.progress(spread, 1),
                        pen: style.pen + (style.least - style.pen) * spread,
                        softness: style.soft + (style.softened - style.soft) * spread,
                        light: left,
                        color: style.color.interpolated(inSRGBTo: style.finish, at: spread).faded(by: Float(left))
                    )
                )
            }
            guard lag > 0 else { break }
            echo += 1
            spread -= lag
            light *= trail.fade
        }
        return rings
    }

    public func light(at distance: Double, moment: Moment) -> Double {
        rings(at: moment).reduce(0) { Swift.max($0, $1.light(at: distance)) }
    }
}
