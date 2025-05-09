import Foundation
import Contacts
import SwiftUI

class ContactManager: ObservableObject {
    @Published var contacts: [CNContact] = []
    @Published var authorizationStatus: CNAuthorizationStatus = .notDetermined
    
    init() {
        checkAuthorizationStatus()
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
        let store = CNContactStore()
        let keysToFetch: [CNKeyDescriptor] = [
            CNContactGivenNameKey as CNKeyDescriptor,
            CNContactFamilyNameKey as CNKeyDescriptor,
            CNContactImageDataKey as CNKeyDescriptor,
            CNContactPhoneNumbersKey as CNKeyDescriptor
        ]
        
        let request = CNContactFetchRequest(keysToFetch: keysToFetch)
        request.sortOrder = .givenName
        
        do {
            try store.enumerateContacts(with: request) { [weak self] contact, stop in
                DispatchQueue.main.async {
                    self?.contacts.append(contact)
                }
            }
        } catch {
            print("Error fetching contacts: \(error)")
        }
    }
} 