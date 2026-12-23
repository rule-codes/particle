import Numeric
import Particle
import Testing

extension `Particle Tests` {
    @Suite
    struct `A flow goes along a trace and round again` {}
}

extension `Particle Tests`.`A flow goes along a trace and round again` {
    typealias Tests = `Particle Tests`

    static let places: [Point<3, Double>] = [
        Point(x: 0, y: 0, z: 0), Point(x: 3, y: 0, z: 0), Point(x: 3, y: 4, z: 0),
        Point(x: 10, y: 4, z: 0), Point(x: 10, y: 6, z: 0),
    ]

    @Test
    func `A chain runs through its places in order, and a step longer than the gap is a break`() throws {
        let chain = try #require(Particle.Trace(through: Self.places))
        #expect(chain.length == 3 + 4 + 7 + 2)
        #expect(chain.place(along: 0) == Self.places[0])
        #expect(chain.place(along: 5) == Point(x: 3, y: 2, z: 0))
        let broken = try #require(Particle.Trace(through: Self.places, gap: 5))
        #expect(broken.length == 3 + 4 + 2)
        #expect(broken.place(along: 7) == Self.places[2])
        #expect(broken.place(along: 7.5) == Point(x: 10, y: 4.5, z: 0))
        #expect(broken.place(along: 8) == Point(x: 10, y: 5, z: 0))
        let closed = try #require(Particle.Trace(through: Self.places, closure: .closed))
        #expect(abs(closed.length - (16 + (100.0 + 36).squareRoot())) < 1e-12)
        #expect(Particle.Trace(through: [Self.places[0], Self.places[0]]) == nil)
        #expect(Particle.Trace(through: Self.places, gap: 1) == nil)
    }

    @Test
    func `A distance is taken around the whole length, so a flow goes round forever`() throws {
        let chain = try #require(Particle.Trace(through: Self.places, closure: .closed))
        for distance in [0.0, 1.5, 7.25, 13, 20.4] {
            let here = chain.place(along: distance)
            #expect(Tests.distance(chain.place(along: distance + chain.length), here) < 1e-9)
            #expect(Tests.distance(chain.place(along: distance - 3 * chain.length), here) < 1e-9)
        }
        let draws = Tests.population.draws(of: 17)
        #expect(chain.home(draws).place == chain.place(along: draws[0] * chain.length))
    }
}
