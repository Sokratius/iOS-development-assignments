import Foundation

// The screen depends on this contract, not on the concrete class
nonisolated protocol HeroServicing {
    func fetchHeroes(completion: @escaping (Result<[Hero], Error>) -> Void)
}

nonisolated final class HeroService: HeroServicing {

    private let allHeroesURL = URL(string: "https://cdn.jsdelivr.net/gh/akabab/superhero-api@0.3.0/api/all.json")!

    // The completion is called on a background thread; the caller moves to main
    func fetchHeroes(completion: @escaping (Result<[Hero], Error>) -> Void) {
        let task = URLSession.shared.dataTask(with: allHeroesURL) { data, response, error in
            // 1. Did the request reach the server?
            if let error {
                completion(.failure(error))
                return
            }
            // 2. Did the server answer 2xx? A 404 is not an error for URLSession
            guard let http = response as? HTTPURLResponse,
                  (200..<300).contains(http.statusCode),
                  // 3. Is there a body?
                  let data else {
                completion(.failure(URLError(.badServerResponse)))
                return
            }
            // Decoding stays off the main thread
            do {
                let heroes = try JSONDecoder().decode([Hero].self, from: data)
                completion(.success(heroes))
            } catch {
                print("Decoding error:", error)
                completion(.failure(error))
            }
        }
        // Every task starts suspended
        task.resume()
    }
}
