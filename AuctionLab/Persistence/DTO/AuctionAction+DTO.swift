//
//  AuctionAction+DTO.swift
//  AuctionLab
//
//  Created by Mohammed Janish on 30/01/26.
//

import Foundation

extension AuctionAction {
    func toDTO() -> AuctionActionDTO {
        switch self {
        case .drawPlayer(let prevId, let prevBid, let prevLeader):
            return .drawPlayer(.init(previousPlayerId: prevId, previousBid: prevBid, previousLeader: prevLeader))

        case .placeBid(let ev):
            return .placeBid(ev.toDTO())

        case .finalizeSale(let pid, let tid, let price):
            return .finalizeSale(.init(playerId: pid, teamId: tid, price: price))

        case .markUnsold(let pid):
            return .markUnsold(.init(playerId: pid))
            
        case .setStage(previousPlayerId: let previousPlayerId, previousBid: let previousBid, previousLeader: let previousLeader, previousUnsoldPool: let previousUnsoldPool):
            return .setStage(.init(
                previousPlayerId: previousPlayerId,
                previousBid: previousBid,
                previousLeader: previousLeader,
                previousUnsoldPool: Array(previousUnsoldPool)
            ))
        }
    }
}

extension AuctionActionDTO {
    func toDomain() -> AuctionAction {
        switch self {
        case .drawPlayer(let payload):
            return .drawPlayer(previousPlayerId: payload.previousPlayerId,
                               previousBid: payload.previousBid,
                               previousLeader: payload.previousLeader)

        case .placeBid(let dto):
            return .placeBid(dto.toDomain())

        case .finalizeSale(let payload):
            return .finalizeSale(playerId: payload.playerId, teamId: payload.teamId, price: payload.price)

        case .markUnsold(let payload):
            return .markUnsold(playerId: payload.playerId)
        case .setStage(let payload):
            return .setStage(
                previousPlayerId: payload.previousPlayerId,
                previousBid: payload.previousBid,
                previousLeader: payload.previousLeader,
                previousUnsoldPool: Set(payload.previousUnsoldPool))
        }
    }
}

struct DrawPlayerPayloadDTO: Codable {
    var previousPlayerId: UUID?
    var previousBid: Int
    var previousLeader: UUID?
}

struct FinalizeSalePayloadDTO: Codable {
    var playerId: UUID
    var teamId: UUID
    var price: Int
}

struct MarkUnsoldPayloadDTO: Codable {
    var playerId: UUID
}

struct SetStagePayloadDTO: Codable {
    let previousPlayerId: UUID?
    let previousBid: Int
    let previousLeader: UUID?
    let previousUnsoldPool: [UUID]   // store as array for easy Codable
}
