
import SwiftUI

struct AppTheme {

    // MARK: - Main Colours

    static let darkBlue = Color(
        red: 20.0 / 255.0,
        green: 43.0 / 255.0,
        blue: 74.0 / 255.0
    )

    static let orange = Color(
        red: 242.0 / 255.0,
        green: 140.0 / 255.0,
        blue: 40.0 / 255.0
    )

    // MARK: - Background Colours

    static let background = Color(
        red: 243.0 / 255.0,
        green: 246.0 / 255.0,
        blue: 250.0 / 255.0
    )

    static let cardBackground = Color.white

    static let lightBlue = Color(
        red: 220.0 / 255.0,
        green: 229.0 / 255.0,
        blue: 239.0 / 255.0
    )

    // MARK: - Text Colours

    static let primaryText = Color(
        red: 36.0 / 255.0,
        green: 54.0 / 255.0,
        blue: 75.0 / 255.0
    )

    static let secondaryText = Color(
        red: 105.0 / 255.0,
        green: 119.0 / 255.0,
        blue: 137.0 / 255.0
    )

    // MARK: - Status Colours

    static let success = Color(
        red: 39.0 / 255.0,
        green: 145.0 / 255.0,
        blue: 95.0 / 255.0
    )

    static let danger = Color(
        red: 205.0 / 255.0,
        green: 65.0 / 255.0,
        blue: 65.0 / 255.0
    )

    static let warning = orange

    // MARK: - Compatibility Names

    // These keep existing screens working
    static let black = darkBlue
    static let gold = orange

    // MARK: - Common UI Settings

    static let cornerRadius: CGFloat = 16
}
