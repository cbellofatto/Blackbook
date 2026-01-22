import Foundation
import Contacts

struct ServiceProvider: Identifiable {
    let id: String
    let contact: CNContact
    let confidence: Double
    let providerType: ProviderType
    let businessInfo: BusinessInfo?
    
    struct BusinessInfo {
        let name: String?
        let website: String?
        let address: String?
        let businessType: String?
        let verified: Bool
    }
    
    enum ProviderType: String {
        case professional // doctors, lawyers, etc.
        case tradesperson // plumbers, electricians, etc.
        case business // business owners, managers
        case other
    }
} 