import Foundation
import Contacts

class GoogleSearchService {
    static let shared = GoogleSearchService()
    private let cache = NSCache<NSString, SearchResult>()
    
    private init() {}
    
    func searchBusiness(_ contact: CNContact) async throws -> SearchResult? {
        // Create cache key from contact identifier
        let cacheKey = NSString(string: contact.identifier)
        
        // Check cache first
        if let cachedResult = cache.object(forKey: cacheKey) {
            return cachedResult
        }
        
        // Create search query
        let query = createSearchQuery(from: contact)
        
        // Construct URL with API key and search engine ID
        guard let url = APIConfig.constructSearchURL(query: query) else {
            throw SearchError.invalidURL
        }
        
        // Make API request
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw SearchError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            throw SearchError.apiError(statusCode: httpResponse.statusCode)
        }
        
        // Decode response
        let searchResult = try JSONDecoder().decode(SearchResult.self, from: data)
        
        // Cache the result
        cache.setObject(searchResult, forKey: cacheKey)
        
        return searchResult
    }
    
    private func createSearchQuery(from contact: CNContact) -> String {
        var queryComponents: [String] = []
        
        // Add name
        let fullName = "\(contact.givenName) \(contact.familyName)"
        queryComponents.append(fullName)
        
        // Add company if not empty
        let company = contact.organizationName
        if !company.isEmpty {
            queryComponents.append(company)
        }
        
        // Add job title if not empty
        let jobTitle = contact.jobTitle
        if !jobTitle.isEmpty {
            queryComponents.append(jobTitle)
        }
        
        // Add location context if available
        if let address = contact.postalAddresses.first?.value {
            let city = address.city
            let state = address.state
            if !city.isEmpty {
                queryComponents.append(city)
            }
            if !state.isEmpty {
                queryComponents.append(state)
            }
        }
        
        // Add business-related terms to improve search results
        queryComponents.append("business")
        queryComponents.append("services")
        queryComponents.append("professional")
        
        // Add quotes around the name to ensure exact matches
        let quotedName = "\"\(fullName)\""
        queryComponents.insert(quotedName, at: 0)
        
        return queryComponents.joined(separator: " ")
    }
}

// MARK: - Search Result Models
class SearchResult: Codable {
    let items: [SearchItem]?
    let searchInformation: SearchInformation?
    
    struct SearchItem: Codable {
        let title: String?
        let link: String?
        let snippet: String?
        let pagemap: PageMap?
    }
    
    struct SearchInformation: Codable {
        let totalResults: String?
        let searchTime: Double?
    }
    
    struct PageMap: Codable {
        let metatags: [MetaTag]?
        let organization: [Organization]?
    }
    
    struct MetaTag: Codable {
        let businessType: String?
        let businessAddress: String?
    }
    
    struct Organization: Codable {
        let name: String?
        let url: String?
        let address: String?
    }
}

// MARK: - Search Errors
enum SearchError: Error {
    case invalidURL
    case invalidResponse
    case apiError(statusCode: Int)
    case decodingError
} 