extension Particles {
    public protocol Shape: Sendable {
        func home(_ draws: Particles.Draws) -> Particles.Home
    }
}
