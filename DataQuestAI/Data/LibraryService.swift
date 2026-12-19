import Foundation

final class LibraryService {
    func search(topic: StudyTopic, query: String = "", completion: @escaping (Result<[StudyResource], Error>) -> Void) {
        guard var components = URLComponents(string: "https://openlibrary.org/search.json") else { completion(.failure(URLError(.badURL))); return }
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        components.queryItems = [URLQueryItem(name: "q", value: term.isEmpty ? topic.query : "\(topic.query) \(term)"), URLQueryItem(name: "limit", value: "24"), URLQueryItem(name: "fields", value: "key,title,author_name,first_publish_year,cover_i,subject")]
        guard let url = components.url else { completion(.failure(URLError(.badURL))); return }
        var request = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: 20)
        request.setValue("DataQuestAI/1.0 (iOS learning project)", forHTTPHeaderField: "User-Agent")
        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error { completion(.failure(error)); return }
            guard let data else { completion(.failure(URLError(.badServerResponse))); return }
            do { completion(.success(try JSONDecoder().decode(OpenLibraryResponse.self, from: data).docs.filter { !$0.title.isEmpty })) }
            catch { completion(.failure(error)) }
        }.resume()
    }
}
