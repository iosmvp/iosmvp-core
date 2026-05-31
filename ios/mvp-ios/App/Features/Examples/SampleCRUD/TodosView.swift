import SwiftUI

struct TodosView: View {
    @StateObject private var viewModel = TodosViewModel()
    @StateObject private var network = NetworkMonitor.shared
    @State private var editTitle: String = ""

    var body: some View {
        NavigationStack {
            List {
                    Section {
                        addField
                            .listRowInsets(EdgeInsets(top: 10, leading: 0, bottom: 10, trailing: 0))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }

                    Section {
                        if viewModel.isLoading {
                            HStack {
                                Spacer()
                                ProgressView()
                                Spacer()
                            }
                            .padding(.vertical, 24)
                            .listRowBackground(Color.clear)
                        } else if viewModel.todos.isEmpty {
                            emptyState
                                .listRowInsets(EdgeInsets())
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                        } else {
                            ForEach(viewModel.todos) { todo in
                                TodoRowView(
                                    todo: todo,
                                    onToggle: { Task { await viewModel.toggleDone(todo) } },
                                    onEdit: {
                                        viewModel.startEdit(todo)
                                        editTitle = todo.title
                                    },
                                    onDelete: { Task { await viewModel.delete(todo) } }
                                )
                            }
                        }
                    } header: {
                        todoSectionHeader
                    } footer: {
                        if let error = viewModel.errorText {
                            errorBanner(error)
                        }
                    }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .safeAreaInset(edge: .top, spacing: 0) {
                if !network.isOnline {
                    offlineBanner
                        .padding(.top, 8)
                        .padding(.bottom, 4)
                }
            }
            .navigationTitle("Todos")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await viewModel.load() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .rotationEffect(.degrees(viewModel.isLoading ? 360 : 0))
                            .animation(
                                viewModel.isLoading
                                    ? .linear(duration: 0.8).repeatForever(autoreverses: false)
                                    : .default,
                                value: viewModel.isLoading
                            )
                    }
                }
            }
            .task { await viewModel.load() }
            .animation(.spring(response: 0.35, dampingFraction: 0.9), value: network.isOnline)
            .sheet(item: $viewModel.editingTodo) { _ in
                editSheet
            }
        }
    }

    // MARK: - Add field

    private var addField: some View {
        HStack(spacing: 12) {
            Image(systemName: "plus.circle.fill")
                .font(.system(size: 22))
                .foregroundStyle(
                    network.isOnline
                        ? Color.accentColor
                        : Color(.tertiaryLabel)
                )

            TextField("Add a todo…", text: $viewModel.newTodoTitle)
                .textInputAutocapitalization(.sentences)
                .submitLabel(.done)
                .onSubmit {
                    guard network.isOnline else { return }
                    Task { await viewModel.add() }
                }

            if viewModel.isAdding {
                ProgressView()
                    .controlSize(.small)
            }
        }
        .padding(14)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color(.separator).opacity(0.4), lineWidth: 0.5)
        )
        .disabled(!network.isOnline || viewModel.isAdding)
    }

    private var todoSectionHeader: some View {
        HStack {
            Text("My Todos")
            Spacer()
            Text("\(viewModel.todos.count)")
                .foregroundStyle(.tertiary)
        }
        .textCase(.uppercase)
        .font(.footnote.weight(.semibold))
        .foregroundStyle(.secondary)
    }

    private func errorBanner(_ error: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
            Text(error)
        }
        .font(.subheadline)
        .foregroundStyle(.red)
        .padding(.top, 4)
    }

    // MARK: - Empty state

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.circle.badge.plus")
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(.tertiary)
            VStack(spacing: 4) {
                Text("No todos yet")
                    .font(.headline)
                Text("Use the field above to add your first one.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
    }

    // MARK: - Offline banner

    private var offlineBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "wifi.slash")
                .font(.subheadline.weight(.semibold))
            Text("You're offline — changes are paused")
                .font(.subheadline.weight(.medium))
        }
        .foregroundStyle(Color(.systemBackground))
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color(.label))
        .clipShape(Capsule())
        .padding(.horizontal, 20)
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    // MARK: - Edit sheet

    private var editSheet: some View {
        NavigationStack {
            VStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Title")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                        .tracking(0.5)

                    TextField("Todo title", text: $editTitle)
                        .padding(14)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                Button {
                    Task { await viewModel.saveEdit(newTitle: editTitle) }
                } label: {
                    Group {
                        if viewModel.isSaving {
                            ProgressView()
                        } else {
                            Text("Save changes")
                                .font(.headline)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(
                    editTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    || viewModel.isSaving
                    || !network.isOnline
                )

                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("Edit Todo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { viewModel.editingTodo = nil }
                }
            }
        }
    }
}

#Preview {
    TodosView()
}
