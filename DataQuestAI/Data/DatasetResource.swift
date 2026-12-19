import Foundation

struct DatasetResource: Decodable, Identifiable, Hashable {
    let id: String
    let downloads: Int?
    let likes: Int?
    let tags: [String]?

    var title: String { id.split(separator: "/").last.map(String.init) ?? id }
    var author: String { id.split(separator: "/").first.map(String.init) ?? "Hugging Face" }
    var summary: String {
        let relevant = (tags ?? []).filter { $0.hasPrefix("task_categories:") || $0.hasPrefix("size_categories:") }
        return relevant.isEmpty ? "Публичный датасет для практики анализа и машинного обучения." : relevant.map { $0.replacingOccurrences(of: "_", with: " ").replacingOccurrences(of: ":", with: " · ") }.joined(separator: "\n")
    }
    var pageURL: URL? { URL(string: "https://huggingface.co/datasets/\(id.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? id)") }
}
