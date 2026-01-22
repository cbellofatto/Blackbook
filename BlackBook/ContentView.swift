//
//  ContentView.swift
//  BlackBook
//
//  Created by Christian Bellofatto on 5/8/25.
//

import SwiftUI
import Contacts
import UIKit
import MessageUI

struct ContentView: View {
    var body: some View {
        TabView {
            RecommendationsView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            
            AddRecommendationView()
                .tabItem {
                    Label("Add", systemImage: "plus.circle.fill")
                }
            
            NetworkView()
                .tabItem {
                    Label("Friends", systemImage: "person.2.fill")
                }
        }
        .tint(AppColors.accent)
        .preferredColorScheme(.dark)
    }
}

// Placeholder Views
struct RecommendationsView: View {
    @State private var searchText = ""
    @StateObject private var contactManager = ContactManager()
    
    init() {
        // Set navigation bar appearance
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .black
        appearance.titleTextAttributes = [
            .font: UIFont.systemFont(ofSize: 34, weight: .bold),
            .foregroundColor: UIColor.white
        ]
        appearance.largeTitleTextAttributes = [
            .font: UIFont.systemFont(ofSize: 34, weight: .bold),
            .foregroundColor: UIColor.white
        ]
        
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(AppColors.secondary)
                        TextField("What can we help you find today?", text: $searchText)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .colorScheme(.dark)
                            .accentColor(AppColors.accent)
                            .foregroundColor(AppColors.accent)
                            .placeholder(when: searchText.isEmpty) {
                                Text("What can we help you find today?")
                                    .foregroundColor(AppColors.secondary.opacity(0.7))
                            }
                    }
                    .padding()
                    .background(AppColors.surface)
                    .cornerRadius(12)
                    .padding(.horizontal)
                    
                    // Suggested Entries Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Suggested Service Providers")
                            .font(AppFonts.headline)
                            .foregroundColor(AppColors.accent)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)
                        
                        if contactManager.authorizationStatus == .notDetermined {
                            Button("Allow Contact Access") {
                                contactManager.requestAccess()
                            }
                            .modifier(PrimaryButtonStyle())
                            .padding(.horizontal)
                        } else if contactManager.authorizationStatus == .denied {
                            Text("Please enable contact access in Settings")
                                .foregroundColor(AppColors.error)
                                .padding()
                        } else {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 16) {
                                    ForEach(contactManager.serviceProviders.prefix(3)) { provider in
                                        ServiceProviderCard(provider: provider)
                                    }
                                }
                                .padding(.horizontal)
                            }
                            
                            VStack(spacing: 8) {
                                if contactManager.isScanning {
                                    HStack {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: AppColors.accent))
                                        Text("Scanning contacts...")
                                            .foregroundColor(AppColors.secondary)
                                    }
                                } else if let lastScan = contactManager.lastScanDate {
                                    Text("Last scanned: \(lastScan.formatted(.relative(presentation: .named)))")
                                        .font(AppFonts.caption)
                                        .foregroundColor(AppColors.secondary)
                                }
                                
                                Button(action: {
                                    contactManager.fetchContacts()
                                }) {
                                    HStack {
                                        Image(systemName: "arrow.clockwise")
                                        Text("Re-run Contact Scan")
                                    }
                                }
                                .modifier(PrimaryButtonStyle())
                                .disabled(contactManager.isScanning)
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    // Recent Activity Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Recent Activity")
                            .font(AppFonts.headline)
                            .foregroundColor(AppColors.accent)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)
                        
                        VStack(spacing: 16) {
                            ForEach(0..<5) { _ in
                                ActivityCard()
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .background(AppColors.background)
            .navigationTitle("Home")
        }
    }
}

struct ServiceProviderCard: View {
    let provider: ServiceProvider
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let imageData = provider.contact.imageData,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 60, height: 60)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(AppColors.accent.opacity(0.2), lineWidth: 2))
            } else {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .frame(width: 60, height: 60)
                    .foregroundColor(AppColors.accent)
            }
            
            Text("\(provider.contact.givenName) \(provider.contact.familyName)")
                .font(AppFonts.headline)
                .foregroundColor(AppColors.accent)
            
            let jobTitle = provider.contact.jobTitle
            if !jobTitle.isEmpty {
                Text(jobTitle)
                    .font(AppFonts.subheadline)
                    .foregroundColor(AppColors.secondary)
            }
            
            let company = provider.contact.organizationName
            if !company.isEmpty {
                Text(company)
                    .font(AppFonts.caption)
                    .foregroundColor(AppColors.secondary)
            }
            
            // Confidence indicator
            HStack {
                Text("Confidence: \(Int(provider.confidence * 100))%")
                    .font(AppFonts.caption)
                    .foregroundColor(AppColors.secondary)
                
                Spacer()
                
                // Provider type indicator
                Text(provider.providerType.rawValue.capitalized)
                    .font(AppFonts.caption)
                    .foregroundColor(AppColors.accent)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(AppColors.accent.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .frame(width: 200)
        .padding()
        .background(AppColors.surface)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 4)
    }
}

struct ActivityCard: View {
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "person.circle.fill")
                .resizable()
                .frame(width: 40, height: 40)
                .foregroundColor(AppColors.accent)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Friend Name")
                    .font(AppFonts.headline)
                    .foregroundColor(AppColors.accent)
                Text("Added a new recommendation")
                    .font(AppFonts.caption)
                    .foregroundColor(AppColors.secondary)
            }
            
            Spacer()
            
            Text("2h ago")
                .font(AppFonts.caption)
                .foregroundColor(AppColors.secondary)
        }
        .padding()
        .background(AppColors.surface)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 4)
    }
}

struct SearchView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("Search Recommendations")
                    .font(.title2)
                    .bold()
            }
            .navigationTitle("Search")
        }
    }
}

struct ProfileWidget: View {
    var body: some View {
        Button(action: {
            // Add profile action here
        }) {
            Text("CB") // Replace with actual user initial
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.black)
                .frame(width: 32, height: 32)
                .background(Color.white)
                .clipShape(Circle())
        }
    }
}

#Preview {
    ContentView()
}

/*
Follow-up Tasks:
1. Update app store link when app is published
2. Add deep linking for friend requests
3. Implement proper friend request handling
4. Add analytics for invitation tracking
5. Add invitation status tracking
6. Get Google Custom Search API key and implement business verification
7. Add caching for web search results
8. Implement error handling and retry logic for API calls
9. Add more sophisticated ML models for better service provider classification
10. Implement business information enrichment from web search
*/
