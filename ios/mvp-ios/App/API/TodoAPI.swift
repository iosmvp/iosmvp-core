import Foundation

/// App-layer API — extend here for new backend routes (customer-owned).
final class TodoAPI {
    static let shared = TodoAPI()

    private init() {}

    func listTodos() async throws -> [Todo] {
        let token = try await AuthTokenProvider.shared.bearerToken()
        let data = try await APIClient.shared.request(path: "/todos", method: "GET", authorizationToken: token)
        do { return try JSONDecoder().decode([Todo].self, from: data) }
        catch { throw APIError.decodingError }
    }

    func createTodo(title: String) async throws -> Todo {
        let token = try await AuthTokenProvider.shared.bearerToken()
        let data = try await APIClient.shared.request(
            path: "/todos",
            method: "POST",
            authorizationToken: token,
            body: CreateTodoRequest(title: title)
        )
        do { return try JSONDecoder().decode(Todo.self, from: data) }
        catch { throw APIError.decodingError }
    }

    func updateTodo(id: String, title: String, done: Bool) async throws -> Todo {
        let token = try await AuthTokenProvider.shared.bearerToken()
        let data = try await APIClient.shared.request(
            path: "/todos/\(id)",
            method: "PUT",
            authorizationToken: token,
            body: UpdateTodoRequest(title: title, done: done)
        )
        do { return try JSONDecoder().decode(Todo.self, from: data) }
        catch { throw APIError.decodingError }
    }

    func patchTodo(id: String, title: String? = nil, done: Bool? = nil) async throws -> Todo {
        let token = try await AuthTokenProvider.shared.bearerToken()
        let data = try await APIClient.shared.request(
            path: "/todos/\(id)",
            method: "PATCH",
            authorizationToken: token,
            body: PatchTodoRequest(title: title, done: done)
        )
        do { return try JSONDecoder().decode(Todo.self, from: data) }
        catch { throw APIError.decodingError }
    }

    func deleteTodo(id: String) async throws {
        let token = try await AuthTokenProvider.shared.bearerToken()
        _ = try await APIClient.shared.request(path: "/todos/\(id)", method: "DELETE", authorizationToken: token)
    }
}
