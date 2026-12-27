import ISO_14496_22_Test_Support
import Numeric
import Particle
import Testing

extension `Particle Tests` {
    @Suite
    struct `Homes lie on their shapes` {}
}

extension `Particle Tests`.`Homes lie on their shapes` {
    typealias Tests = `Particle Tests`

    static func homes(_ shape: some Particle.Shape) -> [Particle.Home] {
        Tests.population.particles.map { shape.home(Tests.population.draws(of: $0)) }
    }

    @Test
    func `A spiral's homes lie between its radii, within its thickness, near an arm unless they stray`() {
        let spiral = Particle.Spiral(arms: 3, inner: 0.5, reach: 4, concentration: 1.5, winding: Angle.Radian.Value(3), width: 0.2, stray: 0, thickness: 0.4)
        for home in Self.homes(spiral) {
            let distance = (home.place.x * home.place.x + home.place.y * home.place.y).squareRoot()
            #expect(distance >= 0.5 - 1e-9 && distance <= 4 + 1e-9)
            #expect(abs(home.place.z) <= 0.2 + 1e-12)
            let arm = (Double.atan2(home.place.y, home.place.x) - spiral.turn(at: distance)) / (2 * Double.pi / 3)
            let aside = abs(arm - arm.rounded()) * (2 * Double.pi / 3) * distance
            #expect(aside <= 0.2 + 1e-9)
            #expect(home.normal == Vector(x: 0, y: 0, z: 1))
        }
    }

    @Test
    func `A disc's homes lie in its plane within its radius, a box's within its extent`() {
        let center = Point<3, Double>(x: 1, y: -2, z: 3)
        for home in Self.homes(Particle.Disc(center: center, radius: 2)) {
            #expect(home.place.z == 3)
            #expect(Tests.distance(home.place, center) <= 2 + 1e-12)
        }
        for home in Self.homes(Particle.Box(center: center, size: Vector(x: 2, y: 4, z: 6))) {
            #expect(abs(home.place.x - 1) <= 1 && abs(home.place.y + 2) <= 2 && abs(home.place.z - 3) <= 3)
            #expect(home.normal == nil)
        }
    }

    @Test
    func `A mesh's homes lie on its faces, each with a unit normal`() throws {
        let mesh = Mesh<Point<3, Double>>.box(lower: Point(x: -1, y: -1, z: -1), upper: Point(x: 1, y: 1, z: 1))
        let surface = try #require(Particle.Surface(mesh))
        for home in Self.homes(surface) {
            let (x, y, z) = (abs(home.place.x), abs(home.place.y), abs(home.place.z))
            #expect(abs(max(x, y, z) - 1) < 1e-9)
            let normal = try #require(home.normal)
            #expect(abs(Tests.length(normal.x, normal.y, normal.z) - 1) < 1e-9)
        }
    }

    @Test
    func `A trace's homes lie on its line`() throws {
        let corners: [Picture.Plane.Point<2>] = [Tests.at(0, 0), Tests.at(4, 0), Tests.at(4, 2)]
        let sides = zip(corners, corners.dropFirst()).map { Picture.Plane.Path.Segment.line(.init(start: $0, end: $1)) }
        let path = Picture.Plane.Path(subpaths: [.init(start: corners[0], segments: sides, isClosed: false)])
        let trace = try #require(Particle.Trace(path, tolerance: 0.01))
        #expect(abs(trace.length - 6) < 1e-12)
        let homes = Self.homes(trace)
        for home in homes {
            let (x, y) = (home.place.x, home.place.y)
            let onBottom = abs(y - 1) < 1e-9 && x >= -2 - 1e-9 && x <= 2 + 1e-9
            let onSide = abs(x - 2) < 1e-9 && y >= -1 - 1e-9 && y <= 1 + 1e-9
            #expect(onBottom || onSide)
            #expect(home.place.z == 0)
        }
        let share = Double(homes.filter { abs($0.place.y - 1) < 1e-9 }.count) / Double(homes.count)
        #expect(abs(share - 2.0 / 3.0) < 0.04)
    }

    @Test
    func `A line through a text runs through its filled letters in order`() throws {
        let font = ISO.`14496`.`22`.FontFile(
            sketches: [.init(advance: 500, contours: []), .init(advance: 500, contours: [[(0, 0), (400, 0), (400, 700), (0, 700)]])],
            mapping: [0x41: 1]
        )
        let text = try Typesetting.Text("AA", font: font, size: 100)
        let line = try #require(Particle.Trace(filling: text, at: Tests.at(10, 200), spacing: 3, column: 4, gap: 8, seed: Threefry.Key(1, 2)))
        #expect(line.length > 1000)
        let (start, end) = (line.place(along: 0), line.place(along: line.length * 0.999))
        #expect(start.x >= 10 && start.x < 15 && end.x > 95 && end.x <= 100)
        for share in stride(from: 0.0, to: 1, by: 0.01) {
            #expect((130...200).contains(line.place(along: share * line.length).y))
        }
    }

