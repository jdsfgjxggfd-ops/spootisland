import ActivityKit
import SwiftUI
import UIKit

@main
struct IslandSpoofApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

struct IslandPreset: Identifiable {
    let id = UUID()
    let name: String
    let title: String
    let subtitle: String
    let compactTrailing: String
    let iconName: String
    let tint: IslandTint
    let useLiveTimer: Bool
    let showProgress: Bool
    let progress: Double
}

@MainActor
final class IslandController: ObservableObject {
    @Published var title: String = "Cuộc gọi đến"
    @Published var subtitle: String = "Không xác định"
    @Published var compactTrailing: String = "LIVE"
    @Published var iconName: String = "phone.fill"
    @Published var tint: IslandTint = .green
    @Published var useLiveTimer: Bool = true
    @Published var showProgress: Bool = false
    @Published var progress: Double = 0.65
    @Published var isActive: Bool = false
    @Published var statusNote: String = "Chưa kích hoạt"

    private var currentActivity: Activity<IslandAttributes>?

    let presets: [IslandPreset] = [
        IslandPreset(
            name: "Cuộc gọi",
            title: "Đang gọi",
            subtitle: "Di động • HD",
            compactTrailing: "",
            iconName: "phone.fill",
            tint: .green,
            useLiveTimer: true,
            showProgress: false,
            progress: 0
        ),
        IslandPreset(
            name: "Ghi âm",
            title: "Đang ghi âm",
            subtitle: "Âm thanh hệ thống",
            compactTrailing: "REC",
            iconName: "waveform",
            tint: .red,
            useLiveTimer: true,
            showProgress: false,
            progress: 0
        ),
        IslandPreset(
            name: "Tải xuống",
            title: "AirDrop",
            subtitle: "Đang nhận tệp...",
            compactTrailing: "72%",
            iconName: "arrow.down.circle.fill",
            tint: .blue,
            useLiveTimer: false,
            showProgress: true,
            progress: 0.72
        ),
        IslandPreset(
            name: "Sạc nhanh",
            title: "Đang sạc",
            subtitle: "Tối ưu hóa pin",
            compactTrailing: "98%",
            iconName: "bolt.fill",
            tint: .green,
            useLiveTimer: false,
            showProgress: true,
            progress: 0.98
        ),
        IslandPreset(
            name: "Chỉ đường",
            title: "Rẽ phải 200m",
            subtitle: "Apple Park Way",
            compactTrailing: "200m",
            iconName: "arrow.turn.up.right",
            tint: .mono,
            useLiveTimer: false,
            showProgress: false,
            progress: 0
        ),
        IslandPreset(
            name: "Phát nhạc",
            title: "Midnight City",
            subtitle: "M83 • Lossless",
            compactTrailing: "3:14",
            iconName: "music.note",
            tint: .purple,
            useLiveTimer: false,
            showProgress: true,
            progress: 0.45
        )
    ]

    let quickIcons = [
        "phone.fill", "waveform", "bolt.fill", "arrow.down.circle.fill",
        "location.fill", "music.note", "lock.shield.fill", "wifi",
        "airplane", "eye.fill", "gamecontroller.fill", "sparkles"
    ]

    init() {
        if let existing = Activity<IslandAttributes>.activities.first {
            currentActivity = existing
            isActive = true
            let s = existing.content.state
            title = s.title
            subtitle = s.subtitle
            compactTrailing = s.compactTrailing
            iconName = s.iconName
            tint = s.tint
            useLiveTimer = s.useLiveTimer
            showProgress = s.showProgress
            progress = s.progress
            statusNote = "Đang chạy trên Dynamic Island"
        }
    }

    func applyPreset(_ preset: IslandPreset) {
        title = preset.title
        subtitle = preset.subtitle
        compactTrailing = preset.compactTrailing
        iconName = preset.iconName
        tint = preset.tint
        useLiveTimer = preset.useLiveTimer
        showProgress = preset.showProgress
        progress = preset.progress
        if isActive {
            Task { await update() }
        }
    }

    func startOrUpdate() {
        Task {
            if isActive {
                await update()
            } else {
                await start()
            }
        }
    }

    func start() async {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            statusNote = "Hãy bật Live Activities trong Cài đặt iOS"
            return
        }

        await stopAll()

        let attributes = IslandAttributes(sessionTag: UUID().uuidString)
        let state = buildState()
        let content = ActivityContent(state: state, staleDate: nil)

        do {
            currentActivity = try Activity<IslandAttributes>.request(
                attributes: attributes,
                content: content,
                pushType: nil
            )
            isActive = true
            statusNote = "Đã bật trên Dynamic Island"
        } catch {
            isActive = false
            statusNote = "Lỗi: \(error.localizedDescription)"
        }
    }

    func update() async {
        guard let activity = currentActivity ?? Activity<IslandAttributes>.activities.first else {
            await start()
            return
        }
        let content = ActivityContent(state: buildState(), staleDate: nil)
        await activity.update(content)
        statusNote = "Đã cập nhật tức thì"
    }

    func stopAll() async {
        for activity in Activity<IslandAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
        currentActivity = nil
        isActive = false
        statusNote = "Đã tắt Dynamic Island"
    }

    private func buildState() -> IslandAttributes.ContentState {
        let trailing = showProgress && !useLiveTimer && compactTrailing.isEmpty
            ? "\(Int(progress * 100))%"
            : compactTrailing

        return IslandAttributes.ContentState(
            title: title.isEmpty ? "Trạng thái" : title,
            subtitle: subtitle,
            compactTrailing: trailing,
            iconName: iconName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "sparkles" : iconName,
            tint: tint,
            useLiveTimer: useLiveTimer,
            timerStartDate: Date(),
            showProgress: showProgress,
            progress: progress
        )
    }
}

