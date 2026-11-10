import Foundation
import Combine

public final class FocusTargetManager: ObservableObject {
    @Published public var targetText: String = "" {
        didSet {
            UserDefaults.standard.set(targetText, forKey: "focusTargetText")
        }
    }

    public init() {
        self.targetText = UserDefaults.standard.string(forKey: "focusTargetText") ?? ""
    }

    public func clear() {
        self.targetText = ""
    }
}

