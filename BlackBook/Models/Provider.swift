import Foundation

struct Provider: Identifiable, Codable {
    let id: String
    var name: String
    var phoneNumber: String
    var email: String
    var description: String
    var photos: [Data]
    var dateAdded: Date
} 