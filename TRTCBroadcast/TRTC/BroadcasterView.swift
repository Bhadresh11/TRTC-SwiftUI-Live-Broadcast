//
//  BroadcasterView.swift
//  TRTCBroadcast
//
//  Created by iOSBhadresh on 23/05/26.
//
import SwiftUI

struct BroadcasterView: View {

    private let preview = UIView()

    var body: some View {

        VideoContainerView(view: preview)
            .frame(height: 300)
            .onAppear {

                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {

                    TRTCManager.shared.startBroadcast(
                        userId: TRTCConfig.broadcaster.userId,
                        userSig: TRTCConfig.broadcaster.userSig,
                        roomId: TRTCConfig.roomId,
                        sdkAppId: TRTCConfig.sdkAppId,
                        localView: preview
                    )
                }
            }
    }
}
