import AppKit
import ApplicationServices

enum WindowFilter {
    static func windowLevels() -> [CGWindowID: Int] {
        let windows = CGWindowListCopyWindowInfo(.optionAll, kCGNullWindowID) as? [[String: Any]] ?? []
        var levels: [CGWindowID: Int] = [:]
        for window in windows {
            if let id = window[kCGWindowNumber as String] as? NSNumber,
               let level = window[kCGWindowLayer as String] as? NSNumber {
                levels[id.uint32Value] = level.intValue
            }
        }
        return levels
    }

    // A failed AX request is unknown, not evidence that a control is absent.
    static func closeButtonPresence(of window: AXUIElement) -> Bool? {
        var value: CFTypeRef?
        switch AXUIElementCopyAttributeValue(window, kAXCloseButtonAttribute as CFString, &value) {
        case .success: return value != nil
        case .noValue, .attributeUnsupported: return false
        default: return nil
        }
    }

    static func isUserWindow(id: CGWindowID?, subrole: String?, title: String?, level: Int?,
                             hasSpaceMembership: Bool? = nil, hasCloseButton: Bool? = nil,
                             isModal: Bool? = nil, isFocused: Bool = false) -> Bool {
        guard id != 0 else { return false }
        guard id != nil else { return true }
        // Standard windows remain eligible regardless of title, level or Space.
        // Only discard a nonmodal, untitled auxiliary dialog when all the other
        // evidence agrees. Incomplete metadata must not hide a real window.
        // No application names, title patterns or size thresholds are used.
        let auxiliary = subrole == kAXDialogSubrole
            && title?.isEmpty == true
            && level.map { $0 > 0 } == true
            && hasSpaceMembership == false && hasCloseButton == false
            && isModal == false && !isFocused
        return !auxiliary
    }
}
