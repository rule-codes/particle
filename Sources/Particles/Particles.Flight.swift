import Numeric
public import Picture
public import Vector

extension Particles {
    public struct Flight: Sendable, Hashable {
        public let origin: Point<3, Double>

        public let launch: Double

        public let x: Ballistics.Trajectory<Double>

        public let y: Ballistics.Trajectory<Double>

        public let z: Ballistics.Trajectory<Double>

        public let flutter: Particles.Flutter

        public init(
            from origin: Point<3, Double>,
            after launch: Double = 0,
            velocity: Vector<3, Double>,
            acceleration: Vector<3, Double>,
            drag: Double,
            flutter: Particles.Flutter = .still
        ) throws(Ballistics.Trajectory<Double>.Error) {
            self.origin = origin
            self.launch = launch
            self.x = try Ballistics.Trajectory(velocity: velocity.x, acceleration: acceleration.x, drag: drag)
            self.y = try Ballistics.Trajectory(velocity: velocity.y, acceleration: acceleration.y, drag: drag)
            self.z = try Ballistics.Trajectory(velocity: velocity.z, acceleration: acceleration.z, drag: drag)
            self.flutter = flutter
        }
    }
}

extension Particles.Flight {
    public func place(at instant: Rational) -> Point<3, Double> {
        place(after: instant.seconds)
    }

    public func place(after time: Double) -> Point<3, Double> {
        let flown = flown(after: time)
        let settled = -Double.expm1(-x.drag * flown)
        let sway = flutter.sway * settled * Double.sin(flutter.swaying.underlying * flown + flutter.phase.underlying)
        return Point(
            x: origin.x + x.position(at: flown) + sway,
            y: origin.y + y.position(at: flown),
            z: origin.z + z.position(at: flown)
        )
    }

    public func pose(at instant: Rational) -> Particles.Pose {
        pose(after: instant.seconds)
    }

    public func pose(after time: Double) -> Particles.Pose {
        let flown = flown(after: time)
        let spin = flutter.spin.underlying + flutter.spinning.underlying * flown
        let tumble = flutter.tumble.underlying + flutter.tumbling.underlying * flown
        let (cs, ss) = (Double.cos(spin), Double.sin(spin))
        let (ct, st) = (Double.cos(tumble), Double.sin(tumble))
        return Particles.Pose(
            place: place(after: time),
            across: Vector(x: cs, y: ss, z: 0),
            along: Vector(x: -ss * ct, y: cs * ct, z: st)
        )
    }

    public func flown(after time: Double) -> Double {
        Swift.max(time - launch, 0)
    }

    public func launched(by instant: Rational) -> Bool {
        instant.seconds >= launch
    }
}
