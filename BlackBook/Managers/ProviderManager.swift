import Foundation
import SwiftUI

class ProviderManager: ObservableObject {
    @Published var providers: [Provider] = []
    
    func addProvider(_ provider: Provider) {
        providers.append(provider)
    }
    
    func removeProvider(_ provider: Provider) {
        providers.removeAll { $0.id == provider.id }
    }
    
    func updateProvider(_ provider: Provider) {
        if let index = providers.firstIndex(where: { $0.id == provider.id }) {
            providers[index] = provider
        }
    }
} 