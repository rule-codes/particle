import Particle
import Testing

extension `Particle Tests` {
    @Suite
    struct `A formation walks grains from form to form` {}
}

extension `Particle Tests`.`A formation walks grains from form to form` {
    typealias Tests = `Particle Tests`
    typealias Formation = Particle.Formation<Int, Double, Never>

    struct Row: Particle.Form {
        typealias Grain = Int
        typealias Setting = Double
        typealias Failure = Never

        let height: Double

        func cast(_ grains: [Int], in setting: Double) -> Formation.Cast {
            let last = Double(Swift.max(grains.indices.last ?? 0, 1))
            return Formation.Cast(
                order: { Double($0) / last },
                pose: { _ in
                    Formation.Pose { grain in
                        Particle.Dot(x: Double(grain) * setting, y: height, radius: 1, color: .white, strength: 1)
                    }
                }
            )
        }
    }

    static let passage = Particle.Passage(from: Tests.seconds(1000), to: Tests.seconds(3000), each: Tests.seconds(500))

    static let walk: Formation.Walk = {
        let formation = Formation(
            [
                Formation.Step(Row(height: 0)),
                Formation.Step(Row(height: 100), by: { _ in Self.passage }, dimming: { _, share in share }),
            ],
            rate: `Particle Tests`.thirty
        )
        return Formation.Walk(formation, Array(0..<5), in: 10)
    }()

    func dots(at thousandths: Int) -> [Particle.Dot] {
        let clock = Self.walk.clock(Tests.seconds(thousandths))
        let poses = Self.walk.poses(clock)
        return Self.walk.grains.indices.compactMap { Self.walk.dot(Ordinal(UInt($0)), poses, clock) }
    }

    @Test
    func `A clock reads its instant as frames at its rate and as seconds`() {
        let clock = Particle.Clock(Tests.seconds(1500), opened: Tests.seconds(1000), rate: `Particle Tests`.thirty)
        #expect(clock.position == 45)
        #expect(clock.opened == 30)
        #expect(clock.seconds == 1.5)
        #expect(Particle.Clock(Tests.seconds(1500), rate: `Particle Tests`.thirty).opened == 45)
        #expect(Self.walk.clock(Tests.seconds(1500)) == Particle.Clock(Tests.seconds(1500), rate: `Particle Tests`.thirty))
    }

    @Test
    func `Before the passage every grain is in the first form, after it in the last`() {
        let before = dots(at: 900)
        #expect(before.count == 5)
        #expect(before.allSatisfy { $0.mote.position[1] == 0 && $0.mote.strength == 1 })
        #expect(before.map { $0.mote.position[0] } == [0, 10, 20, 30, 40])
        let after = dots(at: 3000)
        #expect(after.allSatisfy { $0.mote.position[1] == 100 && $0.mote.strength == 1 })
    }

    @Test
    func `On its way a grain lies between the forms, dimmed by its step at its share`() {
        let share = Self.passage.share(of: 0.5, after: 2)
        #expect(share > 0 && share < 1)
        let dot = dots(at: 2000)[2]
        #expect(dot.mote.position[1] > 0 && dot.mote.position[1] < 100)
        #expect(abs(dot.mote.strength - share) < 1e-12)
        #expect(dots(at: 2000)[0].mote.position[1] == 100)
        #expect(dots(at: 2000)[4].mote.position[1] == 0)
    }

    @Test
    func `A formation of no steps sees nothing and adds no light`() throws {
        let empty = Formation.Walk(Formation([], rate: `Particle Tests`.thirty), Array(0..<3), in: 1)
        let clock = empty.clock(Tests.seconds(500))
        #expect(empty.dot(0, empty.poses(clock), clock) == nil)
        let light = empty.light(at: Tests.seconds(500), shutter: .closed, frame: Tests.rectangle(0, 0, 50, 120), persistence: 0, faintest: 0)
        #expect(try light.sum == .zero)
    }

    @Test
    func `A walk's light holds every grain it sees`() throws {
        let light = Self.walk.light(at: Tests.seconds(3000), shutter: .closed, frame: Tests.rectangle(-5, -5, 60, 120), persistence: 0, faintest: 0)
        #expect(try light.sum.w > 0)
        #expect(Self.walk.behind(Self.walk.clock(Tests.seconds(0))).elements.isEmpty)
    }

    @Test
    func `A step without a passage or dimming is reached at once and kept at full strength, and a cast draws nothing of its own`() {
        let formation = Formation(
            [
                Formation.Step(Row(height: 0)),
                Formation.Step(Row(height: 50)),
                Formation.Step(Row(height: 100), by: { _ in Self.passage }),
            ],
            rate: `Particle Tests`.thirty
        )
        let walk = Formation.Walk(formation, Array(0..<5), in: 10)
        func first(at thousandths: Int) -> Particle.Dot? {
            let clock = walk.clock(Tests.seconds(thousandths))
            return walk.dot(0, walk.poses(clock), clock)
        }
        #expect(first(at: 0)?.mote.position == Tests.at(0, 50))
        #expect(first(at: 1250).map { $0.mote.position[1] > 50 && $0.mote.position[1] < 100 && $0.mote.strength == 1 } == true)
        let clock = walk.clock(Tests.seconds(0))
        let picture: Picture = [.fill(.circle(center: Tests.at(1, 1), radius: 1), .solid(.white))]
        #expect(walk.behind(clock) == [])
        #expect(walk.over(clock, picture) == picture)
    }
}

