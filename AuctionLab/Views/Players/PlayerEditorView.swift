//
//  PlayerEditorView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//


import SwiftUI

struct PlayerEditorView: View {
    enum Mode {
        case add
        case edit(existing: Player)
    }

    let mode: Mode
    let minBasePrice: Int
    let onSave: (Player) -> Void
    let onCancel: () -> Void

    @State private var name: String = ""
    @State private var basePriceText: String = "100"
    @State private var role: PlayerRole = .batter
    @State private var imageData: Data? = nil

    @State private var errorText: String?

    var body: some View {
        VStack(spacing: 16) {
            header

            HStack(spacing: 16) {
                photoCard
                    .frame(width: 220)

                form
            }

            if let errorText {
                Text(errorText)
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            footer
        }
        .padding(18)
        .frame(minWidth: 700, minHeight: 420)
        .onAppear {
            loadIfEditing()
        }
    }

    // MARK: - UI Parts

    private var header: some View {
        HStack {
            Text(title)
                .font(.system(size: 20, weight: .bold, design: .rounded))
            Spacer()
            Button("Cancel") { onCancel() }
                .keyboardShortcut(.cancelAction)
        }
    }

    private var photoCard: some View {
        VStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.10), lineWidth: 1)
                    )

                if let data = imageData, let img = NSImage(data: data) {
                    Image(nsImage: img)
                        .resizable()
                        .scaledToFill()
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "person.crop.square.fill")
                            .font(.system(size: 44, weight: .bold))
                            .foregroundStyle(.white.opacity(0.35))
                        Text("No Photo")
                            .foregroundStyle(.white.opacity(0.55))
                    }
                }
            }
            .frame(height: 260)

            Button {
                imageData = ImagePicker.pickImageData()
            } label: {
                Label("Choose Photo", systemImage: "photo")
            }
            .buttonStyle(.bordered)

            if imageData != nil {
                Button(role: .destructive) {
                    imageData = nil
                } label: {
                    Label("Remove", systemImage: "trash")
                }
                .buttonStyle(.bordered)
            }

            Spacer()
        }
    }

    private var form: some View {
        VStack(alignment: .leading, spacing: 14) {
            GroupBox("Basics") {
                VStack(alignment: .leading, spacing: 12) {

                    HStack {
                        Text("Name")
                            .frame(width: 90, alignment: .leading)
                        TextField("Player name", text: $name)
                            .textFieldStyle(.roundedBorder)
                    }

                    HStack {
                        Text("Base Price")
                            .frame(width: 90, alignment: .leading)
                        TextField("₹\(minBasePrice)+", text: $basePriceText)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 160)
                        Text("Min: ₹\(minBasePrice)")
                            .foregroundStyle(.secondary)
                        Spacer()
                    }

                    HStack {
                        Text("Role")
                            .frame(width: 90, alignment: .leading)
                        Picker("Role", selection: $role) {
                            ForEach(PlayerRole.allCases) { r in
                                Text(r.rawValue).tag(r)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                }
                .padding(.vertical, 6)
            }

            Spacer()
        }
    }

    private var footer: some View {
        HStack {
            Spacer()
            Button {
                save()
            } label: {
                Text("Save")
                    .fontWeight(.bold)
            }
            .buttonStyle(.borderedProminent)
            .keyboardShortcut(.defaultAction)
        }
    }

    // MARK: - Logic

    private var title: String {
        switch mode {
        case .add: return "Add Player"
        case .edit: return "Edit Player"
        }
    }

    private func loadIfEditing() {
        if case .edit(let p) = mode {
            name = p.name
            basePriceText = "\(p.basePrice)"
            role = p.role
            imageData = p.imageData
        }
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            errorText = "Name is required."
            return
        }

        let cleaned = basePriceText
            .replacingOccurrences(of: "₹", with: "")
            .replacingOccurrences(of: ",", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let base = Int(cleaned), base >= minBasePrice else {
            errorText = "Base price must be at least ₹\(minBasePrice)."
            return
        }

        let id: UUID = {
            switch mode {
            case .add: return UUID()
            case .edit(let p): return p.id
            }
        }()

        let player = Player(
            id: id,
            name: trimmed,
            basePrice: base,
            role: role,
            imageData: imageData
        )

        errorText = nil
        onSave(player)
    }
}
