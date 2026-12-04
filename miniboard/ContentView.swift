//
//  ContentView.swift
//  miniboard
//
//  Created by Hongwei Liu on 12/4/26.
//

import SwiftUI

enum KanbanColumn: String, Codable {
    case plan = "Plan"
    case doing = "Doing"
}

struct TaskItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var column: KanbanColumn
}

struct ContentView: View {
    @State private var tasks: [TaskItem] = []
    @State private var newTaskTitle = ""
    @State private var isTargetedPlan = false
    @State private var isTargetedDoing = false

    private let storageKey = "miniboard_tasks"

    var body: some View {
        VStack(spacing: 12) {
            // Top input bar
            HStack(spacing: 8) {
                TextField("Add a new task to Plan...", text: $newTaskTitle)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.primary.opacity(0.08))
                    .cornerRadius(8)
                    .onSubmit(addTask)

                Button(action: addTask) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                }
                .buttonStyle(.plain)
                .disabled(newTaskTitle.trimmingCharacters(in: .whitespaces).isEmpty)
            }

            // Two-column Kanban board
            HStack(spacing: 12) {
                columnView(title: "Plan", column: .plan, isTargeted: $isTargetedPlan)
                columnView(title: "Doing", column: .doing, isTargeted: $isTargetedDoing)
            }
        }
        .padding(14)
        .frame(width: 440, height: 340)
        .onAppear(perform: loadTasks)
    }

    @ViewBuilder
    private func columnView(title: String, column: KanbanColumn, isTargeted: Binding<Bool>) -> some View {
        let columnTasks = tasks.filter { $0.column == column }
        let headerColor = column == .plan ? Color.red.opacity(0.85) : Color.green.opacity(0.85)

        VStack(alignment: .leading, spacing: 8) {
            // Column header (Red for Plan / Green for Doing)
            HStack {
                Text(title)
                    .font(.headline)
                Spacer()
                Text("\(columnTasks.count)")
                    .font(.caption.bold())
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(Color.white.opacity(0.25))
                    .clipShape(Capsule())
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(headerColor)
            .cornerRadius(8)

            // Task list
            ScrollView {
                VStack(spacing: 6) {
                    ForEach(columnTasks) { task in
                        HStack {
                            Text(task.title)
                                .font(.subheadline)
                                .lineLimit(2)
                            Spacer()
                            Button {
                                deleteTask(task)
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(8)
                        .background(Color(nsColor: .controlBackgroundColor).opacity(0.85))
                        .cornerRadius(8)
                        // Enable drag-and-drop
                        .draggable(task.id.uuidString)
                    }
                }
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(isTargeted.wrappedValue ? Color.accentColor.opacity(0.15) : Color.primary.opacity(0.05))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isTargeted.wrappedValue ? Color.accentColor : Color.clear, lineWidth: 1.5)
        )
        // Drop target handling
        .dropDestination(for: String.self) { droppedIDs, _ in
            guard let idString = droppedIDs.first,
                  let uuid = UUID(uuidString: idString),
                  let index = tasks.firstIndex(where: { $0.id == uuid }) else {
                return false
            }
            withAnimation(.spring()) {
                tasks[index].column = column
            }
            saveTasks()
            return true
        } isTargeted: { targeted in
            isTargeted.wrappedValue = targeted
        }
    }

    private func addTask() {
        let trimmed = newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        tasks.append(TaskItem(title: trimmed, column: .plan))
        newTaskTitle = ""
        saveTasks()
    }

    private func deleteTask(_ task: TaskItem) {
        tasks.removeAll { $0.id == task.id }
        saveTasks()
    }

    private func saveTasks() {
        if let data = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func loadTasks() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let saved = try? JSONDecoder().decode([TaskItem].self, from: data) else {
            return
        }
        tasks = saved
    }
}
