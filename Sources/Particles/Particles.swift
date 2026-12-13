import Picture

public enum Particles {}

extension Particles {
    static func place(of point: Picture.Plane.Point<2>, around middle: (x: Double, y: Double)) -> Point<3, Double> {
        Point(x: point[0] - middle.x, y: middle.y - point[1], z: 0)
    }

    static func middle(of points: some Swift.Sequence<Picture.Plane.Point<2>>) -> (x: Double, y: Double) {
        var low = (x: Double.infinity, y: Double.infinity)
        var high = (x: -Double.infinity, y: -Double.infinity)
        for point in points {
            low = (Swift.min(low.x, point[0]), Swift.min(low.y, point[1]))
            high = (Swift.max(high.x, point[0]), Swift.max(high.y, point[1]))
        }
        guard low.x <= high.x, low.y <= high.y else { return (0, 0) }
        return ((low.x + high.x) / 2, (low.y + high.y) / 2)
    }

    static func centred(_ first: Double, _ second: Double, _ third: Double) -> Double {
        (first + second + third - 1.5) / 1.5
    }
}

extension Particles {
    static func placement(of frame: Picture.Plane.Rectangle, scale: Double) -> Picture.Transform {
        Picture.Transform(rows: [[1 / scale, 0, frame.llx.underlying], [0, 1 / scale, frame.lly.underlying]])
    }

    static func path(of frame: Picture.Plane.Rectangle) -> Picture.Plane.Path {
        let (left, top, right, bottom) = (frame.llx.underlying, frame.lly.underlying, frame.urx.underlying, frame.ury.underlying)
        let corners: [Picture.Plane.Point<2>] = [.init([left, top]), .init([right, top]), .init([right, bottom]), .init([left, bottom])]
        let sides = zip(corners, corners.dropFirst() + corners.prefix(1)).map { start, end in
            Picture.Plane.Path.Segment.line(.init(start: start, end: end))
        }
        return Picture.Plane.Path(subpaths: [.init(start: corners[0], segments: sides, isClosed: true)])
    }
}
