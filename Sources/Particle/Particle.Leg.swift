extension Particle {
    struct Leg {
        let passage: Particle.Passage?
        let orders: [Double]
    }
}

extension Particle.Leg {
    func share(_ place: Int, after seconds: Double) -> Double {
        passage.map { $0.share(of: orders[place], after: seconds) } ?? 1
    }
}
