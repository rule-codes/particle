public import Picture

extension Picture {
    public init(_ glint: Particles.Glint, at moment: Particles.Glint.Moment) {
        guard let band = glint.band(at: moment) else {
            self = .empty
            return
        }
        let lit: Picture = [.fill(glint.shape, .linear(band))]
        self = [.layer(Picture.Layer(glint.style.glow.map { $0.applied(to: lit) } ?? lit, operator: .lighter))]
    }
}
