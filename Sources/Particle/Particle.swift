import Picture

public enum Particle {}

extension Particle {
    static func place(of point: Picture.Plane.Point<2>, around middle: (x: Double, y: Double)) -> Point<3, Double> {
        Point(x: point[0] - middle.x, y: middle.y - point[1], z: 0)
    }

    static func middle(of points: some Swift.Sequence<Picture.Plane.Point<2>>) -> (x: Double, y: Double) {
        var bounds = Bounds()
        for point in points { bounds.hold(point) }
        return bounds.middle
    }

    static func centred(_ first: Double, _ second: Double, _ third: Double) -> Double {
        (first + second + third - 1.5) / 1.5
    }

    static func cell(_ place: Double, from low: Int, below end: Int) -> Int {
        guard place > Double(low) else { return low }
        let high = end &- 1
        guard place < Double(high) else { return high }
        return Int(place)
    }
}

extension Particle {
    static func size(of frame: Picture.Plane.Rectangle, scale: Double) throws(Raster<Picture.Pixel>.Error) -> (width: Int, height: Int) {
        let across = Swift.max(((frame.urx.underlying - frame.llx.underlying) * scale).rounded(.up), 0)
        let down = Swift.max(((frame.ury.underlying - frame.lly.underlying) * scale).rounded(.up), 0)
        guard let width = Int(exactly: across), let height = Int(exactly: down) else { throw .count }
        guard !width.multipliedReportingOverflow(by: height).overflow else { throw .count }
        return (width, height)
    }

    static func placement(of frame: Picture.Plane.Rectangle, scale: Double) -> Picture.Transform {
        Picture.Transform(rows: [[1 / scale, 0, frame.llx.underlying], [0, 1 / scale, frame.lly.underlying]])
    }

    static func path(of frame: Picture.Plane.Rectangle) -> Picture.Plane.Path {
        let (left, top, right, bottom) = (frame.llx.underlying, frame.lly.underlying, frame.urx.underlying, frame.ury.underlying)
        let first: Picture.Plane.Point<2> = .init([left, top])
        let second: Picture.Plane.Point<2> = .init([right, top])
        let third: Picture.Plane.Point<2> = .init([right, bottom])
        let fourth: Picture.Plane.Point<2> = .init([left, bottom])
        let sides: [Picture.Plane.Path.Segment] = [
            .line(.init(start: first, end: second)),
            .line(.init(start: second, end: third)),
            .line(.init(start: third, end: fourth)),
            .line(.init(start: fourth, end: first)),
        ]
        return Picture.Plane.Path(subpaths: [.init(start: first, segments: sides, isClosed: true)])
    }
}
