import Foundation

struct Todo: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let done: Bool
    let createdAt: String
}

struct CreateTodoRequest: Codable {
    let title: String
}

struct UpdateTodoRequest: Codable {
    let title: String
    let done: Bool
}

struct PatchTodoRequest: Codable {
    let title: String?
    let done: Bool?
}

