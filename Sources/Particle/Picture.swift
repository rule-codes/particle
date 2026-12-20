import Numeric
public import Picture

extension Picture {
    public init(_ glint: Particle.Glint, at moment: Particle.Glint.Moment) {
        guard let band = glint.band(at: moment) else {
            self = .empty
            return
        }
        let lit: Picture = [.fill(glint.shape, .linear(band))]
        self = [.layer(Picture.Layer(glint.style.glow.map { $0.applied(to: lit) } ?? lit, operator: .lighter))]
    }
}

extension Picture {
    public init(_ shockwave: Particle.Shockwave, at moment: Particle.Shockwave.Moment) {
        let rings = shockwave.rings(at: moment).filter { $0.radius >= 0 && $0.pen > 0 }
        guard !rings.isEmpty else {
            self = .empty
            return
        }
        let strokes: Picture = Picture(
            rings.reversed().map { ring in
                let hard: Picture.Element =
                    ring.radius > 0
                    ? .stroke(
                        Picture.Plane.Path.circle(center: shockwave.place, radius: ring.radius),
                        .solid(ring.color),
                        width: ring.pen,
                        join: .round,
                        cap: .round
                    )
                    : .fill(Picture.Plane.Path.circle(center: shockwave.place, radius: ring.pen / 2), .solid(ring.color))
                guard ring.softness > 0 else { return hard }
                return .layer(Picture.Layer([hard], effects: [.blur(Picture.Effect.Blur(deviation: ring.softness))]))
            }
        )
        guard let glow = shockwave.style.glow else {
            self = [.layer(Picture.Layer(strokes, operator: .lighter))]
            return
        }
        self = [.layer(Picture.Layer(glow.applied(to: strokes), operator: .lighter))]
    }
}

extension Picture {
    public init(_ twinkle: Particle.Twinkle, at moment: Particle.Twinkle.Moment) {
        let shine = moment.shine
        guard shine > 0 else {
            self = .empty
            return
        }
        let style = twinkle.style
        let (x, y) = (twinkle.place[0], twinkle.place[1])
        let origin = Picture.Plane.Point<2>([0.0, 0.0])
        var lights: [Picture.Element] = style.rays.map { ray in
            let angle = ray.angle + style.turn * moment.shone
            let (c, s) = (Double.cos(angle), Double.sin(angle))
            let (long, thin) = (ray.length * shine, ray.width * shine)
            let drawn = Picture.Transform(rows: [[long * c, -thin * s, x], [long * s, thin * c, y]])
            return .group(Picture.Group([.falloff(style.color.faded(by: Float(shine)), center: origin, radius: 1)], transform: drawn))
        }
        let core = style.base + style.radius * shine
        if core > 0 {
            lights.append(.falloff(style.core.faded(by: Float(shine)), center: twinkle.place, radius: core))
        }
        self = [.layer(Picture.Layer(Picture(lights), operator: .lighter))]
    }
}
