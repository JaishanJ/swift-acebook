import SwiftUI
import PhotosUI

struct ComposerView: View {
    // Receives the caption (the post text) and the optional JPEG photo.
    let onPost: (String, Data?) async throws -> Void

    @State private var text = ""
    @State private var photoItem: PhotosPickerItem?
    @State private var imageData: Data?
    @State private var previewImage: UIImage?
    @State private var showCamera = false
    @State private var showLibrary = false
    @State private var isPosting = false
    @State private var errorMessage: String?
    private let limit = 300

    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }
    // The backend needs text on every post, so a photo needs a caption too.
    private var canPost: Bool { !trimmed.isEmpty && text.count <= limit && !isPosting }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            TextField(
                imageData == nil ? "What's on your mind?" : "Add a caption",
                text: $text, axis: .vertical
            )
            .lineLimit(2...6)
            .font(Theme.Fonts.body)
            .padding(Theme.Spacing.s)
            .background(Theme.Colors.background,
                        in: RoundedRectangle(cornerRadius: Theme.Radius.field))

            if let previewImage {
                photoPreview(previewImage)
            }

            if imageData != nil && trimmed.isEmpty {
                Text("Add a caption to share your photo.")
                    .font(Theme.Fonts.caption)
                    .foregroundStyle(Theme.Colors.textSecondary)
            }

            if let errorMessage {
                Text(errorMessage).font(Theme.Fonts.caption).foregroundStyle(.red)
            }

            HStack(spacing: Theme.Spacing.s) {
                // One button, like the iPhone: choose Camera or Photo Library.
                Menu {
                    if CameraPicker.isAvailable {
                        Button { showCamera = true } label: {
                            Label("Take Photo", systemImage: "camera")
                        }
                    }
                    Button { showLibrary = true } label: {
                        Label("Photo Library", systemImage: "photo.on.rectangle")
                    }
                } label: {
                    Squircle(cornerRadius: 10, backgroundColor: Theme.Colors.background) {
                        Image(systemName: "photo.badge.plus")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(Theme.Colors.textSecondary)
                            .frame(width: 44, height: 34)
                    }
                    .fixedSize()
                }
                .accessibilityLabel("Add photo")

                Spacer(minLength: 0)

                Text("\(text.count) / \(limit)")
                    .font(Theme.Fonts.caption)
                    .foregroundStyle(text.count > limit ? .red : Theme.Colors.textSecondary)
                    .lineLimit(1)
                    .fixedSize()

                Button {
                    Task { await submit() }
                } label: {
                    Group {
                        if isPosting {
                            ProgressView().tint(.white)
                        } else {
                            Text("Post")
                        }
                    }
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .fixedSize()
                    .padding(.horizontal, 14)
                    .frame(minHeight: 32)
                }
                .buttonStyle(.glassProminent)
                .tint(Color.acebookPurple)
                .fixedSize()
                .layoutPriority(1)
                .disabled(!canPost)
                .opacity(canPost ? 1 : 0.45)
            }
        }
        .card()
        .photosPicker(isPresented: $showLibrary, selection: $photoItem, matching: .images)
        .onChange(of: photoItem) { _, item in
            guard let item else { return }
            Task { await loadPhoto(item) }
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraPicker(isPresented: $showCamera) { image in
                setImage(image)
            }
            .ignoresSafeArea()
        }
    }

    private func photoPreview(_ image: UIImage) -> some View {
        ZStack(alignment: .topTrailing) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 200)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.field))
                .accessibilityLabel("Selected photo")

            Button { clearImage() } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.white, .black.opacity(0.6))
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Remove photo")
        }
    }

    private func loadPhoto(_ item: PhotosPickerItem) async {
        errorMessage = nil
        do {
            if let data = try await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                setImage(image)
            } else {
                errorMessage = "Couldn't read that photo."
            }
        } catch {
            errorMessage = "Couldn't read that photo."
        }
        photoItem = nil   // lets the same photo be picked again later
    }

    private func setImage(_ image: UIImage) {
        errorMessage = nil
        guard let jpeg = ImageTools.jpegData(from: image) else {
            errorMessage = "That photo is too large to upload."
            return
        }
        imageData = jpeg
        previewImage = UIImage(data: jpeg)
    }

    private func clearImage() {
        imageData = nil
        previewImage = nil
        photoItem = nil
    }

    private func submit() async {
        isPosting = true
        errorMessage = nil
        do {
            try await onPost(trimmed, imageData)
            text = ""
            clearImage()
        } catch {
            errorMessage = error.localizedDescription
        }
        isPosting = false
    }
}
