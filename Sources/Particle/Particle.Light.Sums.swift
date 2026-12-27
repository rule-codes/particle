import Numeric
import Picture

extension Particle.Light {
    struct Sums {
        let light: Particle.Light
        let width: Int
        let height: Int
        var values: [Picture.Pixel]
        var scratch: [Double]

        init(_ light: Particle.Light) throws(Raster<Picture.Pixel>.Error) {
            self.light = light
            (self.width, self.height) = try Particle.size(of: light.frame, scale: light.scale)
            self.values = Array(repeating: Picture.Pixel(.zero), count: Swift.max(width &* height, 0))
            self.scratch = []
        }
    }
}

extension Particle.Light.Sums {
    var scale: Double { light.scale }
    var footprint: Double { light.footprint }

    static var most: Double { 0x1p26 }
    static var farthest: Int { 1 << 52 }

    func total(of mote: Particle.Mote) -> SIMD4<Float> { light.total(of: mote) }
    func pixel(of position: Picture.Plane.Point<2>) -> (x: Double, y: Double) { light.pixel(of: position) }
    func gain(of trail: [Particle.Mote], persistence: Double) -> Double { light.gain(of: trail, persistence: persistence) }
}

extension Particle.Light {
    var sums: Sums {
        get throws(Raster<Picture.Pixel>.Error) {
            var sums = try Sums(self)
            for addition in additions {
                switch addition {
                case .mote(let mote): sums.add(mote)
                case .trail(let motes, let persistence): sums.add(trail: motes, persistence: persistence)
                case .light(let other): sums.add(try other.sums.values)
                }
            }
            return sums
        }
    }
}

extension Particle.Light.Sums {
    mutating func add(_ other: [Picture.Pixel]) {
        for (index, pixel) in zip(values.indices, other) { values[index].lanes += pixel.lanes }
    }

    mutating func add(_ mote: Particle.Mote) {
        let total = total(of: mote)
        guard total != .zero else { return }
        let at = pixel(of: mote.position)
        point(x: at.x, y: at.y, radius: Swift.max(mote.spread * scale, footprint), total: total)
    }

    mutating func add(trail motes: [Particle.Mote], persistence: Double) {
        guard let first = motes.first else { return }
        let share = 0.5 / Float(motes.dropFirst().count) * Float(gain(of: motes, persistence: persistence))
        var run = (start: pixel(of: first.position), total: SIMD4<Float>.zero, spread: 0.0, pieces: 0.0)
        var previous = (mote: first, total: total(of: first))
        for (index, mote) in motes.dropFirst().enumerated() {
            let total = self.total(of: mote)
            let at = pixel(of: mote.position)
            run.total += (previous.total + total) * share
            run.spread += (previous.mote.spread + mote.spread) / 2
            run.pieces += 1
            previous = (mote, total)
            let (across, down) = (at.x - run.start.x, at.y - run.start.y)
            guard across * across + down * down >= 0.0625 || index == motes.count - 2 else { continue }
            if run.total != .zero {
                line(from: run.start, to: at, radius: Swift.max(run.spread / run.pieces * scale, footprint), total: run.total)
            }
            run = (at, .zero, 0, 0)
        }
    }

    mutating func point(x: Double, y: Double, radius: Double, total: SIMD4<Float>) {
        guard x.isFinite, y.isFinite, radius.isFinite else { return }
        let inverse = 1 / (radius * radius)
        let columns = Self.span(from: x - radius, through: x + radius)
        let side = 2 * radius + 1
        deposit(
            within: (columns, Self.span(from: y - radius, through: y + radius)),
            counted: side * side <= Self.most,
            volume: Double.pi * radius * radius / 3,
            columns: { _ in columns },
            weight: { column, row in
                let (across, down) = (Double(column) + 0.5 - x, Double(row) + 0.5 - y)
                let rest = 1 - (across * across + down * down) * inverse
                return rest > 0 ? rest * rest : 0
            },
            total: total
        )
    }

