import Foundation

struct FeedActivity: Identifiable {
    let id = UUID()
    let friendName: String
    let action: String
    let timestamp: Date
    let details: String?
} 