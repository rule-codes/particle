import Particle
import Testing

extension `Particle Tests` {
    @Suite
    struct `Confetti flies out of a burst and falls through the frame` {}
}

extension `Particle Tests`.`Confetti flies out of a burst and falls through the frame` {
    static let frame = `Particle Tests`.rectangle(0, 0, 1000, 600)
    static let view = Particle.View(
        camera: .perspective(distance: 1600, scale: 1, viewport: frame, near: 40, far: 20000, depth: .unit),
        viewport: frame
    )
    static let population = Particle.Population(seed: Threefry.Key(5, 1), count: 60)
    static let colours = [Picture.Color.white, .black]

    static func confetti(from origin: Point<3, Double>, velocity: Vector<3, Double>, colours: [Picture.Color] = colours) -> Particle.Confetti {
        Particle.Confetti(
            pieces: population.particles.compactMap { particle in
                Particle.Confetti.Piece(from: origin, after: 0, velocity: velocity, colours: colours, draws: population.draws(of: particle))
            }
        )
    }

    @Test
    func `A burst has a scrap for each particle and shows none before it starts`() {
        let origin = Point<3, Double>(x: 0, y: 0, z: 0)
        let burst = Self.confetti(from: origin, velocity: Vector(x: 0, y: 900, z: 0))
        #expect(burst.pieces.count == 60)
        #expect(burst.cards(after: 0, through: Self.view).isEmpty)
        #expect(!burst.cards(after: 0.2, through: Self.view).isEmpty)
        #expect(Self.confetti(from: origin, velocity: Vector(x: 0, y: 900, z: 0), colours: []).pieces.isEmpty)
    }

    @Test
    func `What drifts starts above the frame and comes into it`() {
        let drift = Self.confetti(from: Point(x: 0, y: 400, z: 0), velocity: Vector(x: 0, y: -100, z: 0))
        #expect(drift.cards(after: 0.05, through: Self.view).count < drift.cards(after: 3, through: Self.view).count)
    }
}
