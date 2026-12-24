import Numeric
public import Picture

extension Particle {
    public struct Light: Sendable, Hashable {
        public let frame: Picture.Plane.Rectangle

        public let scale: Double

        public let footprint: Double

        public let width: Cardinal

        public let height: Cardinal

        var additions: [Addition]

        public init(frame: Picture.Plane.Rectangle, scale: Double = 1, footprint: Double = 1.25) {
            let scale = scale > 0 && scale.isFinite ? scale : 1
            let across = Swift.max(((frame.urx.underlying - frame.llx.underlying) * scale).rounded(.up), 0)
            let down = Swift.max(((frame.ury.underlying - frame.lly.underlying) * scale).rounded(.up), 0)
            self.frame = frame
            self.scale = scale
            self.footprint = Swift.max(footprint, 1)
            self.width = Cardinal(UInt(across))
            self.height = Cardinal(UInt(down))
            self.additions = []
        }
    }
}

extension Particle.Light {
    public func total(of mote: Particle.Mote) -> SIMD4<Float> {
        let radius = mote.radius * scale
        let amount = Float(mote.strength * Double.pi * radius * radius / 3)
        let pixel = mote.color.pixel
        let light = SIMD4<Float>(pixel.color.red, pixel.color.green, pixel.color.blue, pixel.alpha) * amount
        return amount.isFinite && light.x.isFinite && light.y.isFinite && light.z.isFinite && light.w.isFinite ? light : .zero
    }

    @usableFromInline
    func pixel(of position: Picture.Plane.Point<2>) -> (x: Double, y: Double) {
        ((position[0] - frame.llx.underlying) * scale, (position[1] - frame.lly.underlying) * scale)
    }

    @inlinable
    public func gain(of trail: some Swift.Collection<Particle.Mote>, persistence: Double) -> Double {
        guard persistence != 0, persistence.isFinite, let first = trail.first else { return 1 }
        var length = 0.0
        var spread = 0.0
        var previous = pixel(of: first.position)
        for mote in trail {
            let at = pixel(of: mote.position)
            let (across, down) = (at.x - previous.x, at.y - previous.y)
            length += (across * across + down * down).squareRoot()
            spread += mote.spread
            previous = at
        }
        let radius = Swift.max(spread / Double(trail.count) * scale, footprint)
        let half = Swift.min(length / 2, radius)
        let (square, quartic) = (radius * radius, radius * radius * radius * radius)
        let core = half - 2 * half * half * half / (3 * square) + half * half * half * half * half / (5 * quartic)
        guard length > 0, core > 0, length.isFinite else { return 1 }
        let gain = Double.exp(persistence * Double.log(length / (2 * core)))
        return gain.isFinite ? gain : 1
    }
}

extension Particle.Light {
    public mutating func add(_ mote: Particle.Mote) {
        additions.append(.mote(mote))
    }

    public mutating func add(trail motes: some Swift.Collection<Particle.Mote>, persistence: Double = 0) {
        let motes = Array(motes)
        guard let first = motes.first else { return }
        guard motes.contains(where: { $0 != first }) else { return add(first) }
        additions.append(.trail(motes, persistence: persistence))
    }

    public mutating func add(_ other: Self) throws(Particle.Light.Error) {
        guard other.frame == frame, other.scale == scale, other.width == width, other.height == height else { throw .mismatch }
        additions.append(.light(other))
    }
}

extension Particle.Light {
    public var raster: Raster<Picture.Pixel> {
        var pixels = sums
        for index in pixels.indices { pixels[index].alpha = Swift.min(pixels[index].alpha, 1) }
        do throws(Raster<Picture.Pixel>.Error) {
            return try Raster(width: width, height: height, pixels: pixels)
        } catch {
            preconditionFailure("the light holds a pixel for every place of its raster")
        }
    }

    public var image: Picture.Image {
        Picture.Image(self, placement: Particle.placement(of: frame, scale: scale))
    }

    public var element: Picture.Element {
        .layer(Picture.Layer([.fill(Particle.path(of: frame), .image(image))], operator: .lighter))
    }

    public var sum: SIMD4<Float> {
        sums.reduce(.zero) { $0 + $1.lanes }
    }
}

extension Particle.Light: Picture.Image.Drawing {
    public func raster(through renderer: Picture.Renderer) throws(Picture.Renderer.Error) -> Raster<Picture.Pixel> {
        raster
    }
}
