//
//  AudienceView.swift
//  TRTCBroadcast
//
//  Created by iOSBhadresh on 23/05/26.
//
import SwiftUI


struct AudienceView: View {

    private let remoteView = UIView()

    var body: some View {

        VStack {

            VideoContainerView(view: remoteView)
                .frame(height: 300)
                .onAppear {

                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {

                        print("▶️ Joining room after view ready")

                        TRTCManager.shared.joinBroadcast(
                            userId: TRTCConfig.viewer.userId,
                            userSig: TRTCConfig.viewer.userSig,
                            roomId: TRTCConfig.roomId,
                            sdkAppId: TRTCConfig.sdkAppId,
                            remoteView: remoteView
                        )
                    }
                }
        }
    }
}
