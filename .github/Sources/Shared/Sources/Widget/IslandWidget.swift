import ActivityKit
import SwiftUI
import WidgetKit

@main
struct IslandSpoofWidgetBundle: WidgetBundle {
    var body: some Widget {
        IslandSpoofLiveActivity()
    }
}

struct IslandSpoofLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: IslandAttributes.self) { context in
            lockScreenBanner(state: context.state)
                .activityBackgroundTint(Color.black.opacity(0.92))
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            let state = context.state
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 8) {
                        Image(systemName: state.iconName)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(state.tint.color)
                            .frame(width: 30, height: 30)
                            .background(state.tint.color.opacity(0.16))
                            .clipShape(Circle())

                        VStack(alignment: .leading, spacing: 2) {
                            Text(state.title)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                                .lineLimit(1)
                            if !state.subtitle.isEmpty {
                                Text(state.subtitle)
                                    .font(.system(size: 11))
                                    .foregroundColor(.gray)
                                    .lineLimit(1)
                            }
                        }
                    }
                    .padding(.leading, 4)
                }

                DynamicIslandExpandedRegion(.trailing) {
                    Group {
                        if state.useLiveTimer {
                            Text(state.timerStartDate, style: .timer)
                                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                .monospacedDigit()
                                .foregroundColor(state.tint.color)
                                .multilineTextAlignment(.trailing)
                                .frame(maxWidth: 68, alignment: .trailing)
                        } else if !state.compactTrailing.isEmpty {
                            Text(state.compactTrailing)
                                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                .foregroundColor(state.tint.color)
                                .lineLimit(1)
                        }
                    }
                    .padding(.trailing, 4)
                }

                DynamicIslandExpandedRegion(.bottom) {
                    if state.showProgress {
                        VStack(spacing: 6) {
                            ProgressView(value: min(max(state.progress, 0), 1))
                                .tint(state.tint.color)
                            HStack {
                                Text(state.subtitle.isEmpty ? "Đang xử lý" : state.subtitle)
                                    .font(.system(size: 11))
                                    .foregroundColor(.gray)
                                    .lineLimit(1)
                                Spacer()
                                Text("\(Int(state.progress * 100))%")
                                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                    .foregroundColor(.white)
                            }
                        }
                        .padding(.horizontal, 6)
                        .padding(.top, 4)
                    }
                }
            } compactLeading: {
                Image(systemName: state.iconName)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(state.tint.color)
                    .padding(.leading, 2)
            } compactTrailing: {
                if state.useLiveTimer {
                    Text(state.timerStartDate, style: .timer)
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .monospacedDigit()
                        .foregroundColor(state.tint.color)
                        .frame(maxWidth: 46, alignment: .trailing)
                } else {
                    Text(state.compactTrailing.isEmpty ? state.title : state.compactTrailing)
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .foregroundColor(state.tint.color)
                        .lineLimit(1)
                        .frame(maxWidth: 56, alignment: .trailing)
                }
            } minimal: {
                Image(systemName: state.iconName)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(state.tint.color)
            }
            .keylineTint(state.tint.color.opacity(0.45))
        }
    }

    private func lockScreenBanner(state: IslandAttributes.ContentState) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: state.iconName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(state.tint.color)
                    .frame(width: 34, height: 34)
                    .background(state.tint.color.opacity(0.16))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(state.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    if !state.subtitle.isEmpty {
                        Text(state.subtitle)
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                            .lineLimit(1)
                    }
                }

                Spacer()

                if state.useLiveTimer {
                    Text(state.timerStartDate, style: .timer)
                        .font(.system(size: 14, weight: .semibold, design: .monospaced))
                        .monospacedDigit()
                        .foregroundColor(state.tint.color)
                        .frame(maxWidth: 68, alignment: .trailing)
                } else if !state.compactTrailing.isEmpty {
                    Text(state.compactTrailing)
                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                        .foregroundColor(state.tint.color)
                }
            }

            if state.showProgress {
                ProgressView(value: min(max(state.progress, 0), 1))
                    .tint(state.tint.color)
            }
        }
        .padding(14)
    }
}
