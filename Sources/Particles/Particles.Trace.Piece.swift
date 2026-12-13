public import Picture

extension Particles.Trace {
    public struct Piece: Sendable, Hashable {
        public let start: Point<3, Double>

        public let end: Point<3, Double>

        public init(start: Point<3, Double>, end: Point<3, Double>) {
            self.start = start
            self.end = end
        }
    }
}

extension Particles.Trace.Piece {
    public var length: Double {
        let (x, y, z) = (end.x - start.x, end.y - start.y, end.z - start.z)
        return (x * x + y * y + z * z).squareRoot()
    }

    public func point(at share: Double) -> Point<3, Double> {
        Point(
            x: start.x + (end.x - start.x) * share,
            y: start.y + (end.y - start.y) * share,
            z: start.z + (end.z - start.z) * share
        )
    }
}
