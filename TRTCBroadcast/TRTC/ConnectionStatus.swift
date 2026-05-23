//
//  ConnectionStatus.swift
//  TRTCBroadcast
//
//  Created by iOSBhadresh on 23/05/26.
//

import Foundation

enum TRTCConnectionStatus {
    case connecting
    case connected
    case disconnected
    case reconnecting
    case failed(Error?)
}
