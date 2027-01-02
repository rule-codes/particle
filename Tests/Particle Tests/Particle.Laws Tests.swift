import Particle
import Particle_Test_Support
import Testing
import Threefry
import Vector

@Suite struct `Particle.Laws Tests` {
    struct Nowhere: Particle.Shape {
        func home(_ draws: Particle.Draws) -> Particle.Home {
            Particle.Home(place: Point(x: .nan, y: 0, z: 0))
        }
    }

    @Test(arguments: 0..<8)
    func `a disc gives a particle the same finite home each time`(particle: Int) {
        let disc = Particle.Disc(center: Point(x: 1, y: 2, z: 3), radius: 4)
        let draws = Particle.Draws(seed: Threefry.Key(1, 1), particle: Ordinal(UInt(particle)))
        #expect(Particle.Laws.repeats(disc, at: draws))
        #expect(Particle.Laws.finite(disc, at: draws))
    }

    @Test
    func `a home that is no number breaks the laws of a shape`() {
        let draws = Particle.Draws(seed: Threefry.Key(1, 1), particle: 1)
        #expect(!Particle.Laws.finite(Nowhere(), at: draws))
        #expect(!Particle.Laws.repeats(Nowhere(), at: draws))
    }

    @Test
    func `a form casts the same grains the same way each time`() {
        let clock = Particle.Clock(`Particle Tests`.seconds(1500), rate: `Particle Tests`.thirty)
        let row = `Particle Tests`.`A formation walks grains from form to form`.Row(height: 3)
        #expect(Particle.Laws.repeats(row, casting: Array(0..<5), in: 10, at: clock))
    }
}
