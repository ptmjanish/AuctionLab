//
//  AddPlayerOwnerView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/07/25.
//

import SwiftUI
import SwiftData

struct AddPlayerOwnerView: View {
    @EnvironmentObject var viewModel: PlayerManagerViewModel
    var modelContext: ModelContext

    @State private var name = ""
    @State private var teamName = ""
    @State private var image: UIImage?
    @State private var isOwner = false
    @State private var showImagePicker = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Auction Lab")
                    .font(.largeTitle)
                    .bold()
                    .padding(.top)

                Group {
                    Text("Player Name")
                        .bold()

                    TextField("Enter player's name", text: $name)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(16)

                    Text("Player Image")
                        .bold()

                    Button(action: { showImagePicker = true }) {
                        if let image = image {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 100, height: 100)
                                .clipShape(Circle())
                        } else {
                            Circle()
                                .fill(Color(.systemGray5))
                                .frame(width: 100, height: 100)
                                .overlay(Image(systemName: "plus").font(.largeTitle).foregroundColor(.gray))
                        }
                    }
                }

                Toggle("Is Owner?", isOn: $isOwner)

                if isOwner {
                    Text("Team Name")
                        .bold()

                    TextField("Enter team name", text: $teamName)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(16)
                }

                Button(action: {
                    let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !trimmedName.isEmpty {
                        viewModel.addPlayer(
                            name: trimmedName,
                            image: image,
                            isOwner: isOwner,
                            teamName: isOwner ? teamName : nil
                        )
                        name = ""
                        image = nil
                        teamName = ""
                        isOwner = false
                    }
                }) {
                    Text("Submit")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(20)
                }
                .padding(.top)

                Text("Previously Entered Players")
                    .font(.headline)
                    .padding(.top)

                VStack(spacing: 16) {
                    ForEach(viewModel.playersOnly()) { player in
                        HStack(spacing: 12) {
                            if let img = player.image {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 50, height: 50)
                                    .clipShape(Circle())
                            } else {
                                Circle()
                                    .fill(Color(.systemGray5))
                                    .frame(width: 50, height: 50)
                                    .overlay(Image(systemName: "person.fill"))
                            }

                            Text(player.name)
                                .font(.body)

                            Spacer()
                        }
                        .padding()
                        .cornerRadius(20)
                        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                    }
                }
                .padding(.bottom)
            }
            .padding()
        }.onAppear {
            viewModel.setModelContext(modelContext)
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePickerView(image: $image)
        }
    }
}





//#Preview {
//    PlayerEntryView(playerManager: PlayerManagerViewModel())
//}
