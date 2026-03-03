//
//  NewWindowView.swift
//  Trace
//
//  Created by Hemant chhabria on 17/02/26.
//

import SwiftUI
import AppKit

struct NewWindowView: View {
    @State var note: Note
    var onClose: () -> Void
    var onPinToggle: (Bool) -> Void
    var onUpdate: (Note) -> Void

    private enum FocusField: Hashable {
        case title
        case newTask
    }

    @State private var newTaskTitle: String = ""
    @FocusState private var focusedField: FocusField?
    @State private var lastSubmittedTitle: String = ""
    @State private var lastSubmittedAt: Date = .distantPast

    private let handwritingFontCandidates = [
        "Caveat",
        "Noteworthy"
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            Divider().overlay(Color.black.opacity(0.12))
            taskEntry
            taskList
            footer
        }
        .padding(20)
        .background(noteSurface)
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.black.opacity(0.18), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.28), radius: 14, y: 8)
        .onAppear {
            focusedField = .title
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                TextField("Note Title", text: $note.title)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(insetSurface)
                    .font(handwritingFont(24))
                    .focused($focusedField, equals: .title)
                    .onSubmit(commitTitleAndMoveFocus)
                    .frame(maxWidth: .infinity)

                Picker("Account", selection: $note.account) {
                    ForEach(AccountType.allCases) { account in
                        Text(account.rawValue).tag(account)
                    }
                }
                .pickerStyle(.menu)
                .frame(width: 170, alignment: .leading)
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(insetSurface)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .onChange(of: note.account) { _, _ in
                    onUpdate(note)
                }
            }

            HStack(spacing: 10) {
                Picker("Texture", selection: $note.texture) {
                    ForEach(TextureType.allCases) { texture in
                        Text(texture.rawValue).tag(texture)
                    }
                }
                .pickerStyle(.menu)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(insetSurface)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .onChange(of: note.texture) { _, _ in
                    onUpdate(note)
                }

                Toggle(isOn: Binding(get: { note.isPinned }, set: { newValue in
                    note.isPinned = newValue
                    onPinToggle(newValue)
                    onUpdate(note)
                })) {
                    Image(systemName: note.isPinned ? "pin.fill" : "pin")
                }
                .toggleStyle(.button)
                .tint(Color(red: 0.50, green: 0.35, blue: 0.20))
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(insetSurface)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .help(note.isPinned ? "Unpin" : "Pin")

                Button(role: .destructive) {
                    onClose()
                } label: {
                    Label("Archive", systemImage: "archivebox")
                        .labelStyle(.titleAndIcon)
                        .font(.system(size: 14, weight: .semibold, design: .serif))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color(red: 0.78, green: 0.50, blue: 0.34), Color(red: 0.66, green: 0.39, blue: 0.25)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                )
                .foregroundStyle(Color(red: 0.19, green: 0.10, blue: 0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color.black.opacity(0.18), lineWidth: 0.7)
                )
                .shadow(color: .black.opacity(0.16), radius: 3, y: 2)
            }
        }
    }

    private var taskEntry: some View {
        HStack(alignment: .bottom, spacing: 10) {
            TextField("Add a task", text: $newTaskTitle, axis: .vertical)
                .textFieldStyle(.plain)
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(insetSurface)
                .font(handwritingFont(20))
                .lineLimit(1...4)
                .focused($focusedField, equals: .newTask)
                .onSubmit(addTask)

            Button(action: addTask) {
                Label("Add", systemImage: "plus")
            }
            .buttonStyle(.plain)
            .font(.system(size: 14, weight: .semibold, design: .serif))
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.88, green: 0.78, blue: 0.58), Color(red: 0.77, green: 0.64, blue: 0.43)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(Color.black.opacity(0.2), lineWidth: 0.7)
            )
            .foregroundStyle(Color(red: 0.23, green: 0.14, blue: 0.07))
            .disabled(newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
    }

    private var taskList: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 10) {
                ForEach($note.tasks) { $task in
                    TaskRow(task: $task, rowFont: handwritingFont(20), rowBackground: taskRowSurface, onToggle: {
                        task.isCompleted.toggle()
                        onUpdate(note)
                    })
                    .contextMenu {
                        Button(task.isCompleted ? "Mark Incomplete" : "Mark Complete") {
                            task.isCompleted.toggle()
                            onUpdate(note)
                        }
                        Button("Delete", role: .destructive) {
                            deleteTask(task.id)
                        }
                    }
                }
            }
        }
    }

    private var footer: some View {
        HStack {
            Text(note.progressSummary)
                .font(.system(size: 12, weight: .medium, design: .serif))
                .foregroundStyle(Color(red: 0.35, green: 0.25, blue: 0.16))
            Spacer()
            Text(note.updatedAt, style: .time)
                .font(.footnote.monospacedDigit())
                .foregroundStyle(Color(red: 0.50, green: 0.38, blue: 0.27))
        }
        .padding(.top, 4)
    }

    private var noteSurface: some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(textureGradient)
            .overlay(grainOverlay)
    }

    private var insetSurface: some View {
        RoundedRectangle(cornerRadius: 10, style: .continuous)
            .fill(Color.white.opacity(0.28))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(Color.black.opacity(0.12), lineWidth: 0.6)
            )
            .shadow(color: .white.opacity(0.45), radius: 0, x: 0, y: 1)
            .shadow(color: .black.opacity(0.09), radius: 2, y: 1)
    }

    private var taskRowSurface: some View {
        RoundedRectangle(cornerRadius: 10, style: .continuous)
            .fill(Color.white.opacity(0.18))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(Color.black.opacity(0.10), lineWidth: 0.6)
            )
    }

    private var textureGradient: LinearGradient {
        switch note.texture {
        case .matte:
            return LinearGradient(
                colors: [Color(red: 0.90, green: 0.83, blue: 0.72), Color(red: 0.84, green: 0.75, blue: 0.62)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .neon:
            return LinearGradient(
                colors: [Color(red: 0.98, green: 0.91, blue: 0.53), Color(red: 0.92, green: 0.77, blue: 0.37)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .recycled:
            return LinearGradient(
                colors: [Color(red: 0.81, green: 0.73, blue: 0.60), Color(red: 0.72, green: 0.63, blue: 0.49)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .vellum:
            return LinearGradient(
                colors: [Color(red: 0.95, green: 0.89, blue: 0.76), Color(red: 0.89, green: 0.82, blue: 0.69)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    private var grainOverlay: some View {
        ZStack {
            LinearGradient(
                colors: [Color.white.opacity(0.14), Color.clear, Color.black.opacity(0.10)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [Color.black.opacity(0.03), Color.clear, Color.black.opacity(0.04)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
        }
        .blendMode(.multiply)
        .allowsHitTesting(false)
    }

    private func handwritingFont(_ size: CGFloat) -> Font {
        for candidate in handwritingFontCandidates {
            if NSFont(name: candidate, size: size) != nil {
                return .custom(candidate, size: size)
            }
        }
        return .system(size: size)
    }

    private func autoCapitalize(_ text: String) -> String {
        text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .localizedCapitalized
    }

    private func commitTitleAndMoveFocus() {
        note.title = autoCapitalize(note.title)
        if note.title.isEmpty {
            note.title = "New Note"
        }
        onUpdate(note)

        newTaskTitle = ""
        resetTaskFieldAndRefocus()
    }

    private func addTask() {
        let raw = newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !raw.isEmpty else {
            resetTaskFieldAndRefocus()
            return
        }

        let title = autoCapitalize(raw)
        let now = Date()
        if title == lastSubmittedTitle && now.timeIntervalSince(lastSubmittedAt) < 0.35 {
            newTaskTitle = ""
            resetTaskFieldAndRefocus()
            return
        }

        note.tasks.append(TaskItem(title: title))
        lastSubmittedTitle = title
        lastSubmittedAt = now
        newTaskTitle = ""
        onUpdate(note)
        resetTaskFieldAndRefocus()
    }

    private func resetTaskFieldAndRefocus() {
        DispatchQueue.main.async {
            focusedField = .newTask
        }
    }

    private func deleteTask(_ id: UUID) {
        note.tasks.removeAll { $0.id == id }
        onUpdate(note)
    }
}

private struct TaskRow<RowBackground: View>: View {
    @Binding var task: TaskItem
    let rowFont: Font
    let rowBackground: RowBackground
    let onToggle: () -> Void

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Button(action: onToggle) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(task.isCompleted ? Color(red: 0.29, green: 0.51, blue: 0.30) : Color(red: 0.43, green: 0.35, blue: 0.25))
            }
            .buttonStyle(.plain)

            Text(task.title)
                .strikethrough(task.isCompleted)
                .foregroundStyle(Color(red: 0.24, green: 0.15, blue: 0.09))
                .font(rowFont)

            Spacer()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(rowBackground)
    }
}

#Preview {
    NewWindowView(note: Note(account: .work, title: "MVP Plan", tasks: [TaskItem(title: "Sketch UI"), TaskItem(title: "Implement Windows", isCompleted: true)]), onClose: {}, onPinToggle: { _ in }, onUpdate: { _ in })
        .frame(width: 520, height: 520)
        .padding()
}
