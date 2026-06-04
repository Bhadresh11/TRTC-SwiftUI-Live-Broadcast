//
//  MultiStreamTRTCManager.swift
//  TRTCBroadcast
//
//  Created by iOSBhadresh on 03/06/26.
//

import Foundation
import UIKit
import TXLiteAVSDK_TRTC

final class MultiStreamTRTCManager: NSObject {

    static let shared = MultiStreamTRTCManager()

    private let trtcCloud = TRTCCloud.sharedInstance()

    /// userId -> UIView mapping
    private var streamViews: [String: UIView] = [:]

    /// currently active streams
    private var activeUsers: Set<String> = []

    private override init() {
        super.init()
        trtcCloud.addDelegate(self)
        trtcCloud.muteAllRemoteAudio(true)
    }

    deinit {
        trtcCloud.removeDelegate(self)
    }

    // MARK: - Join Room

    func enterRoom(
        userId: String,
        userSig: String,
        roomId: String,
        sdkAppId: UInt32,
        completion: ((Bool) -> Void)? = nil
    ) {

        let params = TRTCParams()
        params.sdkAppId = sdkAppId
        params.userId = userId
        params.userSig = userSig
        params.strRoomId = roomId
        params.role = .audience

        trtcCloud.enterRoom(params, appScene: .LIVE)

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            completion?(true)
        }
    }

    // MARK: - Leave Room

    func exitRoom() {

        for userId in activeUsers {
            trtcCloud.stopRemoteView(
                userId,
                streamType: .big
            )
        }

        activeUsers.removeAll()
        streamViews.removeAll()

        trtcCloud.exitRoom()
    }

    // MARK: - Bind Stream

    func bindStream(
        userId: String,
        to view: UIView
    ) {

        streamViews[userId] = view

        if activeUsers.contains(userId) {
            trtcCloud.startRemoteView(
                userId,
                streamType: .big,
                view: view
            )
        }
    }

    func unbindStream(userId: String) {

        trtcCloud.stopRemoteView(
            userId,
            streamType: .big
        )

        streamViews.removeValue(forKey: userId)
    }
}

// MARK: - TRTC Delegate

extension MultiStreamTRTCManager: TRTCCloudDelegate {

    func onUserVideoAvailable(
        _ userId: String,
        available: Bool
    ) {

        if available {

            activeUsers.insert(userId)

            guard let view = streamViews[userId] else {
                print("No view mapped for \(userId)")
                return
            }

            trtcCloud.startRemoteView(
                userId,
                streamType: .big,
                view: view
            )

            print("Started stream: \(userId)")

        } else {

            activeUsers.remove(userId)

            trtcCloud.stopRemoteView(
                userId,
                streamType: .big
            )

            print("Stopped stream: \(userId)")
        }
    }

    func onFirstVideoFrame(
        _ userId: String,
        streamType: TRTCVideoStreamType,
        width: Int32,
        height: Int32
    ) {

        print(
            "First frame from \(userId) " +
            "\(width)x\(height)"
        )
    }
}
