extension Particle.Light {
    enum Addition: Sendable, Hashable {
        case mote(Particle.Mote)

        case trail([Particle.Mote], persistence: Double)

        case light(Particle.Light)
    }
}
