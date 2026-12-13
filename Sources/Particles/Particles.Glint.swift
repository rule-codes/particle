import Numeric
public import Picture
import Standard_Library_Extensions

extension Particles {
    public struct Glint: Sendable, Hashable {
        public var shape: Picture.Plane.Path
        public var style: Style

        public init(over shape: Picture.Plane.Path, style: Style) {
            self.shape = shape
            self.style = style
        }
    }
}

extension Particles.Glint {
    var direction: (x: Double, y: Double) {
        (Double.cos(style.slant), Double.sin(style.slant))
    }

    public func middle(at moment: Moment) -> Double? {
        guard let box = shape.boundingBox else { return nil }
        let way = direction
        let along = [
            (box.llx.underlying, box.lly.underlying), (box.urx.underlying, box.lly.underlying),
            (box.llx.underlying, box.ury.underlying), (box.urx.underlying, box.ury.underlying),
        ].map { $0.0 * way.x + $0.1 * way.y }
        guard let low = along.min(), let high = along.max() else { return nil }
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