    @Test
    func `A text's homes lie inside its letters`() throws {
        let font = ISO.`14496`.`22`.FontFile(
            sketches: [
                .init(advance: 500, contours: [[(0, 0), (400, 0), (400, 700), (0, 700)]]),
                .init(advance: 600, contours: [[(0, 0), (500, 0), (250, 700)]]),
                .init(advance: 600, contours: [[(0, 700), (250, 0), (500, 700)]]),
            ],
            mapping: [0x41: 1, 0x56: 2]
        )
        let text = try Typesetting.Text("AV", font: font, size: 100)
        let points = try #require(Particle.Points(text, spacing: 3))
        let lattice = text.glyphs.flatMap { Picture.Plane.Path($0.path).lattice(spacing: 3, rule: .nonzero) }
        let xs = lattice.map { $0[0] }
        let ys = lattice.map { $0[1] }
        let middle = ((xs.min()! + xs.max()!) / 2, (ys.min()! + ys.max()!) / 2)
        for home in Self.homes(points) {
            let point = Tests.at(home.place.x + middle.0, middle.1 - home.place.y)
            #expect(Picture.Plane.Path(text.path).contains(point, rule: .nonzero))
            #expect(home.normal == Vector(x: 0, y: 0, z: 1))
        }
        #expect(Particle.Points([]) == nil)
    }
}

extension `Particle Tests`.`Homes lie on their shapes` {
    @Test
    func `A spiral of no concentration has every home at its reach, and one that ends where it starts winds nowhere`() {
        var spiral = Particle.Spiral(arms: 0, inner: 0.5, reach: 4, concentration: 0, winding: Angle.Radian.Value(3), width: 0.2)
        for home in Self.homes(spiral) { #expect(abs(Tests.length(home.place.x, home.place.y, 0) - 4) < 1e-12) }
        spiral.reach = 0.5
        #expect(spiral.share(at: 2) == 0 && spiral.turn(at: 2) == 0)
    }

    @Test
    func `A mesh without area has no surface, and one whose faces cancel has no normal`() throws {
        let corners = [Point<3, Double>(x: 0, y: 0, z: 0), Point(x: 1, y: 0, z: 0), Point(x: 0, y: 1, z: 0)]
        let line = try Mesh(vertices: [corners[0], corners[1], Point(x: 2, y: 0, z: 0)], faces: [Polygon(0, 1, 2)])
        #expect(Particle.Surface(line) == nil)
        let sheet = try Mesh(vertices: corners, faces: [Polygon(0, 1, 2), Polygon(0, 2, 1)])
        let surface = try #require(Particle.Surface(sheet))
        for home in Self.homes(surface).prefix(20) { #expect(home.normal == nil) }
    }

    @Test
    func `A seed scatters a text's homes within the cells they had without one`() throws {
        let font = ISO.`14496`.`22`.FontFile(sketches: [.init(advance: 500, contours: []), .init(advance: 500, contours: [[(0, 0), (400, 0), (400, 700), (0, 700)]])], mapping: [0x41: 1])
        let text = try Typesetting.Text("A", font: font, size: 100)
        let even = try #require(Particle.Points(text, spacing: 3))
        let scattered = try #require(Particle.Points(text, spacing: 3, seed: Threefry.Key(1, 2)))
        #expect(scattered == Particle.Points(text, spacing: 3, seed: Threefry.Key(1, 2)))
        #expect(scattered != even)
        #expect(Set(scattered.places.map(\.x)).count > Set(even.places.map(\.x)).count)
    }

    @Test
    func `A shape of one place or many gives each its share`() throws {
        let places = (0..<4).map { Point<3, Double>(x: Double($0), y: 0, z: 0) }
        let points = try #require(Particle.Points(places))
        let homes = Self.homes(points)
        for place in places { #expect(abs(homes.count { $0.place == place } - 500) < 100) }
    }

    @Test
    func `A spiral's arms divide the turn, and its homes fill its thickness on both sides`() {
        let spiral = Particle.Spiral(arms: 4, inner: 0, reach: 4, winding: Angle.Radian.Value(3), width: 0.2, thickness: 2)
        #expect(spiral.direction(of: 1) == Double.pi / 2)
        let heights = Self.homes(spiral).map(\.place.z)
        #expect(heights.contains { $0 > 0.5 } && heights.contains { $0 < -0.5 })
    }
}
