public import Picture

extension Particle {
    public struct Clearance: Sendable, Hashable {
        public var region: Picture.Plane.Rectangle

        public var floor: Double

        public var feather: Double

        public init(region: Picture.Plane.Rectangle, floor: Double = 0, feather: Double) {
            self.region = region
            self.floor = floor
            self.feather = feather
        }
    }
}

extension Particle.Clearance {
    public func distance(of point: Picture.Plane.Point<2>) -> Double {
        let across = Swift.max(region.llx.underlying - point[0], 0, point[0] - region.urx.underlying)
        let down = Swift.max(region.lly.underlying - point[1], 0, point[1] - region.ury.underlying)
        return (across * across + down * down).squareRoot()
    }

    public func opacity(at point: Picture.Plane.Point<2>, extent: Double = 0) -> Double {
        let gap = distance(of: point) - extent
        guard gap > 0 else { return floor }
        guard gap < feather else { return 1 }
        return floor + (1 - floor) * Easing<Double>.smoothstep(from: 0, to: feather, at: gap)
    }

    @inlinable
    public static func opacity(at point: Picture.Plane.Point<2>, extent: Double = 0, among clearances: some Swift.Sequence<Self>) -> Double {
        var opacity = 1.0
        for clearance in clearances { opacity = Swift.min(opacity, clearance.opacity(at: point, extent: extent)) }
        return opacity
    }
}
