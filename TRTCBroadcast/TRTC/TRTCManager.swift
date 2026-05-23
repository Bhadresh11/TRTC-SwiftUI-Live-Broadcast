//
//  TRTCManager.swift
//  TRTCBroadcast
//
//  Created by iOSBhadresh on 23/05/26.
//

import Foundation
import UIKit
import TXLiteAVSDK_TRTC
import AVFoundation

final class TRTCManager: NSObject {

    static let shared = TRTCManager()

    private let trtcCloud = TRTCCloud.sharedInstance()

    private weak var localView: UIView?
    private weak var remoteView: UIView?

    private var currentRoomId: String?
    private var currentUserId: String?

    var statusHandler: ((TRTCConnectionStatus) -> Void)?

    private override init() {
        super.init()
        
        trtcCloud.addDelegate(self)
        
        TXLiveBase.setConsoleEnabled(false)
        
//        TXLiveBase.setLogLevel(.LOG_LEVEL_DEBUG)
        
        print("🚀 TRTCManager initialized")
    }

    deinit {
        TRTCCloud.destroySharedInstance()
    }

    // MARK: - Broadcaster

    func startBroadcast(
        userId: String,
        userSig: String,
        roomId: String,
        sdkAppId: UInt32,
        localView: UIView
    ) {

        requestPermissions { granted in

            guard granted else {

                print("❌ Permission denied")

                return
            }

            self.localView = localView

            let params = TRTCParams()

            params.sdkAppId = sdkAppId
            params.userId = userId
            params.userSig = userSig
            params.strRoomId = roomId

            params.role = .anchor

            print("""
            ===== ENTER ROOM =====
            sdkAppId=\(sdkAppId)
            user=\(userId)
            room=\(roomId)
            role=anchor
            ======================
            """)

            self.trtcCloud.enterRoom(
                params,
                appScene: .LIVE
            )

            self.statusHandler?(
                .connecting
            )
        }
    }

    private func requestPermissions(
        completion: @escaping (Bool)->Void
    ) {

        AVCaptureDevice.requestAccess(
            for: .video
        ) { camera in

            AVCaptureDevice.requestAccess(
                for: .audio
            ) { mic in

                DispatchQueue.main.async {

                    print("📷 Camera: \(camera)")
                    print("🎤 Mic: \(mic)")

                    completion(
                        camera && mic
                    )
                }
            }
        }
    }
    // MARK: - Audience

    func joinBroadcast(
        userId: String,
        userSig: String,
        roomId: String,
        sdkAppId: UInt32,
        remoteView: UIView
    ) {

        self.remoteView = remoteView

        let params = TRTCParams()

        params.sdkAppId = sdkAppId
        params.userId = userId
        params.userSig = userSig
        params.strRoomId = roomId

        params.role = .audience

        currentUserId = userId
        currentRoomId = roomId

        statusHandler?(.connecting)

        trtcCloud.enterRoom(
            params,
            appScene: .LIVE
        )
    }

    // MARK: - Exit

    func leaveRoom() {

        trtcCloud.stopLocalPreview()

        trtcCloud.stopLocalAudio()

        trtcCloud.exitRoom()

        statusHandler?(.disconnected)

        currentRoomId = nil
        currentUserId = nil
    }

}

// MARK: Delegate

extension TRTCManager: TRTCCloudDelegate {

    func onEnterRoom(
        _ result: Int
    ) {

        print("🔥 onEnterRoom result = \(result)")

        if result < 0 {

            print("❌ ENTER ROOM FAILED")

            statusHandler?(
                .failed(nil)
            )

            return
        }

        print("✅ ROOM CONNECTED")

        guard let localView else {

            print("❌ localView nil")

            return
        }

        print("▶️ Start Preview")

        trtcCloud.startLocalPreview(
            true,
            view: localView
        )

        print("🎤 Start Audio")

        trtcCloud.startLocalAudio(
            .default
        )

        statusHandler?(
            .connected
        )
    }

    func onExitRoom(_ reason: Int) {

        statusHandler?(.disconnected)
    }

    func onConnectionLost() {

        statusHandler?(.reconnecting)
    }

    func onTryToReconnect() {

        statusHandler?(.reconnecting)
    }

    func onConnectionRecovery() {

        statusHandler?(.connected)
    }

    func onCameraDidReady() {

        print("📷 Camera ready")
    }

    func onMicDidReady() {

        print("🎤 Mic ready")
    }

    func onUserVideoAvailable(_ userId: String, available: Bool) {

        print("📺 Video available:", available)

        guard available else {
            trtcCloud.stopRemoteView(userId, streamType: .big)
            return
        }

        guard let remoteView else {
            print("❌ remoteView missing")
            return
        }

        DispatchQueue.main.async {

            remoteView.setNeedsLayout()
            remoteView.layoutIfNeeded()

            print("🎬 startRemoteView")

            self.trtcCloud.startRemoteView(
                userId,
                streamType: .big,
                view: remoteView
            )
        }
    }

    func onWarning(
        _ warningCode: TXLiteAVWarning,
        warningMsg: String?,
        extInfo: [AnyHashable : Any]?
    ) {

        print("""
        ⚠️ WARNING
        code=\(warningCode.rawValue)
        msg=\(warningMsg ?? "")
        """)
    }

    func onError(
        _ errCode: TXLiteAVError,
        errMsg: String?,
        extInfo: [AnyHashable : Any]?
    ) {

        print("""
        🚨 ERROR
        code=\(errCode.rawValue)
        msg=\(errMsg ?? "")
        extra=\(String(describing: extInfo))
        """)
    }
}
