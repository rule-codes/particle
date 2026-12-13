extension Particles.Light {
    enum Addition: Sendable, Hashable {
        case mote(Particles.Mote)

        case trail([Particles.Mote], persistence: Double)

        case light(Particles.Light)
    }
}
