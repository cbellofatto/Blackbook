import Foundation

struct Friend: Identifiable, Codable {
    let id: String
    let name: String
    let email: String?
    let phoneNumber: String?
    var status: FriendStatus
    var hasAccess: Bool
    let inviteDate: Date
    
    enum FriendStatus: String, Codable {
        case pending
        case accepted
        case declined
    }
}