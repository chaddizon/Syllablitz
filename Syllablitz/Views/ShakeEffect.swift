import SwiftUI

/// Small horizontal shake, triggered by incrementing `animatableData`
/// (typically an Int counter cast to CGFloat) and animating that change
/// with a short linear animation.
struct ShakeEffect: GeometryEffect {
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        let translation = 8 * sin(animatableData * .pi * 6)
        return ProjectionTransform(CGAffineTransform(translationX: translation, y: 0))
    }
}
