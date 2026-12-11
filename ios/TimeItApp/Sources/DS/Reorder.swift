import SwiftUI
import UIKit

// Non-lazy reorderable column, same behavior as the Compose `ReorderColumn`:
// drag starts only from the item's handle, the order is previewed while
// dragging and committed once on drop, and a drag near the top or bottom edge
// scrolls the page.

/// Page auto-scroll while an item is dragged near an edge.
final class AutoScrollHost: ObservableObject {
    /// Finger position in window coordinates, or nil when nothing is dragged.
    var pointerY: CGFloat?
    /// Called with how far the page actually scrolled, so the dragged item keeps up.
    var compensate: ((CGFloat) -> Void)?
    weak var scrollView: UIScrollView?
    private var timer: Timer?

    func start() {
        guard timer == nil else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in self?.tick() }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        guard let sv = scrollView, let y = pointerY else { return }
        let rect = sv.convert(sv.bounds, to: nil)
        let edge: CGFloat = 72
        let step: CGFloat = 18
        let topBound = rect.minY + edge
        let bottomBound = rect.maxY - edge
        let delta: CGFloat
        if y < topBound {
            delta = -step * Swift.min(Swift.max((topBound - y) / edge, 0), 1)
        } else if y > bottomBound {
            delta = step * Swift.min(Swift.max((y - bottomBound) / edge, 0), 1)
        } else {
            return
        }
        let minY = -sv.adjustedContentInset.top
        let maxY = Swift.max(minY, sv.contentSize.height - sv.bounds.height + sv.adjustedContentInset.bottom)
        let before = sv.contentOffset.y
        let next = Swift.min(Swift.max(before + delta, minY), maxY)
        guard next != before else { return }
        sv.setContentOffset(CGPoint(x: sv.contentOffset.x, y: next), animated: false)
        compensate?(next - before)
    }
}

private struct AutoScrollKey: EnvironmentKey {
    static let defaultValue: AutoScrollHost? = nil
}

extension EnvironmentValues {
    var autoScroll: AutoScrollHost? {
        get { self[AutoScrollKey.self] }
        set { self[AutoScrollKey.self] = newValue }
    }
}

/// Finds the UIScrollView that hosts the SwiftUI ScrollView this view sits in.
struct ScrollViewFinder: UIViewRepresentable {
    let host: AutoScrollHost

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        DispatchQueue.main.async {
            var v: UIView? = uiView
            while let current = v {
                if let sv = current as? UIScrollView {
                    host.scrollView = sv
                    return
                }
                v = current.superview
            }
        }
    }
}

struct ReorderDrag {
    let gesture: AnyGesture<DragGesture.Value>
}

private struct HeightsKey: PreferenceKey {
    static var defaultValue: [String: CGFloat] = [:]
    static func reduce(value: inout [String: CGFloat], nextValue: () -> [String: CGFloat]) {
        value.merge(nextValue()) { _, new in new }
    }
}

struct ReorderColumn<Item, Row: View>: View {
    let items: [Item]
    let key: (Item) -> String
    let onMove: (Int, Int) -> Void
    var spacing: CGFloat
    var shadowRadius: CGFloat
    let content: (Item, Int, ReorderDrag, Bool) -> Row

    @Environment(\.autoScroll) private var auto
    @State private var order: [String]
    @State private var draggedKey: String?
    @State private var settling = false
    @State private var offset: CGFloat = 0
    @State private var lastTranslation: CGFloat = 0
    @State private var heights: [String: CGFloat] = [:]

    init(
        items: [Item],
        key: @escaping (Item) -> String,
        onMove: @escaping (Int, Int) -> Void,
        spacing: CGFloat = 0,
        shadowRadius: CGFloat = 8,
        @ViewBuilder content: @escaping (Item, Int, ReorderDrag, Bool) -> Row
    ) {
        self.items = items
        self.key = key
        self.onMove = onMove
        self.spacing = spacing
        self.shadowRadius = shadowRadius
        self.content = content
        _order = State(initialValue: items.map(key))
    }

    private var itemKeys: [String] { items.map(key) }
    private var shownKeys: [String] { (draggedKey != nil || settling) ? order : itemKeys }

    var body: some View {
        let byKey = Dictionary(items.map { (key($0), $0) }, uniquingKeysWith: { first, _ in first })
        let keys = shownKeys
        VStack(spacing: spacing) {
            ForEach(Array(keys.enumerated()), id: \.element) { index, k in
                if let item = byKey[k] {
                    let dragging = draggedKey == k
                    content(item, index, ReorderDrag(gesture: gesture(for: k)), dragging)
                        .background(
                            GeometryReader { g in
                                Color.clear.preference(key: HeightsKey.self, value: [k: g.size.height])
                            }
                        )
                        .offset(y: dragging ? offset : 0)
                        .shadow(
                            color: dragging ? Color.black.opacity(0.35) : Color.clear,
                            radius: dragging ? 14 : 0, x: 0, y: dragging ? 4 : 0
                        )
                        .zIndex(dragging ? 1 : 0)
                }
            }
        }
        .animation(.easeOut(duration: 0.2), value: keys)
        .onPreferenceChange(HeightsKey.self) { heights.merge($0) { _, new in new } }
        .onChange(of: itemKeys) { newKeys in
            if draggedKey == nil {
                order = newKeys
                settling = false
            }
        }
    }

    private func gesture(for k: String) -> AnyGesture<DragGesture.Value> {
        AnyGesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .global)
                .onChanged { value in
                    if draggedKey == nil {
                        order = itemKeys
                        draggedKey = k
                        offset = 0
                        lastTranslation = 0
                        auto?.compensate = { delta in
                            offset += delta
                            settle()
                        }
                        auto?.start()
                    }
                    guard draggedKey == k else { return }
                    let t = value.translation.height
                    offset += t - lastTranslation
                    lastTranslation = t
                    auto?.pointerY = value.location.y
                    settle()
                }
                .onEnded { _ in
                    let moving = draggedKey
                    auto?.pointerY = nil
                    auto?.compensate = nil
                    auto?.stop()
                    guard let moving else { return }
                    let from = itemKeys.firstIndex(of: moving)
                    let to = order.firstIndex(of: moving)
                    settling = true
                    draggedKey = nil
                    offset = 0
                    lastTranslation = 0
                    if let from, let to, from != to {
                        onMove(from, to)
                        // Keep the previewed order until the model publishes the new one.
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { settling = false }
                    } else {
                        settling = false
                    }
                }
        )
    }

    /// Like Flutter: swap once the dragged item's edge passes the neighbor's midpoint.
    private func settle() {
        guard let k = draggedKey else { return }
        var guardCount = 0
        while guardCount < 20 {
            guardCount += 1
            guard let idx = order.firstIndex(of: k) else { return }
            var moved = false
            if idx < order.count - 1 {
                let nh = heights[order[idx + 1]] ?? 0
                if offset >= spacing + nh / 2 {
                    order.insert(order.remove(at: idx), at: idx + 1)
                    offset -= nh + spacing
                    moved = true
                }
            }
            if !moved && idx > 0 {
                let ph = heights[order[idx - 1]] ?? 0
                if offset <= -(spacing + ph / 2) {
                    order.insert(order.remove(at: idx), at: idx - 1)
                    offset += ph + spacing
                    moved = true
                }
            }
            if !moved { return }
        }
    }
}
