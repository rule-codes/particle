import Numeric
import Picture

extension Particle.Light {
    struct Sums {
        let light: Particle.Light
        var values: [Picture.Pixel]
        var scratch: [Double]

        init(_ light: Particle.Light) {
            self.light = light
            self.values = Array(repeating: Picture.Pixel(.zero), count: Int(clamping: light.width) * Int(clamping: light.height))
            self.scratch = []
        }
    }
}

extension Particle.Light.Sums {
    var scale: Double { light.scale }
    var footprint: Double { light.footprint }
    var width: Cardinal { light.width }
    var height: Cardinal { light.height }

    func total(of mote: Particle.Mote) -> SIMD4<Float> { light.total(of: mote) }
    func pixel(of position: Picture.Plane.Point<2>) -> (x: Double, y: Double) { light.pixel(of: position) }
    func gain(of trail: [Particle.Mote], persistence: Double) -> Double { light.gain(of: trail, persistence: persistence) }
}

extension Particle.Light {
    var sums: [Picture.Pixel] {
        var sums = Sums(self)
        for addition in additions {
            switch addition {
            case .mote(let mote): sums.add(mote)
            case .trail(let motes, let persistence): sums.add(trail: motes, persistence: persistence)
            case .light(let other): sums.add(other.sums)
            }
        }
        return sums.values
    }
}

extension Particle.Light.Sums {
    mutating func add(_ other: [Picture.Pixel]) {
        for index in values.indices { values[index].lanes += other[index].lanes }
    }

    mutating func add(_ mote: Particle.Mote) {
        let total = total(of: mote)
        guard total != .zero else { return }
        let at = pixel(of: mote.position)
        point(x: at.x, y: at.y, radius: Swift.max(mote.spread * scale, footprint), total: total)
    }

    mutating func add(trail motes: [Particle.Mote], persistence: Double) {
        guard let first = motes.first else { return }
        guard motes.contains(where: { $0 != first }) else { return add(first) }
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
        let columns = (low: Int((x - radius - 0.5).rounded(.down)) + 1, high: Int((x + radius - 0.5).rounded(.up)) - 1)
        deposit(
            rows: (Int((y - radius - 0.5).rounded(.down)) + 1, Int((y + radius - 0.5).rounded(.up)) - 1),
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
        deposit(
            rows: (
                Int((Swift.min(start.y, end.y) - radius - 0.5).rounded(.down)) + 1,
                Int((Swift.max(start.y, end.y) + radius - 0.5).rounded(.up)) - 1
            ),
            columns: { row in
                let center = Double(row) + 0.5
                var (first, last) = (0.0, length)
                if Swift.abs(direction.y) > 1e-12 {
                    let a = (center - radius - start.y) / direction.y
                    let b = (center + radius - start.y) / direction.y
                    (first, last) = (Swift.max(Swift.min(a, b), 0), Swift.min(Swift.max(a, b), length))
                    guard first <= last else { return (1, 0) }
                } else if Swift.abs(center - start.y) >= radius {
                    return (1, 0)
                }
                let xs = (start.x + first * direction.x, start.x + last * direction.x)
                return (
                    Int((Swift.min(xs.0, xs.1) - radius - 0.5).rounded(.down)) + 1,
                    Int((Swift.max(xs.0, xs.1) + radius - 0.5).rounded(.up)) - 1
                )
            },
            weight: { column, row in
                let (x, y) = (Double(column) + 0.5 - start.x, Double(row) + 0.5 - start.y)
                let along = x * direction.x + y * direction.y
                let aside = x * x + y * y - along * along
                let rest = 1 - aside / square
                guard rest > 0 else { return 0 }
                let half = radius * rest.squareRoot()
                let low = Swift.max(-along, -half)
                let high = Swift.min(length - along, half)
                guard high > low else { return 0 }
                let (low2, high2) = (low * low, high * high)
                let upper = high * (rest * rest - (2.0 / 3.0) * rest * high2 / square + high2 * high2 / quintic)
                let lower = low * (rest * rest - (2.0 / 3.0) * rest * low2 / square + low2 * low2 / quintic)
                return upper - lower
            },
            total: total
        )
    }

    @inline(__always)
    mutating func deposit(
        rows: (low: Int, high: Int),
        columns: (Int) -> (low: Int, high: Int),
        weight: (Int, Int) -> Double,
        total: SIMD4<Float>
    ) {
        let width = Int(clamping: self.width)
        let height = Int(clamping: self.height)
        guard rows.high >= 0, rows.low < height, rows.low <= rows.high else { return }
        scratch.removeAll(keepingCapacity: true)
        var sum = 0.0
        var row = rows.low
        while row <= rows.high {
            let span = columns(row)
            if span.low <= span.high {
                let start = scratch.count - span.low
                scratch.append(contentsOf: repeatElement(0, count: span.high - span.low + 1))
                scratch.withUnsafeMutableBufferPointer { parts in
                    var column = span.low
                    while column <= span.high {
                        let part = weight(column, row)
                        unsafe parts[start + column] = part
                        sum += part
                        column += 1
                    }
                }
            }
            row += 1
        }
        guard sum > 0 else { return }
        let share = 1 / sum
        let weights = scratch
        weights.withUnsafeBufferPointer { weights in
            values.withUnsafeMutableBufferPointer { pixels in
                var index = 0
                var row = rows.low
                while row <= rows.high {
                    let span = columns(row)
                    guard span.low <= span.high else {
                        row += 1
                        continue
                    }
                    if row >= 0, row < height {
                        let base = row * width
                        var column = Swift.max(span.low, 0)
                        let last = Swift.min(span.high, width - 1)
                        while column <= last {
                            let part = unsafe weights[index + column - span.low]
                            if part > 0 { unsafe pixels[base + column].lanes += total * Float(part * share) }
                            column += 1
                        }
                    }
                    index += span.high - span.low + 1
                    row += 1
                }
            }
        }
    }
}
