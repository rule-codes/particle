import Numeric
public import Picture
import Vector_Angle

extension Particle {
    public struct Confetti: Sendable {
        public var pieces: [Piece]

        public var distance: Double
        public var aperture: Double

        public var shade: Double

        public var sheen: Particle.Sheen

        public init(pieces: [Piece], distance: Double = 1600, aperture: Double = 14, shade: Double = 0.62, sheen: Particle.Sheen = Self.light) {
            self.pieces = pieces
            self.distance = distance
            self.aperture = aperture
            self.shade = shade
            self.sheen = sheen
        }
    }
}

extension Particle.Confetti {
    public static let light = Particle.Sheen(
        toward: Vector<3, Double>.Unit(azimuth: -0.566729, elevation: 0.855245),
        sharpness: 14,
        strength: 0.9,
        color: Picture.Color(red: 1, green: 0.96, blue: 0.9)
    )

    public static func burst(from origin: Point<3, Double>, _ population: Particle.Population, colours: [Picture.Color]) -> [Piece] {
        population.particles.compactMap { particle in
            let draws = population.draws(of: particle)
            let angle = draws[0] < 0.82 ? Double.pi / 2 + (draws[1] - 0.5) * 2.7 : 2 * Double.pi * draws[1]
            let speed = 750 + 2900 * draws[2] * draws[3].squareRoot()
            let velocity = Vector<3, Double>(x: 1.2 * speed * Double.cos(angle), y: speed * Double.sin(angle) + 260, z: -3400 + 5600 * draws[4])
            return Piece(from: origin, after: 0, velocity: velocity, colours: colours, draws: population.draws(of: particle, stream: 1))
        }
    }

    public static func drift(over width: Double, _ height: Double, distance: Double = 1600, for span: Double, _ population: Particle.Population, colours: [Picture.Color]) -> [Piece] {
        population.particles.compactMap { particle in
            let draws = population.draws(of: particle)
            let z = -1400 + 1900 * draws[0]
            let reach = (distance - z) / distance
            let from = Point<3, Double>(x: (draws[1] - 0.5) * (width + 200) * reach, y: height / 2 * reach + 40 + 160 * draws[2], z: z)
            let velocity = Vector<3, Double>(x: 80 * (draws[4] - 0.5), y: -60 - 90 * draws[5], z: 0)
            return Piece(from: from, after: span * draws[3] * draws[3], velocity: velocity, colours: colours, draws: population.draws(of: particle, stream: 1))
        }
    }

    public func cards(after seconds: Double, through view: Particle.View, clearing clearances: [Particle.Clearance] = []) -> [Particle.Card] {
        pieces.compactMap { piece in
            let grown = min(piece.flight.flown(after: seconds) / 0.05, 1)
            guard
                grown > 0,
                var card = Particle.Card(
                    piece.flight.pose(after: seconds),
                    width: piece.width * grown,
                    height: piece.height * grown,
                    cut: piece.cut,
                    color: piece.colour,
                    shade: shade,
                    sheen: sheen,
                    through: view
                )
            else { return nil }
            let reach = card.reach()
            let (x, y) = (card.center[0], card.center[1])
            let frame = view.viewport
            guard
                x > frame.llx.underlying - reach, x < frame.urx.underlying + reach,
                y > frame.lly.underlying - reach, y < frame.ury.underlying + reach
            else { return nil }
            let opacity = Particle.Clearance.opacity(at: card.center, extent: reach, among: clearances)
            guard opacity > 0.01 else { return nil }
            card.blur = aperture * max(distance - card.distance, 0) / card.distance
            return card.faded(by: opacity)
        }
    }
}

extension Particle.Confetti: Swift.Equatable {}
extension Particle.Confetti: Swift.Hashable {}
