public import Picture

extension Particle {
    public struct Trace: Sendable, Hashable {
        public let pieces: [Piece]

        public let running: [Double]

        init?(pieces: some Swift.Sequence<Piece>) {
            var kept: [Piece] = []
            var running: [Double] = []
            kept.reserveCapacity(pieces.underestimatedCount)
            running.reserveCapacity(pieces.underestimatedCount)
            var total = 0.0
            for piece in pieces {
                let length = piece.length
                guard length > 0, length.isFinite else { continue }
                total += length
                kept.append(piece)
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
        let lines = flat.subpaths.flatMap { subpath in
            var ends: [(Picture.Plane.Point<2>, Picture.Plane.Point<2>)] = []
            ends.reserveCapacity(subpath.segments.count + 1)
            var at = subpath.start
            for segment in subpath.segments {
                guard let end = segment.end else { continue }
                ends.append((at, end))
                at = end
            }
            if subpath.isClosed { ends.append((at, subpath.start)) }
            return ends
        }
        let middle = Particle.middle(of: lines.flatMap { [$0.0, $0.1] })
        self.init(pieces: lines.lazy.map { Piece(start: Particle.place(of: $0.0, around: middle), end: Particle.place(of: $0.1, around: middle)) })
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