    mutating func line(from start: (x: Double, y: Double), to end: (x: Double, y: Double), radius: Double, total: SIMD4<Float>) {
        let (across, down) = (end.x - start.x, end.y - start.y)
        let length = (across * across + down * down).squareRoot()
        guard length.isFinite, start.x.isFinite, start.y.isFinite, radius.isFinite else { return }
        guard length > 1e-6 else { return point(x: start.x, y: start.y, radius: radius, total: total) }
        let direction = (x: across / length, y: down / length)
        let square = radius * radius
        let quintic = 5 * (square * square)
        let side = 2 * radius + 1
        let counted = (length + side) * side <= Self.most
        let middle = (x: Double(width) / 2 - start.x, y: Double(height) / 2 - start.y)
        let gone = counted ? 0 : Swift.min(Swift.max(middle.x * direction.x + middle.y * direction.y, 0), length)
        let left = length - gone
        let origin = (x: start.x + gone * direction.x, y: start.y + gone * direction.y)
        deposit(
            within: (
                Self.span(from: Swift.min(start.x, end.x) - radius, through: Swift.max(start.x, end.x) + radius),
                Self.span(from: Swift.min(start.y, end.y) - radius, through: Swift.max(start.y, end.y) + radius)
            ),
            counted: counted,
            volume: length * Double.pi * square / 3,
            columns: { row in
                let center = Double(row) + 0.5
                var (first, last) = (-gone, left)
                if direction.y != 0 {
                    let a = (center - radius - origin.y) / direction.y
                    let b = (center + radius - origin.y) / direction.y
                    (first, last) = (Swift.max(Swift.min(a, b), first), Swift.min(Swift.max(a, b), last))
                }
                let xs = (origin.x + first * direction.x, origin.x + last * direction.x)
                return Self.span(from: Swift.min(xs.0, xs.1) - radius, through: Swift.max(xs.0, xs.1) + radius)
            },
            weight: { column, row in
                let (x, y) = (Double(column) + 0.5 - origin.x, Double(row) + 0.5 - origin.y)
                let along = x * direction.x + y * direction.y
                let aside = x * x + y * y - along * along
                let rest = 1 - aside / square
                guard rest > 0 else { return 0 }
                let half = radius * rest.squareRoot()
                let low = Swift.max(-gone - along, -half)
                let high = Swift.max(Swift.min(left - along, half), low)
                let (low2, high2) = (low * low, high * high)
                let upper = high * (rest * rest - (2.0 / 3.0) * rest * high2 / square + high2 * high2 / quintic)
                let lower = low * (rest * rest - (2.0 / 3.0) * rest * low2 / square + low2 * low2 / quintic)
                return upper - lower
            },
            total: total
        )
    }

    static func span(from low: Double, through high: Double) -> (low: Double, high: Double) {
        ((low - 0.5).rounded(.down) + 1, (high - 0.5).rounded(.up) - 1)
    }

    @inline(__always)
    mutating func deposit(
        within box: (columns: (low: Double, high: Double), rows: (low: Double, high: Double)),
        counted: Bool,
        volume: Double,
        columns: (Int) -> (low: Double, high: Double),
        weight: (Int, Int) -> Double,
        total: SIMD4<Float>
    ) {
        let (right, bottom) = (width &- 1, height &- 1)
        guard box.rows.high >= 0, box.rows.low <= Double(bottom), box.columns.high >= 0, box.columns.low <= Double(right) else { return }
        let left = counted ? 0 &- Self.farthest : 0
        let (across, down) = counted ? (Self.farthest, Self.farthest) : (width, height)
        let rows = (
            low: Particle.cell(box.rows.low, from: left, below: down),
            high: Particle.cell(box.rows.high, from: left, below: down)
        )
        func span(_ row: Int) -> (low: Int, high: Int) {
            let span = columns(row)
            return (Particle.cell(span.low, from: left, below: across), Particle.cell(span.high, from: left, below: across))
        }
        scratch.removeAll(keepingCapacity: true)
        var sum = 0.0
        var row = rows.low
        while row <= rows.high {
            let span = span(row)
            let start = scratch.count &- span.low
            scratch.append(contentsOf: repeatElement(0, count: span.high &- span.low &+ 1))
            scratch.withUnsafeMutableBufferPointer { parts in
                var column = span.low
                while column <= span.high {
                    let part = weight(column, row)
                    unsafe parts[start &+ column] = part
                    sum += part
                    column &+= 1
                }
            }
            row &+= 1
        }
        guard sum > 0 else { return }
        let share = 1 / (counted ? sum : volume)
        let weights = scratch
        let width = width
        weights.withUnsafeBufferPointer { weights in
            values.withUnsafeMutableBufferPointer { pixels in
                var index = 0
                var row = rows.low
                while row <= rows.high {
                    let span = span(row)
                    if row >= 0, row <= bottom {
                        let base = row &* width
                        var column = Swift.max(span.low, 0)
                        let last = Swift.min(span.high, right)
                        while column <= last {
                            let part = unsafe weights[index &+ column &- span.low]
                            unsafe pixels[base &+ column].lanes += total * Float(part * share)
                            column &+= 1
                        }
                    }
                    index &+= span.high &- span.low &+ 1
                    row &+= 1
                }
            }
        }
    }
}
