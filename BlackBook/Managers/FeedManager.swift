import Foundation
import SwiftUI

class FeedManager: ObservableObject {
    @Published var activities: [FeedActivity] = []
    
    func addActivity(_ activity: FeedActivity) {
        activities.insert(activity, at: 0)
    }
    
    func clearActivities() {
        activities.removeAll()
    }
} 