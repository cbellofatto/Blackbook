import Foundation
import Contacts
import NaturalLanguage

class ServiceProviderManager: ObservableObject {
    @Published var serviceProviders: [ServiceProvider] = []
    
    // Keywords for different provider types
    private let professionalKeywords = ["doctor", "lawyer", "dentist", "therapist", "counselor", "accountant", "architect", "engineer"]
    private let tradespersonKeywords = ["plumber", "electrician", "carpenter", "contractor", "mechanic", "handyman", "painter", "gardener"]
    private let businessKeywords = ["owner", "manager", "director", "ceo", "president", "founder"]
    
    // Business entity indicators
    private let businessEntityIndicators = ["llc", "inc", "corp", "ltd", "company", "services", "enterprises"]
    
    init() {}
    
    func analyzeContacts(_ contacts: [CNContact]) async {
        var providers: [ServiceProvider] = []
        
        for contact in contacts {
            if let provider = await analyzeContact(contact) {
                providers.append(provider)
            }
        }
        
        // Sort by confidence score
        providers.sort { $0.confidence > $1.confidence }
        
        DispatchQueue.main.async {
            self.serviceProviders = providers
        }
    }
    
    private func analyzeContact(_ contact: CNContact) async -> ServiceProvider? {
        // Extract relevant information
        let jobTitle = contact.jobTitle.lowercased()
        let company = contact.organizationName.lowercased()
        let notes = contact.note.lowercased()
        
        // Calculate initial confidence score
        var confidence = 0.0
        var providerType = ServiceProvider.ProviderType.other
        
        // Check job title (reduced weight)
        if !jobTitle.isEmpty, let type = checkJobTitle(jobTitle) {
            confidence += 0.2
            providerType = type
        }
        
        // Check company name (reduced weight)
        if !company.isEmpty, isBusinessEntity(company) {
            confidence += 0.1
        }
        
        // Check notes for additional context (reduced weight)
        if !notes.isEmpty, let type = checkNotes(notes) {
            confidence += 0.1
            if providerType == .other {
                providerType = type
            }
        }
        
        // Try to verify business information using Google Search API
        let businessInfo = await verifyBusinessInfo(contact)
        
        // If we have verified business info, significantly increase confidence
        if let businessInfo = businessInfo, businessInfo.verified {
            confidence += 0.6
            
            // If we don't have a provider type yet, try to determine it from business info
            if providerType == .other {
                if let businessType = businessInfo.businessType?.lowercased() {
                    if professionalKeywords.contains(where: { businessType.contains($0) }) {
                        providerType = .professional
                    } else if tradespersonKeywords.contains(where: { businessType.contains($0) }) {
                        providerType = .tradesperson
                    } else if businessKeywords.contains(where: { businessType.contains($0) }) {
                        providerType = .business
                    }
                }
            }
        }
        
        // Lower the threshold for considering a contact as a service provider
        guard confidence >= 0.3 else { return nil }
        
        return ServiceProvider(
            id: contact.identifier,
            contact: contact,
            confidence: confidence,
            providerType: providerType,
            businessInfo: businessInfo
        )
    }
    
    private func checkJobTitle(_ title: String) -> ServiceProvider.ProviderType? {
        if professionalKeywords.contains(where: { title.contains($0) }) {
            return .professional
        }
        if tradespersonKeywords.contains(where: { title.contains($0) }) {
            return .tradesperson
        }
        if businessKeywords.contains(where: { title.contains($0) }) {
            return .business
        }
        return nil
    }
    
    private func isBusinessEntity(_ name: String) -> Bool {
        return businessEntityIndicators.contains(where: { name.contains($0) })
    }
    
    private func checkNotes(_ notes: String) -> ServiceProvider.ProviderType? {
        // Use NaturalLanguage framework for more sophisticated analysis
        let tagger = NLTagger(tagSchemes: [.nameType])
        tagger.string = notes
        
        var providerType: ServiceProvider.ProviderType?
        
        tagger.enumerateTags(in: notes.startIndex..<notes.endIndex, unit: .word, scheme: .nameType) { tag, range in
            if let tag = tag {
                switch tag {
                case .personalName:
                    let word = String(notes[range]).lowercased()
                    if professionalKeywords.contains(where: { word.contains($0) }) {
                        providerType = .professional
                    }
                case .organizationName:
                    let word = String(notes[range])
                    if isBusinessEntity(word) {
                        providerType = .business
                    }
                default:
                    break
                }
            }
            return true
        }
        
        return providerType
    }
    
    private func verifyBusinessInfo(_ contact: CNContact) async -> ServiceProvider.BusinessInfo? {
        do {
            let searchResult = try await GoogleSearchService.shared.searchBusiness(contact)
            
            guard let firstResult = searchResult?.items?.first else {
                return nil
            }
            
            // Extract business information from search result
            let businessName = firstResult.pagemap?.organization?.first?.name ?? contact.organizationName
            let website = firstResult.pagemap?.organization?.first?.url ?? firstResult.link ?? ""
            let address = firstResult.pagemap?.organization?.first?.address ?? firstResult.pagemap?.metatags?.first?.businessAddress ?? ""
            let businessType = firstResult.pagemap?.metatags?.first?.businessType
            
            // Verify if the business information matches the contact
            let isVerified = verifyBusinessMatch(
                contact: contact,
                searchResult: firstResult,
                businessName: businessName
            )
            
            return ServiceProvider.BusinessInfo(
                name: businessName,
                website: website,
                address: address,
                businessType: businessType,
                verified: isVerified
            )
        } catch {
            print("Error verifying business info: \(error)")
            return nil
        }
    }
    
    private func verifyBusinessMatch(contact: CNContact, searchResult: SearchResult.SearchItem, businessName: String) -> Bool {
        // Check if the search result title or snippet contains the contact's name
        let fullName = "\(contact.givenName) \(contact.familyName)".lowercased()
        let titleMatch = searchResult.title?.lowercased().contains(fullName) ?? false
        let snippetMatch = searchResult.snippet?.lowercased().contains(fullName) ?? false
        
        // Check if the business name matches the contact's organization
        let organizationMatch = contact.organizationName.lowercased() == businessName.lowercased()
        
        // Consider it verified if we have at least two matches
        let matchCount = [titleMatch, snippetMatch, organizationMatch].filter { $0 }.count
        return matchCount >= 2
    }
} 
