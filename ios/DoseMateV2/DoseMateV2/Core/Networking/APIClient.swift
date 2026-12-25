import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case networkError(Error)
    case serverError(Int, String)
    case decodingError(Error)
    case unauthorized

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL requested."
        case .networkError(let error):
            return "Network connection failed: \(error.localizedDescription)"
        case .serverError(let code, let message):
            return "Error (\(code)): \(message)"
        case .decodingError(let error):
            return "Failed to parse data: \(error.localizedDescription)"
        case .unauthorized:
            return "Session expired or invalid credentials. Please log in again."
        }
    }
}

final class APIClient {
    static let shared = APIClient()

    #if targetEnvironment(simulator)
    private let baseURLString = "http://localhost:8081"
    #else
    private let baseURLString = "http://localhost:8081"
    #endif

    private let jsonDecoder: JSONDecoder
    private let jsonEncoder: JSONEncoder

    private init() {
        self.jsonDecoder = JSONDecoder()
        
        // Support standard ISO-8601 and fractional seconds
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSSSS'Z'"
        
        let fallbackFormatter = ISO8601DateFormatter()
        fallbackFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

        let standardFormatter = ISO8601DateFormatter()
        standardFormatter.formatOptions = [.withInternetDateTime]

        self.jsonDecoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let dateStr = try container.decode(String.self)
            
            if let date = formatter.date(from: dateStr) {
                return date
            }
            if let date = fallbackFormatter.date(from: dateStr) {
                return date
            }
            if let date = standardFormatter.date(from: dateStr) {
                return date
            }
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Cannot decode date: \(dateStr)")
        }

        self.jsonEncoder = JSONEncoder()
        self.jsonEncoder.dateEncodingStrategy = .iso8601
    }

    func request<T: Decodable>(
        endpoint: String,
        method: String = "GET",
        body: Data? = nil,
        requiresAuth: Bool = true
    ) async throws -> T {
        guard let url = URL(string: baseURLString + endpoint) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if requiresAuth, let token = KeychainService.shared.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body = body {
            request.httpBody = body
        }

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.serverError(-1, "Invalid server response.")
        }

        if httpResponse.statusCode == 401 {
            KeychainService.shared.deleteToken()
            throw APIError.unauthorized
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            if let errorJson = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let message = errorJson["message"] as? String {
                throw APIError.serverError(httpResponse.statusCode, message)
            }
            let rawString = String(data: data, encoding: .utf8) ?? "Unknown server error"
            throw APIError.serverError(httpResponse.statusCode, rawString)
        }

        do {
            return try jsonDecoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }

    func request<T: Decodable, B: Encodable>(
        endpoint: String,
        method: String = "POST",
        encodableBody: B,
        requiresAuth: Bool = true
    ) async throws -> T {
        let bodyData = try jsonEncoder.encode(encodableBody)
        return try await request(endpoint: endpoint, method: method, body: bodyData, requiresAuth: requiresAuth)
    }

    func requestVoid(
        endpoint: String,
        method: String = "DELETE",
        requiresAuth: Bool = true
    ) async throws {
        guard let url = URL(string: baseURLString + endpoint) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method

        if requiresAuth, let token = KeychainService.shared.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (_, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.serverError(-1, "Invalid server response.")
        }

        if httpResponse.statusCode == 401 {
            KeychainService.shared.deleteToken()
            throw APIError.unauthorized
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError(httpResponse.statusCode, "Server error occurred.")
        }
    }
}
