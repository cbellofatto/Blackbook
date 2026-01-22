import Foundation

enum APIConfig {
    static let googleAPIKey = "AIzaSyBl5oXiyi3cDn_IBWi0MkTAtqSHWfuij3c"
    static let searchEngineID = "54571811f17904d32"
    
    static let customSearchBaseURL = "https://www.googleapis.com/customsearch/v1"
    
    static func constructSearchURL(query: String) -> URL? {
        var components = URLComponents(string: customSearchBaseURL)
        components?.queryItems = [
            URLQueryItem(name: "key", value: googleAPIKey),
            URLQueryItem(name: "cx", value: searchEngineID),
            URLQueryItem(name: "q", value: query)
        ]
        return components?.url
    }
} 