import Numeric
public import Picture
public import Vector

extension Particles {
    public struct Passage: Sendable {
        public let start: Rational

        public let end: Rational

        public let each: Rational

        public let easing: Easing<Double>

        public let turn: Angle.Radian.Value<Double>

        public let axis: Vector<3, Double>

        let seconds: (start: Double, end: Double, each: Double)

        public init(
            from start: Rational,
            to end: Rational,
            each: Rational,
            easing: Easing<Double> = .smooth,
            turn: Angle.Radian.Value<Double> = .zero,
            axis: Vector<3, Double> = Vector(x: 0, y: 0, z: 1)
        ) {
            self.start = start
            self.end = end
            self.each = each
            self.easing = easing
            self.turn = turn
            self.axis = axis
            let span = Swift.max(end.seconds - start.seconds, 0)
            self.seconds = (start.seconds, end.seconds, Swift.min(Swift.max(each.seconds, 0), span))
        }
    }
}

extension Particles.Passage {
    public func departure(of order: Double) -> Double {
        seconds.start + (seconds.end - seconds.each - seconds.start) * Swift.min(Swift.max(order, 0), 1)
    }

    public func share(of order: Double, at instant: Rational) -> Double {
        share(of: order, after: instant.seconds)
    }

    public func share(of order: Double, after time: Double) -> Double {
        let left = time - departure(of: order)
        guard left > 0 else { return 0 }
        guard left < seconds.each, seconds.each > 0 else { return 1 }
        return easing.progress(left, seconds.each)
    }

    public func place(from start: Point<3, Double>, to end: Point<3, Double>, order: Double, at instant: Rational) -> Point<3, Double> {
        place(from: start, to: end, share: share(of: order, at: instant))
    }

    public func place(from start: Point<3, Double>, to end: Point<3, Double>, share: Double) -> Point<3, Double> {
        let rest = 1 - share
        var left = (x: (start.x - end.x) * rest, y: (start.y - end.y) * rest, z: (start.z - end.z) * rest)
        let angle = turn.underlying * 4 * share * rest
        if angle != 0 {
            let length = (axis.x * axis.x + axis.y * axis.y + axis.z * axis.z).squareRoot()
            if length > 0 {
                let unit = (x: axis.x / length, y: axis.y / length, z: axis.z / length)
                let (cosine, sine) = (Double.cos(angle), Double.sin(angle))
                let along = unit.x * left.x + unit.y * left.y + unit.z * left.z
                let cross = (
                    x: unit.y * left.z - unit.z * left.y,
                    y: unit.z * left.x - unit.x * left.z,
                    z: unit.x * left.y - unit.y * left.x
                )
                left = (
                    x: left.x * cosine + cross.x * sine + unit.x * along * (1 - cosine),
                    y: left.y * cosine + cross.y * sine + unit.y * along * (1 - cosine),
                    z: left.z * cosine + cross.z * sine + unit.z * along * (1 - cosine)
                )
            }
        }
        return Point(x: end.x + left.x, y: end.y + left.y, z: end.z + left.z)
    }
}
