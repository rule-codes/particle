public import Picture

extension Particle {
    public struct Trace: Sendable, Hashable {
        public let pieces: [Piece]

        public let running: [Double]

        init?(pieces: some Swift.Sequence<Piece>) {
            self.init(owning: Array(pieces))
        }

        private init?(owning pieces: consuming [Piece]) {
            var kept = pieces
            kept.removeAll { piece in
                let length = piece.length
                return !(length > 0 && length.isFinite)
            }
            var running: [Double] = []
            running.reserveCapacity(kept.count)
            var total = 0.0
            for piece in kept {
                total += piece.length
                running.append(total)
            }
            guard total > 0, total.isFinite else { return nil }
            self.pieces = kept
            self.running = running
        }
    }
}

extension Particle.Trace {
    public init?(_ path: Picture.Plane.Path, tolerance: Double) {
        let flat: Picture.Plane.Path
        do throws(Picture.Plane.Path.Error) {
            flat = try path.flattened(tolerance: .quantized(tolerance))
        } catch {
            return nil
        }
        var pieces: [Piece] = []
        pieces.reserveCapacity(flat.subpaths.reduce(0) { $0 + $1.segments.count + 1 })
        for subpath in flat.subpaths {
            var at = subpath.start
            for segment in subpath.segments {
                guard let end = segment.end else { continue }
                pieces.append(Piece(start: Point(x: at[0], y: at[1], z: 0), end: Point(x: end[0], y: end[1], z: 0)))
                at = end
            }
            if subpath.isClosed {
                pieces.append(Piece(start: Point(x: at[0], y: at[1], z: 0), end: Point(x: subpath.start[0], y: subpath.start[1], z: 0)))
            }
        }
        let middle = Particle.middle(
            of: (0..<2 * pieces.count).lazy.map { [pieces] index in
                let point = index.isMultiple(of: 2) ? pieces[index / 2].start : pieces[index / 2].end
                return Picture.Plane.Point<2>([point.x, point.y])
            }
        )
        for index in pieces.indices {
            let piece = pieces[index]
            pieces[index] = Piece(
                start: Particle.place(of: Picture.Plane.Point<2>([piece.start.x, piece.start.y]), around: middle),
                end: Particle.place(of: Picture.Plane.Point<2>([piece.end.x, piece.end.y]), around: middle)
            )
        }
        self.init(owning: consume pieces)
    }

    public init?(through places: [Point<3, Double>], closure: Picture.Plane.Polyline.Closure = .open, gap: Double = .infinity) {
        var steps = zip(places, places.dropFirst()).map { Piece(start: $0, end: $1) }
        if closure == .closed, places.count > 2, let first = places.first, let last = places.last {
            steps.append(Piece(start: last, end: first))
        }
        self.init(pieces: steps.lazy.filter { $0.length <= gap })
    }
}

extension Particle.Trace {
    public var length: Double { running[running.index(before: running.endIndex)] }

    func spot(at distance: Double) -> (piece: Int, share: Double) {
        var (from, to) = (running.startIndex, running.endIndex - 1)
        while from < to {
            let middle = from + (to - from) / 2
            if running[middle] < distance { from = middle + 1 } else { to = middle }
        }
        let piece = pieces[from]
        return (from, Swift.min(Swift.max((distance - (running[from] - piece.length)) / piece.length, 0), 1))
    }

    func around(_ distance: Double) -> Double {
        guard distance.isFinite else { return 0 }
        let wrapped = distance - length * (distance / length).rounded(.down)
        return wrapped < length ? Swift.max(wrapped, 0) : 0
    }

    public func place(along distance: Double) -> Point<3, Double> {
        let spot = spot(at: around(distance))
        return pieces[spot.piece].point(at: spot.share)
    }

    public func unbroken(from start: Double, to end: Double) -> Bool {
        var at = spot(at: around(start)).piece
        let last = spot(at: around(end)).piece
        let wraps = around(end) < around(start)
        var steps = wraps ? pieces.count - at + last : last - at
        while steps > 0 {
            let next = (at + 1) % pieces.count
            guard pieces[at].end == pieces[next].start else { return false }
            at = next
            steps -= 1
        }
        return true
    }
}

extension Particle.Trace: Particle.Shape {
    public func home(_ draws: Particle.Draws) -> Particle.Home {
        Particle.Home(place: place(along: draws[0] * length))
    }
}

extension Particle.Trace {
    public init?(filling text: Typesetting.Text, at origin: Picture.Plane.Point<2>, spacing: Double, column: Double, gap: Double, seed: Threefry.Key) {
        let places = text.glyphs.flatMap { glyph -> [Point<3, Double>] in
            let cells = Picture.Plane.Path(glyph.path).lattice(spacing: spacing, rule: .nonzero) { column, row in
                let cell = Threefry.Block(UInt64(bitPattern: Int64(column)), UInt64(bitPattern: Int64(row)))
                let units = Threefry.block(key: seed, counter: cell).units(as: Double.self)
                return (units.first, units.second)
            }
            let placed = cells.map { (x: origin[0] + $0[0], y: origin[1] + $0[1]) }.sorted { a, b in
                let (first, second) = ((a.x / column).rounded(.down), (b.x / column).rounded(.down))
                return first == second ? a.y < b.y : first < second
            }
            return placed.map { Point<3, Double>(x: $0.x, y: $0.y, z: 0) }
        }
        self.init(through: places, gap: gap)
    }
}
