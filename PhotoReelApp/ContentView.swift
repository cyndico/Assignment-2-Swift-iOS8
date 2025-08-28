import SwiftUI
import PhotosUI
import AVFoundation

struct ContentView: View {
    @State private var images: [UIImage] = []
    @State private var showPicker = false
    @State private var isBuilding = false
    @State private var reelURL: URL?
    @State private var showShare = false

    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                if images.isEmpty {
                    Text("Select photos to start")
                        .foregroundColor(.secondary)
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(images, id: \.self) { image in
                                Image(uiImage: image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(height: 120)
                                    .cornerRadius(8)
                            }
                        }
                    }
                }
                HStack {
                    Button("Add Photos") { showPicker = true }
                    if !images.isEmpty {
                        Button("Create Reel") { buildReel() }
                            .disabled(isBuilding)
                    }
                }
                if isBuilding { ProgressView() }
                if let url = reelURL {
                    Button("Share Reel") { showShare = true }
                    Button("Share to Instagram") {
                        InstagramSharing.shareVideoToStories(url: url)
                    }
                }
            }
            .padding()
            .navigationTitle("Photo Reel")
        }
        .sheet(isPresented: $showPicker) {
            PhotoPicker(images: $images)
        }
        .sheet(isPresented: $showShare) {
            if let url = reelURL {
                ShareSheet(items: [url])
            }
        }
    }

    private func buildReel() {
        isBuilding = true
        ReelBuilder().build(from: images) { url in
            isBuilding = false
            reelURL = url
        }
    }
}

struct PhotoPicker: UIViewControllerRepresentable {
    @Binding var images: [UIImage]

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.filter = .images
        config.selectionLimit = 0
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: PhotoPicker
        init(_ parent: PhotoPicker) { self.parent = parent }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            for result in results {
                if result.itemProvider.canLoadObject(ofClass: UIImage.self) {
                    result.itemProvider.loadObject(ofClass: UIImage.self) { object, _ in
                        if let image = object as? UIImage {
                            DispatchQueue.main.async {
                                self.parent.images.append(image)
                            }
                        }
                    }
                }
            }
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
