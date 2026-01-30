//
//  AuctionStateDTO.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 30/01/26.
//


import Foundation

struct AuctionStateDTO: Codable {
    var currentPlayerId: UUID?
    var currentBid: Int
    var leadingTeamId: UUID?
    var unsoldPool: [UUID]
    var actionHistory: [AuctionActionDTO]
}

struct BidEventDTO: Codable {
    var playerId: UUID
    var teamId: UUID
    var previousBid: Int
    var newBid: Int
    var previousLeader: UUID?
}

enum AuctionActionDTO: Codable {
    case setStage(SetStagePayloadDTO)
    case drawPlayer(DrawPlayerPayloadDTO)
    case placeBid(BidEventDTO)
    case finalizeSale(FinalizeSalePayloadDTO)
    case markUnsold(MarkUnsoldPayloadDTO)

    enum CodingKeys: String, CodingKey { case type, payload }
    enum ActionType: String, Codable { case setStage, drawPlayer, placeBid, finalizeSale, markUnsold }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        switch self {
        case .drawPlayer(let payload):
            try container.encode(ActionType.drawPlayer, forKey: .type)
            try container.encode(payload, forKey: .payload)

        case .placeBid(let ev):
            try container.encode(ActionType.placeBid, forKey: .type)
            try container.encode(ev, forKey: .payload)

        case .finalizeSale(let payload):
            try container.encode(ActionType.finalizeSale, forKey: .type)
            try container.encode(payload, forKey: .payload)

        case .markUnsold(let payload):
            try container.encode(ActionType.markUnsold, forKey: .type)
            try container.encode(payload, forKey: .payload)
        case .setStage(let payload):
            try container.encode(ActionType.setStage, forKey: .type)
            try container.encode(payload, forKey: .payload)
        }
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(ActionType.self, forKey: .type)

        switch type {
        case .drawPlayer:
            self = .drawPlayer(try container.decode(DrawPlayerPayloadDTO.self, forKey: .payload))
        case .placeBid:
            self = .placeBid(try container.decode(BidEventDTO.self, forKey: .payload))
        case .finalizeSale:
            self = .finalizeSale(try container.decode(FinalizeSalePayloadDTO.self, forKey: .payload))
        case .markUnsold:
            self = .markUnsold(try container.decode(MarkUnsoldPayloadDTO.self, forKey: .payload))
        case .setStage:
            self = .setStage(try container.decode(SetStagePayloadDTO.self, forKey: .payload))
        }
    }
}


struct AnyCodable: Codable {
    var value: Any

    init(_ value: Any) { self.value = value }

    var stringValue: String? { value as? String }
    var intValue: Int? { value as? Int }

    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let s = try? c.decode(String.self) { value = s; return }
        if let i = try? c.decode(Int.self) { value = i; return }
        if let b = try? c.decode(Bool.self) { value = b; return }
        if let d = try? c.decode(Double.self) { value = d; return }
        if c.decodeNil() { value = NSNull(); return }
        throw DecodingError.typeMismatch(AnyCodable.self, .init(codingPath: decoder.codingPath, debugDescription: "Unsupported"))
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch value {
        case let s as String: try c.encode(s)
        case let i as Int: try c.encode(i)
        case let b as Bool: try c.encode(b)
        case let d as Double: try c.encode(d)
        case is NSNull: try c.encodeNil()
        default:
            throw EncodingError.invalidValue(value, .init(codingPath: encoder.codingPath, debugDescription: "Unsupported"))
        }
    }
}
