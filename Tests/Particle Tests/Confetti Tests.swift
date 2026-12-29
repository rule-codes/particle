import Particle
import Testing

extension `Particle Tests` {
    @Suite
    struct `Confetti flies out of a burst and falls through the frame` {}
}

extension `Particle Tests`.`Confetti flies out of a burst and falls through the frame` {
    static let frame = `Particle Tests`.rectangle(0, 0, 1000, 600)
    static func view() throws -> Particle.View {
        .init(camera: try .init(distance: 1600, scale: 1, viewport: frame, near: 40, far: 20000, depth: .unit), viewport: frame)
    }
    static let population = Particle.Population(seed: Threefry.Key(5, 1), count: 60)
    static let colours = [Picture.Color.white, .black]

    @Test
    func `A burst has a scrap for each particle and shows none before it starts`() throws {
        let burst = Particle.Confetti(pieces: Particle.Confetti.burst(from: Point(x: 0, y: 0, z: 0), Self.population, colours: Self.colours))
        #expect(burst.pieces.count == 60)
        #expect(try burst.cards(after: 0, through: Self.view()).isEmpty)
        #expect(try !burst.cards(after: 0.2, through: Self.view()).isEmpty)
        #expect(Particle.Confetti.burst(from: Point(x: 0, y: 0, z: 0), Self.population, colours: []).isEmpty)
    }

    @Test
    func `What drifts starts above the frame and comes into it`() throws {
        let drift = Particle.Confetti(pieces: Particle.Confetti.drift(over: 1000, 600, for: 1, Self.population, colours: Self.colours))
        #expect(try drift.cards(after: 0.05, through: Self.view()).count < drift.cards(after: 3, through: Self.view()).count)
    }
}

extension `Particle Tests`.`Confetti flies out of a burst and falls through the frame` {
    @Test
    func `A scrap thrown at no speed that is a number is none, and one over a cleared place is not drawn`() throws {
        let draws = Self.population.draws(of: 1)
        #expect(Particle.Confetti.Piece(from: Point(x: 0, y: 0, z: 0), after: 0, velocity: Vector(x: .nan, y: 0, z: 0), colours: Self.colours, draws: draws) == nil)
        let burst = Particle.Confetti(pieces: Particle.Confetti.burst(from: Point(x: 0, y: 0, z: 0), Self.population, colours: Self.colours))
        let everywhere = Particle.Clearance(region: `Particle Tests`.rectangle(-5000, -5000, 10000, 10000), feather: 1)
        #expect(try burst.cards(after: 0.2, through: Self.view(), clearing: [everywhere]).isEmpty)
        let colours = Set(burst.pieces.map(\.colour))
        #expect(colours == Set(Self.colours))
    }

    @Test
    func `Most of a burst flies up, half of it as strips, and more of the rest is square than round`() {
        let many = Particle.Population(seed: Threefry.Key(5, 1), count: 2000)
        let pieces = Particle.Confetti.burst(from: Point(x: 0, y: 0, z: 0), many, colours: Self.colours)
        #expect(abs(pieces.count { $0.flight.y.velocity > 260 } - 1820) < 60)
        #expect(abs(pieces.count { $0.width > $0.height } - 1000) < 90)
        #expect(abs(pieces.count { $0.width == $0.height && $0.cut == .rectangle } - 600) < 80)
        #expect(abs(pieces.count { $0.width == $0.height && $0.cut == .ellipse } - 400) < 70)
    }

    @Test
    func `The scraps of a burst turn the same ways on every platform`() {
        let pieces = Particle.Confetti.burst(from: Point(x: 0, y: 0, z: 0), Self.population, colours: Self.colours).prefix(8)
        #expect(pieces.map { $0.flight.flutter.spinning.underlying < 0 } == [true, true, false, false, true, true, true, true])
        #expect(pieces.map { $0.flight.flutter.tumbling.underlying < 0 } == [true, false, true, true, false, false, false, false])
    }

    static func still(at x: Double, _ y: Double) throws -> Particle.Confetti {
        let flight = try Particle.Flight(from: Point(x: x, y: y, z: 0), velocity: Vector(x: 0, y: 0, z: 0), acceleration: Vector(x: 0, y: 0, z: 0), drag: 1)
        return Particle.Confetti(pieces: [.init(flight: flight, width: 4, height: 6, cut: .rectangle, colour: .white)])
    }

    @Test
    func `A scrap whose reach only touches the frame is not drawn, and one a hair nearer is`() throws {
        let frame = `Particle Tests`.rectangle(0, 0, 1024, 512)
        let camera = try Picture.Scene.Camera(distance: 1024, scale: 1, viewport: frame, near: 64, far: 4096, depth: .unit)
        let view = Particle.View(camera: camera, viewport: frame)
        for (x, y) in [(-517.0, 0.0), (517, 0), (0, 261), (0, -261)] {
            #expect(try Self.still(at: x, y).cards(after: 1, through: view).isEmpty, "\(x), \(y)")
            #expect(try Self.still(at: x * 0.999, y * 0.999).cards(after: 1, through: view).count == 1)
        }
    }

    @Test
    func `A scrap faded to a hundredth is not drawn, and one faded less is`() throws {
        for (floor, count) in [(0.01, 0), (0.02, 1)] {
            let clearance = Particle.Clearance(region: Self.frame, floor: floor, feather: 1)
            #expect(try Self.still(at: 0, 0).cards(after: 1, through: Self.view(), clearing: [clearance]).count == count)
        }
    }
}
