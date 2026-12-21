import SwiftUI

/// 28 pt canvas. The index finger touches the target at (3, 3).
public struct HandShape: Shape {
    public init() {}
    public func path(in rect: CGRect) -> Path {
        let k = rect.width / 28
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * k, y: rect.minY + y * k)
        }
        var hand = Path()
        hand.move(to: p(3, 3))
        hand.addQuadCurve(to: p(6.4, 3), control: p(4.7, 1.3))
        hand.addLine(to: p(13, 9.6))
        hand.addQuadCurve(to: p(13.8, 8.8), control: p(13.8, 9.6))
        hand.addLine(to: p(11, 6))
        hand.addCurve(to: p(13.6, 4), control1: p(9, 4.5), control2: p(11.8, 2.3))
        hand.addLine(to: p(16.8, 7.2))
        hand.addQuadCurve(to: p(17.6, 6.4), control: p(17.6, 7.2))
        hand.addLine(to: p(15, 3.8))
        hand.addCurve(to: p(17.8, 2.9), control1: p(14, 2.4), control2: p(16.3, 1.4))
        hand.addLine(to: p(20.2, 5.3))
        hand.addQuadCurve(to: p(21, 4.5), control: p(21, 5.3))
        hand.addLine(to: p(19.9, 3.4))
        hand.addCurve(to: p(22.6, 3.9), control1: p(19.7, 2.5), control2: p(21.4, 2.7))
        hand.addCurve(to: p(23, 22.4), control1: p(28, 10.1), control2: p(28, 17.4))
        hand.addQuadCurve(to: p(11, 24.6), control: p(18, 27.5))
        hand.addLine(to: p(5, 21.6))
        hand.addCurve(to: p(7.4, 17), control1: p(1.9, 20), control2: p(4, 15.3))
        hand.addLine(to: p(10.5, 18.5))
        hand.addQuadCurve(to: p(12, 15.5), control: p(15, 20))
        hand.addLine(to: p(3, 6.5))
        hand.addQuadCurve(to: p(3, 3), control: p(1.25, 4.75))
        hand.closeSubpath()
        return hand
    }
}
