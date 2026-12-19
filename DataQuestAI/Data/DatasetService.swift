import Foundation

final class DatasetService {
    func search(query: String, completion: @escaping (Result<[DatasetResource], Error>) -> Void) {
        guard var components = URLComponents(string: "https://huggingface.co/api/datasets") else {
            completion(.failure(URLError(.badURL))); return
        }
        components.queryItems = [URLQueryItem(name: "search", value: query.isEmpty ? "data science" : query), URLQueryItem(name: "limit", value: "30"), URLQueryItem(name: "sort", value: "downloads")]
        guard let url = components.url else { completion(.failure(URLError(.badURL))); return }
        var request = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: 25)
        request.setValue("DataQuestAI/1.0 (iOS learning project)", forHTTPHeaderField: "User-Agent")
        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error { completion(.failure(error)); return }
            guard let data else { completion(.failure(URLError(.badServerResponse))); return }
            do { completion(.success(try JSONDecoder().decode([DatasetResource].self, from: data))) }
            catch { completion(.failure(error)) }
        }.resume()
    }
}
