import SwiftUI

// Shows the uploaded picture, else the emoji chosen at signup, else a placeholder.
struct AvatarView: View {
    let avatar: String?
    let avatarUrl: String?
    var size: CGFloat = 44

    var body: some View {
        Group {
            if let url = APIClient.imageURL(avatarUrl) {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Color.clear
                }
            } else {
                Text(avatar ?? "👤").font(.system(size: size * 0.55))
            }
        }
        .frame(width: size, height: size)
        .background(Theme.Colors.border.opacity(0.5))
        .clipShape(Circle())
        .accessibilityHidden(true)
    }
}
