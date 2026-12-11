import UIKit

enum ImageTools {
    // The server rejects files over 5 MB, so stay a little under.
    static let maxBytes = 4_900_000

    // Turns any photo (including HEIC from the camera and library) into a JPEG
    // the server accepts: upright, shrunk, and under the size limit.
    static func jpegData(from image: UIImage, maxDimension: CGFloat = 1600) -> Data? {
        let longest = max(image.size.width, image.size.height)
        guard longest > 0 else { return nil }
        let scale = min(1, maxDimension / longest)
        let newSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1   // one pixel per point, so the size above is the real size
        let resized = UIGraphicsImageRenderer(size: newSize, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }

        for quality in [0.8, 0.6, 0.4, 0.25] {
            if let data = resized.jpegData(compressionQuality: quality), data.count <= maxBytes {
                return data
            }
        }
        return nil
    }
}
