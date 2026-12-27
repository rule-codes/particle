import Picture

extension Particle {
    struct Bounds {
        var low = (x: Double.infinity, y: Double.infinity)
        var high = (x: -Double.infinity, y: -Double.infinity)
    }
}

extension Particle.Bounds {
    mutating func hold(_ point: Picture.Plane.Point<2>) {
        low = (Swift.min(low.x, point[0]), Swift.min(low.y, point[1]))
        high = (Swift.max(high.x, point[0]), Swift.max(high.y, point[1]))
    }

    var middle: (x: Double, y: Double) {
        ((low.x + high.x) / 2, (low.y + high.y) / 2)
    }
}
