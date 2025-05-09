import Foundation
import SwiftUI

class FriendManager: ObservableObject {
    @Published var friends: [Friend] = []
    @Published var pendingInvites: [Friend] = []
    @Published var feedManager = FeedManager()
    
    func inviteFriend(name: String, email: String?, phoneNumber: String?) {
        let newFriend = Friend(
            id: UUID().uuidString,
            name: name,
            email: email,
            phoneNumber: phoneNumber,
            status: .pending,
            hasAccess: false,
            inviteDate: Date()
        )
        pendingInvites.append(newFriend)
        feedManager.addActivity(FeedActivity(
            friendName: name,
            action: "invited",
            timestamp: Date(),
            details: nil
        ))
    }
    
    func acceptFriend(_ friend: Friend) {
        if let index = pendingInvites.firstIndex(where: { $0.id == friend.id }) {
            var updatedFriend = friend
            updatedFriend.status = .accepted
            updatedFriend.hasAccess = true
            friends.append(updatedFriend)
            pendingInvites.remove(at: index)
            
            feedManager.addActivity(FeedActivity(
                friendName: friend.name,
                action: "accepted your friend request",
                timestamp: Date(),
                details: nil
            ))
        }
    }
    
    func declineFriend(_ friend: Friend) {
        if let index = pendingInvites.firstIndex(where: { $0.id == friend.id }) {
            var updatedFriend = friend
            updatedFriend.status = .declined
            pendingInvites.remove(at: index)
            
            feedManager.addActivity(FeedActivity(
                friendName: friend.name,
                action: "declined your friend request",
                timestamp: Date(),
                details: nil
            ))
        }
    }
    
    func removeFriend(_ friend: Friend) {
        friends.removeAll { $0.id == friend.id }
        
        feedManager.addActivity(FeedActivity(
            friendName: friend.name,
            action: "removed from friends",
            timestamp: Date(),
            details: nil
        ))
    }
} 