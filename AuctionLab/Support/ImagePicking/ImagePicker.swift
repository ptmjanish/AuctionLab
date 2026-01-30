//
//  ImagePicker.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//


import AppKit
internal import UniformTypeIdentifiers

enum ImagePicker {
    static func pickImageData() -> Data? {
        let panel = NSOpenPanel()
        panel.title = "Choose Player Photo"
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.png, .jpeg, .heic, .tiff]

        let response = panel.runModal()
        guard response == .OK, let url = panel.url else { return nil }

        return try? Data(contentsOf: url)
    }
}