struct ContentView: View {
    @StateObject private var controller = IslandController()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    headerSection
                    pillPreviewCard
                    actionButtons
                    presetGridSection
                    editorSection
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 36)
            }
        }
    }

    private var headerSection: some View {
        HStack {
            Text("ISLANDSPOOF")
                .font(.system(size: 15, weight: .bold, design: .monospaced))
                .tracking(2)
                .foregroundColor(.white)

            Spacer()

            Text(controller.isActive ? "ACTIVE" : "IDLE")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(controller.isActive ? .black : .gray)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(controller.isActive ? Color.white : Color(white: 0.09))
                .cornerRadius(8)
        }
    }

    private var pillPreviewCard: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: controller.iconName)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(controller.tint.color)

                Spacer()

                Text(controller.useLiveTimer ? "00:12" : (controller.compactTrailing.isEmpty ? controller.title : controller.compactTrailing))
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundColor(controller.tint.color)
                    .lineLimit(1)
            }
            .padding(.horizontal, 16)
            .frame(width: 210, height: 36)
            .background(Color(white: 0.04))
            .overlay(Capsule().stroke(controller.tint.color.opacity(0.35), lineWidth: 1))
            .clipShape(Capsule())

            Text(controller.statusNote)
                .font(.system(size: 12))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(Color(white: 0.07))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(white: 0.16), lineWidth: 1))
        .cornerRadius(16)
    }

    private var actionButtons: some View {
        HStack(spacing: 10) {
            Button {
                haptic(.medium)
                controller.startOrUpdate()
            } label: {
                Text(controller.isActive ? "CẬP NHẬT TỨC THÌ" : "BẬT DYNAMIC ISLAND")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.white)
                    .cornerRadius(12)
            }

            if controller.isActive {
                Button {
                    haptic(.light)
                    Task { await controller.stopAll() }
                } label: {
                    Text("TẮT")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 14)
                        .background(Color(white: 0.12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(white: 0.22), lineWidth: 1))
                        .cornerRadius(12)
                }
            }
        }
    }

    private var presetGridSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("MẪU NHANH")
                .font(.system(size: 11, weight: .semibold))
                .tracking(1.2)
                .foregroundColor(.gray)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(controller.presets) { preset in
                    Button {
                        haptic(.light)
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                            controller.applyPreset(preset)
                        }
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: preset.iconName)
                                .font(.system(size: 17))
                                .foregroundColor(preset.tint.color)
                            Text(preset.name)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.white)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color(white: 0.07))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(white: 0.16), lineWidth: 1))
                        .cornerRadius(12)
                    }
                }
            }
        }
    }

    private var editorSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("TÙY CHỈNH NỘI DUNG")
                .font(.system(size: 11, weight: .semibold))
                .tracking(1.2)
                .foregroundColor(.gray)

            VStack(spacing: 10) {
                minimalTextField("Tiêu đề (khi mở rộng)", text: $controller.title)
                minimalTextField("Phụ đề", text: $controller.subtitle)
                minimalTextField("Chữ góc phải khi thu gọn (vd: 100%, LIVE)", text: $controller.compactTrailing)
                minimalTextField("Tên SF Symbol (vd: bolt.fill, eye.fill)", text: $controller.iconName)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(controller.quickIcons, id: \.self) { symbol in
                        let selected = controller.iconName == symbol
                        Button {
                            haptic(.light)
                            controller.iconName = symbol
                        } label: {
                            Image(systemName: symbol)
                                .font(.system(size: 15))
                                .foregroundColor(selected ? .black : .white)
                                .frame(width: 38, height: 38)
                                .background(selected ? Color.white : Color(white: 0.09))
                                .cornerRadius(10)
                        }
                    }
                }
            }

            HStack(spacing: 8) {
                ForEach(IslandTint.allCases) { item in
                    let selected = controller.tint == item
                    Button {
                        haptic(.light)
                        controller.tint = item
                    } label: {
                        Circle()
                            .fill(item.color)
                            .frame(width: 24, height: 24)
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: selected ? 2.5 : 0)
                                    .padding(-3)
                            )
                    }
                }
                Spacer()
            }
            .padding(.vertical, 4)

            Toggle("Đếm giờ chạy thật (Live Timer)", isOn: $controller.useLiveTimer)
                .tint(.white)
                .font(.system(size: 14))

            Toggle("Hiện thanh tiến trình (Progress Bar)", isOn: $controller.showProgress)
                .tint(.white)
                .font(.system(size: 14))

            if controller.showProgress {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Tiến trình: \(Int(controller.progress * 100))%")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(.gray)
                    Slider(value: $controller.progress, in: 0...1)
                        .tint(controller.tint.color)
                }
            }
        }
        .padding(16)
        .background(Color(white: 0.07))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(white: 0.16), lineWidth: 1))
        .cornerRadius(16)
    }

    private func minimalTextField(_ placeholder: String, text: Binding<String>) -> some View {
        TextField(placeholder, text: text)
            .font(.system(size: 14))
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
            .background(Color(white: 0.04))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(white: 0.16), lineWidth: 1))
            .cornerRadius(10)
    }

    private func haptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }
}
