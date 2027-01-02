public import Particle

extension Particle {
    public enum Laws {}
}

extension Particle.Laws {
    public static func repeats(_ shape: some Particle.Shape, at draws: Particle.Draws) -> Bool {
        shape.home(draws) == shape.home(draws)
    }

    public static func finite(_ shape: some Particle.Shape, at draws: Particle.Draws) -> Bool {
        let home = shape.home(draws)
        let place = home.place.x.isFinite && home.place.y.isFinite && home.place.z.isFinite
        guard let normal = home.normal else { return place }
        return place && normal.x.isFinite && normal.y.isFinite && normal.z.isFinite
    }

    public static func repeats<Form: Particle.Form>(
        _ form: Form,
        casting grains: [Form.Grain],
        in setting: Form.Setting,
        at clock: Particle.Clock
    ) throws(Form.Failure) -> Bool {
        let first = try form.cast(grains, in: setting)
        let second = try form.cast(grains, in: setting)
        let one = first.pose(clock)
        let other = second.pose(clock)
        return grains.allSatisfy { first.order($0) == second.order($0) && one.dot($0) == other.dot($0) }
    }
}
