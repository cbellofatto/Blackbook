import SwiftUI
import MessageUI

struct NetworkView: View {
    @StateObject private var friendManager = FriendManager()
    @State private var showingAddFriend = false
    @State private var showingMessageComposer = false
    @State private var showingMailComposer = false
    @State private var phoneNumber = ""
    @State private var email = ""
    @State private var showingPhoneNumberAlert = false
    @State private var showingEmailAlert = false
    
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Add Friends")) {
                    Button(action: {
                        if MFMessageComposeViewController.canSendText() {
                            showingPhoneNumberAlert = true
                        } else {
                            // Handle device can't send SMS
                            print("Device cannot send SMS")
                        }
                    }) {
                        HStack {
                            Image(systemName: "message.fill")
                                .foregroundColor(AppColors.accent)
                            Text("Invite via SMS")
                                .foregroundColor(AppColors.accent)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(AppColors.secondary)
                        }
                    }
                    
                    Button(action: {
                        if MFMailComposeViewController.canSendMail() {
                            showingEmailAlert = true
                        } else {
                            // Handle device can't send email
                            print("Device cannot send email")
                        }
                    }) {
                        HStack {
                            Image(systemName: "envelope.fill")
                                .foregroundColor(AppColors.accent)
                            Text("Invite via Email")
                                .foregroundColor(AppColors.accent)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(AppColors.secondary)
                        }
                    }
                }
                
                if !friendManager.pendingInvites.isEmpty {
                    Section(header: Text("Pending Invites")) {
                        ForEach(friendManager.pendingInvites) { friend in
                            PendingFriendRow(friend: friend, friendManager: friendManager)
                        }
                    }
                }
                
                Section(header: Text("Friends")) {
                    ForEach(friendManager.friends) { friend in
                        FriendRow(friend: friend)
                    }
                }
            }
            .navigationTitle("Network")
            .alert("Enter Phone Number", isPresented: $showingPhoneNumberAlert) {
                TextField("Phone Number", text: $phoneNumber)
                    .keyboardType(.phonePad)
                Button("Cancel", role: .cancel) {
                    phoneNumber = ""
                }
                Button("Send") {
                    if !phoneNumber.isEmpty {
                        showingMessageComposer = true
                    }
                }
            } message: {
                Text("Enter the phone number to send an invite")
            }
            .alert("Enter Email", isPresented: $showingEmailAlert) {
                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                Button("Cancel", role: .cancel) {
                    email = ""
                }
                Button("Send") {
                    if !email.isEmpty {
                        showingMailComposer = true
                    }
                }
            } message: {
                Text("Enter the email address to send an invite")
            }
            .sheet(isPresented: $showingMessageComposer) {
                MessageComposer(
                    phoneNumber: phoneNumber,
                    message: "Join me on BlackBook! Download the app to share and discover recommendations.",
                    isPresented: $showingMessageComposer
                )
            }
            .sheet(isPresented: $showingMailComposer) {
                MailComposer(
                    email: email,
                    subject: "Join me on BlackBook!",
                    message: "I'd love to share recommendations with you on BlackBook. Download the app to get started!",
                    isPresented: $showingMailComposer
                )
            }
        }
    }
}

struct FriendRow: View {
    let friend: Friend
    
    var body: some View {
        HStack {
            Text(friend.name)
                .foregroundColor(AppColors.accent)
            Spacer()
            if friend.hasAccess {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(AppColors.success)
            }
        }
    }
}

struct PendingFriendRow: View {
    let friend: Friend
    @ObservedObject var friendManager: FriendManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(friend.name)
                    .foregroundColor(AppColors.accent)
                Spacer()
                HStack {
                    Button(action: { friendManager.acceptFriend(friend) }) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(AppColors.success)
                    }
                    Button(action: { friendManager.declineFriend(friend) }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(AppColors.error)
                    }
                }
            }
            
            Text("Invited \(timeAgoString(from: friend.inviteDate))")
                .font(AppFonts.caption)
                .foregroundColor(AppColors.secondary)
        }
    }
    
    private func timeAgoString(from date: Date) -> String {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.day, .hour, .minute], from: date, to: now)
        
        if let days = components.day, days > 0 {
            return "\(days)d ago"
        } else if let hours = components.hour, hours > 0 {
            return "\(hours)h ago"
        } else if let minutes = components.minute, minutes > 0 {
            return "\(minutes)m ago"
        } else {
            return "just now"
        }
    }
}

struct MailComposer: UIViewControllerRepresentable {
    let email: String
    let subject: String
    let message: String
    @Binding var isPresented: Bool
    
    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let composer = MFMailComposeViewController()
        composer.mailComposeDelegate = context.coordinator
        composer.setToRecipients([email])
        composer.setSubject(subject)
        composer.setMessageBody(message, isHTML: false)
        return composer
    }
    
    func updateUIViewController(_ uiViewController: MFMailComposeViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        let parent: MailComposer
        
        init(_ parent: MailComposer) {
            self.parent = parent
        }
        
        func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
            parent.isPresented = false
        }
    }
}

struct AddFriendView: View {
    @ObservedObject var friendManager: FriendManager
    @Environment(\.dismiss) var dismiss
    @State private var name = ""
    @State private var email = ""
    @State private var phoneNumber = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Friend Details")) {
                    TextField("Name", text: $name)
                    TextField("Email (optional)", text: $email)
                    TextField("Phone Number (optional)", text: $phoneNumber)
                }
            }
            .navigationTitle("Add Friend")
            .navigationBarItems(
                leading: Button("Cancel") { dismiss() },
                trailing: Button("Add") {
                    friendManager.inviteFriend(
                        name: name,
                        email: email.isEmpty ? nil : email,
                        phoneNumber: phoneNumber.isEmpty ? nil : phoneNumber
                    )
                    dismiss()
                }
                .disabled(name.isEmpty)
            )
        }
    }
} 