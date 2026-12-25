import Foundation

struct User: Codable, Identifiable {
    let id: Int64
    var fullName: String
    var email: String
    var timezone: String
    var dateOfBirth: String?
    var gender: String?
    var country: String?
}

struct AuthResponse: Codable {
    let token: String
    let user: User
}

struct RegisterRequest: Codable {
    let fullName: String
    let email: String
    let password: String
    var timezone: String = TimeZone.current.identifier
    var dateOfBirth: String?
    var gender: String?
    var country: String?
}

struct LoginRequest: Codable {
    let email: String
    let password: String
}

struct UpdateProfileRequest: Codable {
    let fullName: String
    var timezone: String
    var dateOfBirth: String?
    var gender: String?
    var country: String?
}
