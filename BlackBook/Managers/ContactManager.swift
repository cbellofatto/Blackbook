import Foundation
import Contacts
import SwiftUI

class ContactManager: ObservableObject {
    @Published var contacts: [CNContact] = []
    @Published var serviceProviders: [ServiceProvider] = []
    @Published var authorizationStatus: CNAuthorizationStatus = .notDetermined
    @Published var isScanning: Bool = false
    @Published var lastScanDate: Date?
    
    private let serviceProviderManager: ServiceProviderManager
    private let lastScanTimeKey = "lastContactScanTime"
    
    init() {
        self.serviceProviderManager = ServiceProviderManager()
        self.lastScanDate = UserDefaults.standard.object(forKey: lastScanTimeKey) as? Date
        checkAuthorizationStatus()
        checkForWeeklyScan()
    }
    
    private func checkAuthorizationStatus() {
        let status = CNContactStore.authorizationStatus(for: .contacts)
        DispatchQueue.main.async {
            self.authorizationStatus = status
            if status == .authorized {
                self.fetchContacts()
            }
        }
    }
    
    private func checkForWeeklyScan() {
        guard let lastScan = UserDefaults.standard.object(forKey: lastScanTimeKey) as? Date else {
            // If we've never scanned before, do it now
            fetchContacts()
            return
        }
        
        // Check if it's been more than a week since the last scan
        let oneWeek: TimeInterval = 7 * 24 * 60 * 60
        if Date().timeIntervalSince(lastScan) >= oneWeek {
            fetchContacts()
        }
    }
    
    func requestAccess() {
        CNContactStore().requestAccess(for: .contacts) { [weak self] granted, error in
            DispatchQueue.main.async {
                if granted {
                    self?.authorizationStatus = .authorized
                    self?.fetchContacts()
                } else {
                    self?.authorizationStatus = .denied
                }
            }
        }
    }
    
    func fetchContacts() {
        guard !isScanning else { return }
        
        isScanning = true
        let store = CNContactStore()
        let keysToFetch: [CNKeyDescriptor] = [
            CNContactGivenNameKey as CNKeyDescriptor,
            CNContactFamilyNameKey as CNKeyDescriptor,
            CNContactImageDataKey as CNKeyDescriptor,
            CNContactPhoneNumbersKey as CNKeyDescriptor,
            CNContactJobTitleKey as CNKeyDescriptor,
            CNContactOrganizationNameKey as CNKeyDescriptor,
            CNContactNoteKey as CNKeyDescriptor,
            CNContactPostalAddressesKey as CNKeyDescriptor
        ]
        
        let request = CNContactFetchRequest(keysToFetch: keysToFetch)
        request.sortOrder = .givenName
        
        do {
            var fetchedContacts: [CNContact] = []
            try store.enumerateContacts(with: request) { contact, stop in
                fetchedContacts.append(contact)
            }
            
            DispatchQueue.main.async {
                self.contacts = fetchedContacts
                // Analyze contacts for service providers
                Task {
                    await self.serviceProviderManager.analyzeContacts(fetchedContacts)
                    DispatchQueue.main.async {
                        self.serviceProviders = self.serviceProviderManager.serviceProviders
                        // Update last scan time
                        let now = Date()
                        UserDefaults.standard.set(now, forKey: self.lastScanTimeKey)
                        self.lastScanDate = now
                        self.isScanning = false
                    }
                }
            }
        } catch {
            print("Error fetching contacts: \(error)")
            DispatchQueue.main.async {
                self.isScanning = false
            }
        }
    }
} 