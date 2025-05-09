import SwiftUI

struct AddRecommendationView: View {
    @State private var title = ""
    @State private var description = ""
    @State private var category = ""
    @State private var showingImagePicker = false
    @State private var selectedImage: UIImage?
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Recommendation Details")) {
                    TextField("Title", text: $title)
                    TextEditor(text: $description)
                        .frame(height: 100)
                    TextField("Category", text: $category)
                }
                
                Section(header: Text("Image")) {
                    Button(action: { showingImagePicker = true }) {
                        HStack {
                            Image(systemName: "photo")
                            Text(selectedImage == nil ? "Add Image" : "Change Image")
                        }
                    }
                    
                    if let image = selectedImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 200)
                    }
                }
            }
            .navigationTitle("Add Recommendation")
            .navigationBarItems(
                trailing: Button("Save") {
                    // TODO: Implement save functionality
                }
                .disabled(title.isEmpty || description.isEmpty)
            )
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(selectedImage: $selectedImage)
            }
        }
    }
} 