import UIKit

enum Theme {
    static let navy = UIColor(red: 0.09, green: 0.16, blue: 0.43, alpha: 1)
    static let blue = UIColor(red: 0.15, green: 0.27, blue: 0.63, alpha: 1)
    static let ink = UIColor(red: 0.10, green: 0.14, blue: 0.28, alpha: 1)
    static let muted = UIColor(red: 0.43, green: 0.47, blue: 0.57, alpha: 1)
    static let canvas = UIColor(red: 0.98, green: 0.975, blue: 0.96, alpha: 1)
    static let tile = UIColor(red: 0.93, green: 0.945, blue: 0.97, alpha: 1)
    static let gold = UIColor(red: 0.97, green: 0.72, blue: 0.28, alpha: 1)
    static func card(_ view: UIView, radius: CGFloat = 18) {
        view.layer.cornerRadius = radius; view.layer.masksToBounds = true
    }
}
