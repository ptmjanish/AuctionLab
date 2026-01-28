//
//  OwnerEntryView.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/07/25.
//

import SwiftUI

import SwiftUI

struct OwnerEntryView: View {
    @EnvironmentObject var viewModel: PlayerManagerViewModel
    @State private var name = ""
    @State private var image: UIImage?
    @State private var showImagePicker = false

    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        Form {
            Section(header: Text("Owner Info")) {
                HStack(spacing: 16) {
                    ZStack(alignment: .bottomTrailing) {
                        if let image = image {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 64, height: 64)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color.gray, lineWidth: 1))
                        } else {
                            Circle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 64, height: 64)
                                .overlay(
                                    Image(systemName: "person.crop.circle")
                                        .font(.system(size: 32))
                                        .foregroundColor(.gray)
                                )
                        }

                        Button(action: {
                            showImagePicker = true
                        }) {
                            Image(systemName: "camera.fill")
                                .foregroundColor(.blue)
                                .background(Color.white)
                                .clipShape(Circle())
                        }
                        .offset(x: 5, y: 5)
                    }

                    TextField("Enter owner name", text: $name)
                        .textFieldStyle(.roundedBorder)
                }
                .padding(.vertical, 8)
            }

            Section {
                Button(action: {
                    viewModel.addPlayer(name: name, image: image, isOwner: true)
                    presentationMode.wrappedValue.dismiss()
                }) {
                    Text("Done")
                        .frame(maxWidth: .infinity)
                }
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .navigationTitle("Add Team Owner")
        .sheet(isPresented: $showImagePicker) {
            ImagePickerView(image: $image)
        }
    }
}





//#Preview {
//    OwnerEntryView(playerManager: PlayerManagerViewModel())
//}
