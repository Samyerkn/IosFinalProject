import UIKit
import ObjectiveC

public enum ImageLoader {
    private static let cache = NSCache<NSURL, UIImage>()
    private static var representedURLKey: UInt8 = 0

    public static func load(_ url: URL?, into imageView: UIImageView, placeholder: UIImage? = nil) {
        imageView.image = placeholder
        guard let url else { return }
        objc_setAssociatedObject(imageView, &representedURLKey, url as NSURL, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        if let cached = cache.object(forKey: url as NSURL) { imageView.image = cached; return }
        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data, let image = UIImage(data: data) else { return }
            cache.setObject(image, forKey: url as NSURL)
            DispatchQueue.main.async {
                guard let represented = objc_getAssociatedObject(imageView, &representedURLKey) as? NSURL, represented == url as NSURL else { return }
                imageView.image = image
            }
        }.resume()
    }
}
