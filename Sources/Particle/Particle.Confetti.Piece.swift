import Numeric
public import Picture

extension Particle.Confetti {
    public struct Piece: Sendable {
        public var flight: Particle.Flight
        public var width: Double
        public var height: Double
        public var cut: Particle.Card.Cut
        public var colour: Picture.Color

        public init(flight: Particle.Flight, width: Double, height: Double, cut: Particle.Card.Cut, colour: Picture.Color) {
            self.flight = flight
            self.width = width
            self.height = height
            self.cut = cut
            self.colour = colour
        }
    }
}

extension Particle.Confetti.Piece {
    public init?(from origin: Point<3, Double>, after launch: Double, velocity: Vector<3, Double>, colours: [Picture.Color], draws: Particle.Draws) {
        guard !colours.isEmpty else { return nil }
        let drag = 2.2 + 1.5 * draws[0]
        let falling = 170 + 150 * draws[1]
        let flutter = Particle.Flutter(
            spin: Angle.Radian.Value(2 * Double.pi * draws[2]),
            spinning: Angle.Radian.Value((draws[3] < 0.5 ? -1 : 1) * (0.8 + 3.5 * draws[4])),
            tumble: Angle.Radian.Value(2 * Double.pi * draws[5]),
            tumbling: Angle.Radian.Value((draws[6] < 0.5 ? -1 : 1) * (4 + 10 * draws[7])),
            sway: 8 + 26 * draws[8],
            swaying: Angle.Radian.Value(2 + 3 * draws[9]),
            phase: Angle.Radian.Value(2 * Double.pi * draws[10])
        )
        let flight: Particle.Flight
        do throws(Ballistics.Trajectory<Double>.Error) {
            flight = try Particle.Flight(
                from: origin,
                after: launch,
                velocity: velocity,
                acceleration: Vector(x: 0, y: -falling * drag, z: 0),
                drag: drag,
                flutter: flutter
            )
        } catch {
            return nil
        }
        let shape = draws[11]
        let (width, height, cut): (Double, Double, Particle.Card.Cut) =
            shape < 0.5
            ? (24 + 16 * draws[12], 7 + 4 * draws[13], .rectangle)
            : shape < 0.8 ? (14 + 7 * draws[12], 14 + 7 * draws[12], .rectangle) : (14 + 7 * draws[12], 14 + 7 * draws[12], .ellipse)
        self.init(flight: flight, width: width, height: height, cut: cut, colour: colours[Int(draws[14] * Double(colours.count)) % colours.count])
    }
}

extension Particle.Confetti.Piece: Swift.Equatable {}
extension Particle.Confetti.Piece: Swift.Hashable {}
