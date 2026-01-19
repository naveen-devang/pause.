import Foundation
import SwiftData

@Model
final class ImpulseItem {
    var id: UUID
    var name: String
    var price: Double
    var currencyCode: String
    var categoryRaw: String // "Want", "Impulse", "Upgrade"
    var waitDuration: TimeInterval
    var startedAt: Date
    var statusRaw: String // "Waiting", "Ready", "Purchased", "Skipped"
    var skippedReasonRaw: String? // "DidntNeed", "TooExpensive", "ImpulsePassed", "Alternative"
    var mood: String? // Emoji or tag
    var icon: String = "bag.fill" // The "Playful" SF Symbol -- Default value enables migration
    var createdAt: Date

    init(name: String = "", price: Double, category: Category, duration: TimeInterval, icon: String = "bag.fill") {
        self.id = UUID()
        self.name = name
        self.price = price
        self.currencyCode = Locale.current.currency?.identifier ?? "USD"
        self.categoryRaw = category.rawValue
        self.waitDuration = duration
        self.startedAt = Date()
        self.statusRaw = Status.waiting.rawValue
        self.icon = icon
        self.createdAt = Date()
    }
    
    var category: Category {
        get { Category(rawValue: categoryRaw) ?? .want }
        set { categoryRaw = newValue.rawValue }
    }
    
    var status: Status {
        get { Status(rawValue: statusRaw) ?? .waiting }
        set { statusRaw = newValue.rawValue }
    }
    
    var skippedReason: SkippedReason? {
        get { 
            guard let raw = skippedReasonRaw else { return nil }
            return SkippedReason(rawValue: raw)
        }
        set { skippedReasonRaw = newValue?.rawValue }
    }
    
    var progress: Double {
        let elapsed = Date().timeIntervalSince(startedAt)
        return min(max(elapsed / waitDuration, 0), 1)
    }
    
    var timeRemaining: TimeInterval {
        let end = startedAt.addingTimeInterval(waitDuration)
        return max(end.timeIntervalSinceNow, 0)
    }
    
    var isReady: Bool {
        return timeRemaining <= 0
    }
    
    enum Category: String, CaseIterable, Codable {
        case want = "Want"
        case impulse = "Impulse"
        case upgrade = "Upgrade"
    }
    
    enum Status: String, Codable {
        case waiting = "Waiting"
        case ready = "Ready" // Timer finished, pending decision
        case purchased = "Purchased"
        case skipped = "Skipped" // Money Saved
    }
    
    enum SkippedReason: String, CaseIterable, Codable {
        case didntNeed = "Didn't need it"
        case tooExpensive = "Too expensive"
        case impulsePassed = "Impulse passed"
        case foundAlternative = "Found alternative"
    }
}
