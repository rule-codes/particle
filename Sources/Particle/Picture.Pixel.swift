import Picture

extension Picture.Pixel {
    init(_ lanes: SIMD4<Float>) {
        self.init(color: .init(red: lanes.x, green: lanes.y, blue: lanes.z), alpha: lanes.w)
    }

    var lanes: SIMD4<Float> {
        get { SIMD4<Float>(color.red, color.green, color.blue, alpha) }
        set { self = Self(newValue) }
    }
}
