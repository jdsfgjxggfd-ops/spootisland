import ActivityKit
import SwiftUI

enum IslandTint: String, Codable, Hashable, CaseIterable, Identifiable {
    case mono
    case green
    case red
    case blue
    case orange
    case purple

    var id: String { rawValue }

    var label: String {
        switch self {
        case .mono: return "Trắng"
        case .green: return "Xanh lá"
        case .red: return "Đỏ"
        case .blue: return "Xanh dương"
        case .orange: return "Cam"
        case .purple: return "Tím"
        }
    }

    var color: Color {
        switch self {
        case .mono: return .white
        case .green: return Color(red: 0.20, green: 0.84, blue: 0.45)
        case .red: return Color(red: 1.0, green: 0.27, blue: 0.23)
        case .blue: return Color(red: 0.25, green: 0.62, blue: 1.0)
        case .orange: return Color(red: 1.0, green: 0.62, blue: 0.04)
        case .purple: return Color(red: 0.75, green: 0.35, blue: 0.95)
        }
    }
}

struct IslandAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var title: String
        var subtitle: String
        var compactTrailing: String
        var iconName: String
        var tint: IslandTint
        var useLiveTimer: Bool
        var timerStartDate: Date
        var showProgress: Bool
        var progress: Double
    }

    var sessionTag: String
}
