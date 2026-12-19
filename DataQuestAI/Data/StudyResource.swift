import Foundation

struct StudyResource: Decodable, Identifiable, Hashable {
    let key: String
    let title: String
    let author_name: [String]?
    let first_publish_year: Int?
    let cover_i: Int?
    let subject: [String]?
    var id: String { key }
    var author: String { author_name?.first ?? "Автор не указан" }
    var year: String { first_publish_year.map(String.init) ?? "Год не указан" }
    var coverURL: URL? { cover_i.flatMap { URL(string: "https://covers.openlibrary.org/b/id/\($0)-L.jpg") } }
    var descriptionText: String {
        let topics = Array((subject ?? []).prefix(6)).joined(separator: " · ")
        return "\(title) — материал для самостоятельного изучения и практики.\n\nАвтор: \(author)\nПервое издание: \(year)\n\nТемы: \(topics.isEmpty ? "Data Science, программирование и аналитика" : topics)\n\nНачните с постановки вопроса, затем выпишите ключевые понятия и примените их в небольшом исследовании данных."
    }
}

struct OpenLibraryResponse: Decodable { let docs: [StudyResource] }

enum StudyTopic: String, CaseIterable, Identifiable {
    case dataScience = "Аналитика данных", python = "Python", machineLearning = "Машинное обучение", statistics = "Статистика"
    var id: String { rawValue }
    var query: String {
        switch self {
        case .dataScience: "data science"
        case .python: "python programming"
        case .machineLearning: "machine learning"
        case .statistics: "statistics data analysis"
        }
    }
    var symbol: String {
        switch self { case .dataScience: "chart.xyaxis.line"; case .python: "chevron.left.forwardslash.chevron.right"; case .machineLearning: "brain.head.profile"; case .statistics: "function" }
    }
}
