import Foundation
import Combine
import SwiftUI

@MainActor
final class TodosViewModel: ObservableObject {
    @Published var todos: [Todo] = []
    @Published var newTodoTitle = ""
    @Published var isLoading = false
    @Published var isAdding = false
    @Published var errorText: String?
    @Published var editingTodo: Todo?
    @Published var isSaving = false

    func load() async {
        isLoading = true
        errorText = nil
        defer { isLoading = false }

        do {
            todos = try await TodoAPI.shared.listTodos()
        } catch {
            await handleAPIError(error)
        }
    }

    func add() async {
        let title = newTodoTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }

        isAdding = true
        errorText = nil
        defer { isAdding = false }

        do {
            let created = try await TodoAPI.shared.createTodo(title: title)
            withAnimation(.spring(response: 0.32, dampingFraction: 0.9)) {
                todos.insert(created, at: 0)
                newTodoTitle = ""
            }
            Haptics.notify(.success)
        } catch {
            errorText = error.userFacingMessage
            Haptics.notify(.error)
        }
    }

    func toggleDone(_ todo: Todo) async {
        guard let idx = todos.firstIndex(where: { $0.id == todo.id }) else { return }
        let newValue = !todo.done

        withAnimation(.spring(response: 0.28, dampingFraction: 0.9)) {
            todos[idx] = Todo(id: todo.id, title: todo.title, done: newValue, createdAt: todo.createdAt)
        }
        Haptics.impact(.light)

        do {
            let updated = try await TodoAPI.shared.patchTodo(id: todo.id, done: newValue)
            if let freshIdx = todos.firstIndex(where: { $0.id == updated.id }) {
                todos[freshIdx] = updated
            }
        } catch {
            // revert
            if let revertIdx = todos.firstIndex(where: { $0.id == todo.id }) {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.9)) {
                    todos[revertIdx] = todo
                }
            }
            errorText = error.userFacingMessage
            Haptics.notify(.error)
        }
    }

    func startEdit(_ todo: Todo) {
        editingTodo = todo
        Haptics.impact(.medium)
    }

    func saveEdit(newTitle: String) async {
        guard let todo = editingTodo else { return }
        let title = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }

        isSaving = true
        defer { isSaving = false }

        do {
            let updated = try await TodoAPI.shared.patchTodo(id: todo.id, title: title)
            if let idx = todos.firstIndex(where: { $0.id == updated.id }) {
                withAnimation(.spring(response: 0.32, dampingFraction: 0.9)) {
                    todos[idx] = updated
                }
            }
            editingTodo = nil
            Haptics.notify(.success)
        } catch {
            errorText = error.userFacingMessage
            Haptics.notify(.error)
        }
    }

    func delete(_ todo: Todo) async {
        guard let idx = todos.firstIndex(where: { $0.id == todo.id }) else { return }
        withAnimation(.spring(response: 0.28, dampingFraction: 0.9)) {
            _ = todos.remove(at: idx)
        }
        Haptics.impact(.light)

        do {
            try await TodoAPI.shared.deleteTodo(id: todo.id)
            Haptics.notify(.success)
        } catch {
            // restore
            withAnimation(.spring(response: 0.28, dampingFraction: 0.9)) {
                todos.insert(todo, at: min(idx, todos.count))
            }
            errorText = error.userFacingMessage
            Haptics.notify(.error)
        }
    }

    private func handleAPIError(_ error: Error) async {
        if case APIError.unauthorized = error {
            await AuthService.shared.handleUnauthorizedSession()
        }
        errorText = error.userFacingMessage
    }
}

