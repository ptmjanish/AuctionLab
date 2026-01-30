//
//  WindowRoute.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 29/01/26.
//


import Foundation

enum WindowRoute: Hashable, Codable {
    case teams(UUID)
    case players(UUID)
    case auction(UUID)
}
