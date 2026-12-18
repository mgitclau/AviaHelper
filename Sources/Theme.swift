import SwiftUI

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB, red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}

/// Warm honey palette.
enum Theme {
    static let cream = Color(hex: 0xFFF1D2)
    static let paper = Color(hex: 0xFFFAEC)
    static let ink = Color(hex: 0x5A3A1E)
    static let soft = Color(hex: 0x8A6A4A)
    static let red = Color(hex: 0xC8372D)
    static let yellow = Color(hex: 0xF2B23A)
    static let blue = Color(hex: 0x8DB6D6)
    static let green = Color(hex: 0x8AAE5C)
    static let pink = Color(hex: 0xF2B8A8)
    static let tintGreen = Color(hex: 0xEAF1D8)
    static let tintBlue = Color(hex: 0xE4EEF6)
    static let tintYellow = Color(hex: 0xFDE9B8)
    static let tintRed = Color(hex: 0xF6D6CC)
    static let warn = Color(hex: 0xFDE3B0)
    static let ok = Color(hex: 0xEEF3DC)
    static let pot = Color(hex: 0xE9A23B)
    static let potRim = Color(hex: 0xC97F2A)
    static let honey = Color(hex: 0xF7C95A)
}
