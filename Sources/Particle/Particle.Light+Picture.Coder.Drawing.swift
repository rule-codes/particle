public import Picture
public import Picture_Coder

extension Particle.Light: Picture.Coder.Drawing {
    public static var kind: Swift.String { "Particle.Light" }

    public func write(into writer: inout Picture.Coder.Writer) throws(Picture.Coder.Error) {
        writer.rectangle(frame)
        writer.double(scale)
        writer.double(footprint)
        writer.count(Cardinal(additions.count.magnitude))
        for addition in additions {
            switch addition {
            case .mote(let mote):
                writer.tag(0)
                Self.write(mote, into: &writer)

            case .trail(let motes, let persistence):
                writer.tag(1)
                writer.count(Cardinal(motes.count.magnitude))
                for mote in motes { Self.write(mote, into: &writer) }
                writer.double(persistence)

            case .light(let other):
                writer.tag(2)
                try other.write(into: &writer)
            }
        }
    }

    public init(from reader: inout Picture.Coder.Reader) throws(Picture.Coder.Error) {
        let frame = try reader.rectangle()
        let scale = try reader.double()
        self.init(frame: frame, scale: scale, footprint: try reader.double())
        let count = Int(bitPattern: try reader.count())
        for _ in 0..<count.magnitude {
            switch try reader.tag() {
            case 0:
                additions.append(.mote(try Self.mote(from: &reader)))

            case 1:
                let length = Int(bitPattern: try reader.count(least: 56))
                var motes: [Particle.Mote] = []
                motes.reserveCapacity(length)
                for _ in 0..<length.magnitude { motes.append(try Self.mote(from: &reader)) }
                additions.append(.trail(motes, persistence: try reader.double()))

            case 2:
                let other = try Self(from: &reader)
                do throws(Particle.Light.Error) {
                    try add(other)
                } catch {
                    throw .invalid("Particle.Light.Addition")
                }

            case let other:
                throw .unknown(case: other, of: "Particle.Light.Addition")
            }
        }
    }

    static func write(_ mote: Particle.Mote, into writer: inout Picture.Coder.Writer) {
        writer.point(mote.position)
        writer.double(mote.radius)
        writer.color(mote.color)
        writer.double(mote.strength)
        writer.double(mote.blur)
    }

    static func mote(from reader: inout Picture.Coder.Reader) throws(Picture.Coder.Error) -> Particle.Mote {
        let position = try reader.point()
        let radius = try reader.double()
        let color = try reader.color()
        let strength = try reader.double()
        return Particle.Mote(position: position, radius: radius, color: color, strength: strength, blur: try reader.double())
    }
}
