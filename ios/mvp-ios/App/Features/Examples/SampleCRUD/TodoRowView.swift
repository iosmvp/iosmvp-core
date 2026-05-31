import SwiftUI

struct TodoRowView: View {
    let todo: Todo
    let onToggle: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Button(action: onToggle) {
                Image(systemName: todo.done ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(todo.done ? .green : Color(.tertiaryLabel))
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: todo.done)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 3) {
                Text(todo.title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(todo.done ? .secondary : .primary)
                    .strikethrough(todo.done, color: .secondary)
                    .animation(.spring(response: 0.28, dampingFraction: 0.9), value: todo.done)

                Text(relativeDate(from: todo.createdAt))
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            Spacer(minLength: 0)

            if !todo.done {
                Text("Open")
                    .font(.caption.weight(.medium))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.orange.opacity(0.12))
                    .foregroundStyle(.orange)
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, 2)
        .contentShape(Rectangle())
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
            Button(action: onEdit) {
                Label("Edit", systemImage: "pencil")
            }
            .tint(.blue)
        }
    }

    private func relativeDate(from iso: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let date = formatter.date(from: iso)
            ?? ISO8601DateFormatter().date(from: iso) else { return iso }
        let relative = RelativeDateTimeFormatter()
        relative.unitsStyle = .abbreviated
        return relative.localizedString(for: date, relativeTo: .now)
    }
}

#Preview {
    List {
        TodoRowView(
            todo: Todo(id: "1", title: "Ship MVP", done: false, createdAt: "2026-05-26T12:00:00Z"),
            onToggle: {},
            onEdit: {},
            onDelete: {}
        )
    }
}
