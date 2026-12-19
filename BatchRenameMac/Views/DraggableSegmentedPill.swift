import SwiftUI

/// A macOS 27-style pill segmented control that supports both tap-to-select
/// and smooth drag-to-slide mode switching with spring snapping.
struct DraggableSegmentedPill<Option: Identifiable & Equatable>: View {
    let options: [Option]
    @Binding var selection: Option
    let label: (Option) -> String
    var font: Font = .callout
    var segmentWidth: CGFloat = 84
    var verticalPadding: CGFloat = 5

    @State private var isDragging = false
    @State private var dragOffsetX: CGFloat? = nil

    private var selectedIndex: Int {
        options.firstIndex(of: selection) ?? 0
    }

    private var totalWidth: CGFloat {
        segmentWidth * CGFloat(options.count)
    }

    private var currentIndicatorX: CGFloat {
        if let dragX = dragOffsetX {
            let maxX = segmentWidth * CGFloat(max(0, options.count - 1))
            return min(max(0, dragX), maxX)
        }
        return CGFloat(selectedIndex) * segmentWidth
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(options.enumerated()), id: \.element.id) { index, option in
                let active = isHighlighted(index: index)
                Text(label(option))
                    .font(font.weight(active ? .semibold : .regular))
                    .foregroundStyle(active ? Color.white : Color.secondary)
                    .frame(width: segmentWidth)
                    .padding(.vertical, verticalPadding)
                    .contentShape(Rectangle())
            }
        }
        .background(alignment: .leading) {
            Capsule()
                .fill(Color.accentColor)
                .shadow(color: Color.accentColor.opacity(isDragging ? 0.35 : 0.15), radius: isDragging ? 6 : 2, y: 1)
                .frame(width: segmentWidth)
                .scaleEffect(isDragging ? 1.04 : 1.0)
                .offset(x: currentIndicatorX)
                .animation(.interactiveSpring(response: 0.26, dampingFraction: 0.78), value: selectedIndex)
                .animation(.easeOut(duration: 0.12), value: isDragging)
        }
        .frame(width: totalWidth)
        .padding(3)
        .background(Capsule().fill(Color(nsColor: .textBackgroundColor)))
        .overlay(Capsule().strokeBorder(Color(nsColor: .separatorColor), lineWidth: 0.8))
        .contentShape(Capsule())
        .gesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .local)
                .onChanged { value in
                    // Adjust x for outer 3pt padding and center capsule under cursor
                    let localX = value.location.x - 3
                    let targetIdx = clampedIndex(for: localX)

                    if abs(value.translation.width) > 3 {
                        isDragging = true
                        dragOffsetX = localX - (segmentWidth / 2)
                        if options[targetIdx] != selection {
                            selection = options[targetIdx]
                        }
                    }
                }
                .onEnded { value in
                    let localX = value.location.x - 3
                    let targetIdx = clampedIndex(for: localX)
                    withAnimation(.interactiveSpring(response: 0.26, dampingFraction: 0.78)) {
                        selection = options[targetIdx]
                        dragOffsetX = nil
                        isDragging = false
                    }
                }
        )
    }

    private func clampedIndex(for x: CGFloat) -> Int {
        guard !options.isEmpty else { return 0 }
        let raw = Int(floor(x / segmentWidth))
        return min(max(0, raw), options.count - 1)
    }

    private func isHighlighted(index: Int) -> Bool {
        if let dragX = dragOffsetX {
            let center = dragX + segmentWidth / 2
            return clampedIndex(for: center) == index
        }
        return index == selectedIndex
    }
}
