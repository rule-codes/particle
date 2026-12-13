public import Picture

extension Rational {
    @usableFromInline
    var seconds: Double { approximation(as: Double.self) }
}
