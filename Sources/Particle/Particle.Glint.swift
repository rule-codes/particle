import Numeric
public import Picture
import Standard_Library_Extensions

extension Particle {
    public struct Glint: Sendable, Hashable {
        public var shape: Picture.Plane.Path
        public var style: Style

        public init(over shape: Picture.Plane.Path, style: Style) {
            self.shape = shape
            self.style = style
        }
    }
}

extension Particle.Glint {
    var direction: (x: Double, y: Double) {
        (Double.cos(style.slant), Double.sin(style.slant))
    }

    public func middle(at moment: Moment) -> Double? {
        guard let box = shape.boundingBox else { return nil }
        let way = direction
        let (left, right) = (box.llx.underlying * way.x, box.urx.underlying * way.x)
        let (top, bottom) = (box.lly.underlying * way.y, box.ury.underlying * way.y)
        let low = Swift.min(left, right) + Swift.min(top, bottom)
        let high = Swift.max(left, right) + Swift.max(top, bottom)
        let half = style.width / 2
        return low - half + (high - low + style.width) * moment.swept
    }

    public func band(at moment: Moment) -> Picture.Paint.Linear? {
        guard moment.swept > 0, moment.swept < 1, moment.light > 0, style.width > 0, let middle = middle(at: moment) else { return nil }
        let way = direction
        let half = style.width / 2
        let peak = style.color.faded(by: Float((style.strength * moment.light).clamped(to: 0...1)))
        let gradient = Picture.Gradient([
            .init(offset: 0, color: style.color.faded(by: 0)),
            .init(offset: 0.5, color: peak),
            .init(offset: 1, color: style.color.faded(by: 0)),
        ])
        return Picture.Paint.Linear(
            from: Picture.Plane.Point<2>([(middle - half) * way.x, (middle - half) * way.y]),
            to: Picture.Plane.Point<2>([(middle + half) * way.x, (middle + half) * way.y]),
            gradient
        )
    }
}
