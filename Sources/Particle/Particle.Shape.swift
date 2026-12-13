extension Particle {
    public protocol Shape: Sendable {
        func home(_ draws: Particle.Draws) -> Particle.Home
    }
}