extension `Particle Tests` {
    @Suite
    struct `A grain draws its look from its style` {}
}

extension `Particle Tests`.`A grain draws its look from its style` {
    typealias Tests = `Particle Tests`

    static let style = Particle.Grain.Style(
        large: .init(share: 0.02, radius: 1.6, spread: 1.5),
        small: .init(radius: 0.5, spread: 1.0),
        brightness: .init(least: 0.45, spread: 0.55),
        tone: 0.5
    )

    @Test
    func `A grain's size, light and tone lie in its style's ranges, drawn from its own draws`() {
        for number in (0..<200) {
            let particle = Ordinal(UInt(number))
            let grain = Particle.Grain(particle, at: particle, of: Tests.population, style: Self.style)
            let look = Tests.population.draws(of: particle).stream(1)
            #expect(grain.index == particle)
            #expect(grain.draws == Tests.population.draws(of: particle))
            #expect(grain.radius == Self.style.radius(sort: look[0], size: look[1]))
            #expect(grain.radius >= 0.5 && grain.radius < 3.1)
            #expect(grain.brightness >= 0.45 && grain.brightness < 1)
            #expect(abs(grain.tone) <= 0.25)
            #expect(grain.hue >= 0 && grain.hue < 1000)
        }
    }

    @Test
    func `A large grain takes the large radius, a small one the square of its size`() {
        #expect(Self.style.radius(sort: 0.01, size: 0.5) == 1.6 + 1.5 * 0.5)
        #expect(Self.style.radius(sort: 0.5, size: 0.5) == 0.5 + 1.0 * 0.25)
    }
}

extension `Particle Tests`.`A formation walks grains from form to form` {
    @Test
    func `A walk draws behind its grains what each of its casts draws there`() {
        struct Lit: Particle.Form {
            let radius: Double

            func cast(_ grains: [Int], in setting: Double) -> Formation.Cast {
                Formation.Cast(
                    order: { _ in 0 },
                    behind: { _ in [.fill(.circle(center: Tests.at(0, 0), radius: radius), .solid(.white))] },
                    pose: { _ in Formation.Pose { _ in .dark(at: Tests.at(0, 0)) } }
                )
            }
        }
        let walk = Formation.Walk(Formation([.init(Lit(radius: 1)), .init(Lit(radius: 2))], rate: `Particle Tests`.thirty), [0], in: 1)
        let circles = [1.0, 2].map { Picture.Element.fill(.circle(center: Tests.at(0, 0), radius: $0), .solid(.white)) }
        #expect(walk.behind(walk.clock(Tests.seconds(0))).elements == circles)
    }

    @Test
    func `A grain the walk does not hold has no dot, and poses past its steps change nothing`() {
        let clock = Self.walk.clock(Tests.seconds(2000))
        let poses = Self.walk.poses(clock)
        for grain in [5, Ordinal(UInt.max)] as [Ordinal] { #expect(Self.walk.dot(grain, poses, clock) == nil) }
        #expect(Self.walk.dot(4, poses, clock) != nil)
        #expect(Self.walk.dot(2, poses + poses, clock) == Self.walk.dot(2, poses, clock))
        #expect(Self.walk.dot(2, Array(poses.prefix(1)), clock)?.mote.position == Tests.at(20, 0))
    }

    @Test
    func `On its way to a solid form a grain moves through space as the form's view sees it, and to a sharp one it is sharp`() throws {
        let view = Particle.View(camera: try Tests.camera(), viewport: Tests.rectangle(0, 0, 1920, 1080))
        struct Solid: Particle.Form {
            let place: Point<3, Double>
            let view: Particle.View

            func cast(_ grains: [Int], in setting: Double) -> Formation.Cast {
                Formation.Cast(
                    order: { _ in 0 },
                    pose: { _ in
                        Formation.Pose(view: view) { _ in
                            let at = view.sight(of: place)?.position ?? Tests.at(0, 0)
                            return Particle.Dot(x: at[0], y: at[1], radius: 1, color: .white, strength: 1, place: place)
                        }
                    }
                )
            }
        }
        let (start, end) = (Point<3, Double>(x: -1, y: 0, z: 0), Point<3, Double>(x: 1, y: 0.5, z: 5))
        func dot(to end: Point<3, Double>, solid: Bool, at thousandths: Int = 1250) -> Particle.Dot? {
            let formation = Formation(
                [
                    Formation.Step(Solid(place: start, view: view)),
                    Formation.Step(Solid(place: end, view: view), by: { _ in Self.passage }, sharp: true, solid: solid),
                ],
                rate: `Particle Tests`.thirty
            )
            let walk = Formation.Walk(formation, [0], in: 1)
            let clock = walk.clock(Tests.seconds(thousandths))
            return walk.dot(0, walk.poses(clock), clock)
        }
        let share = Self.passage.share(of: 0, after: 1.25)
        #expect(share > 0 && share < 1)
        let solid = try #require(dot(to: end, solid: true))
        #expect(solid.sharp)
        #expect(dot(to: end, solid: true, at: 1500)?.sharp == false)
        #expect(solid.mote.position == view.sight(of: Self.passage.place(from: start, to: end, share: share))?.position)
        #expect(dot(to: end, solid: false)?.mote.position != solid.mote.position)
        let behind = try #require(dot(to: Point(x: 0, y: 0, z: 1000), solid: true))
        #expect(behind.mote.position == Tests.at(0, 0) && behind.mote.strength == 1)
    }
}
