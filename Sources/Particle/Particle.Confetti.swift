import Picture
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
