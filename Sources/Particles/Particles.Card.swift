public import Picture
public import Vector

extension Particles {
    public struct Card: Sendable, Hashable {
        public var center: Picture.Plane.Point<2>

        public var across: Vector<2, Double>

        public var along: Vector<2, Double>

        public var cut: Cut

        public var color: Picture.Color

        public var brightness: Double

        public var glint: Double

        public var shine: Picture.Color

        public var blur: Double

        public var distance: Double

        public init(
            center: Picture.Plane.Point<2>,
            across: Vector<2, Double>,
            along: Vector<2, Double>,
            cut: Cut = .rectangle,
            color: Picture.Color,
            brightness: Double = 1,
            glint: Double = 0,
            shine: Picture.Color = .white,
            blur: Double = 0,
            distance: Double = 0
        ) {
            self.center = center
            self.across = across
            self.along = along
            self.cut = cut
            self.color = color
            self.brightness = brightness
            self.glint = glint
            self.shine = shine
            self.blur = blur
            self.distance = distance
        }
    }
}

extension Particles.Card {
    public init?(
        _ pose: Particles.Pose,
        width: Double,
        height: Double,
        cut: Cut = .rectangle,
        color: Picture.Color,
        shade: Double = 0.5,
        sheen: Particles.Sheen? = nil,
        through view: Particles.View
    ) {
        func end(_ axis: Vector<3, Double>, _ length: Double) -> Point<3, Double> {
            Point(x: pose.place.x + axis.x * length, y: pose.place.y + axis.y * length, z: pose.place.z + axis.z * length)
        }
        guard
            let middle = view.sight(of: pose.place),
            let side = view.sight(of: end(pose.across, width / 2)),
            let top = view.sight(of: end(pose.along, height / 2))
        else { return nil }
        let normal = view.direction(pose.normal)
        let facing = Swift.abs(normal.z)
        self.init(
            center: middle.position,
            across: Vector(x: side.position[0] - middle.position[0], y: side.position[1] - middle.position[1]),
            along: Vector(x: top.position[0] - middle.position[0], y: top.position[1] - middle.position[1]),
            cut: cut,
            color: color,
            brightness: 1 - shade * (1 - facing),
            glint: sheen?.glint(normal: normal) ?? 0,
            shine: sheen?.color ?? .white,
            blur: middle.blur,
            distance: middle.distance
        )
    }

    static func coverage(
        at point: (x: Double, y: Double),
        center: (x: Double, y: Double),
        across: (x: Double, y: Double),
        along: (x: Double, y: Double),
        cut: Cut,
        half: Double,
        slabs: (first: (x: Double, y: Double, width: Double), second: (x: Double, y: Double, width: Double))
    ) -> Double {
        let offset = (x: point.x - center.x, y: point.y - center.y)
        func share(_ slab: (x: Double, y: Double, width: Double)) -> Double {
            let place = offset.x * slab.x + offset.y * slab.y
            let low = Swift.max(place - half, -slab.width)
            let high = Swift.min(place + half, slab.width)
            return high > low ? (high - low) / (2 * half) : 0
        }
        switch cut {
        case .rectangle:
            return share(slabs.first) * share(slabs.second)

        case .ellipse:
            let determinant = across.x * along.y - along.x * across.y
            guard Swift.abs(determinant) > 1e-12 else { return 0 }
            let u = (offset.x * along.y - offset.y * along.x) / determinant
            let v = (across.x * offset.y - across.y * offset.x) / determinant
            let radius = (u * u + v * v).squareRoot()
            let thin = Swift.min(1, Swift.min(slabs.first.width, slabs.second.width) / half)
            guard radius > 1e-12 else { return thin }
            let gradient = (
                x: (along.y * u - across.y * v) / (determinant * radius),
                y: (-along.x * u + across.x * v) / (determinant * radius)
            )
            let steep = (gradient.x * gradient.x + gradient.y * gradient.y).squareRoot()
            let distance = (radius - 1) / Swift.max(steep, 1e-12)
            return Swift.min(Swift.max(0.5 - distance / (2 * half), 0), 1) * thin
        }
    }
}

extension Particles.Card {
    public func softness(scale: Double = 1) -> Double {
        Swift.max(blur, 0.5 / (scale > 0 && scale.isFinite ? scale : 1))
    }

    public func extent(scale: Double = 1) -> Picture.Plane.Rectangle {
        let soft = 2 * softness(scale: scale)
        let reach = (x: Swift.abs(across.x) + Swift.abs(along.x) + soft, y: Swift.abs(across.y) + Swift.abs(along.y) + soft)
        return Picture.Plane.Rectangle(
            llx: .quantized(center[0] - reach.x),
            lly: .quantized(center[1] - reach.y),
            urx: .quantized(center[0] + reach.x),
            ury: .quantized(center[1] + reach.y)
        )
    }

    public func reach(scale: Double = 1) -> Double {
        let soft = 2 * softness(scale: scale)
        let x = Swift.abs(across.x) + Swift.abs(along.x) + soft
        let y = Swift.abs(across.y) + Swift.abs(along.y) + soft
        return (x * x + y * y).squareRoot()
    }

    public func faded(by opacity: Double) -> Self {
        var card = self
        card.color = color.faded(by: Float(opacity))
        return card
    }
}
