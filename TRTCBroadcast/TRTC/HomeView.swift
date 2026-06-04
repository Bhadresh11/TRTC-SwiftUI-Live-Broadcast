//
//  HomeView.swift
//  TRTCBroadcast
//
//  Created by iOSBhadresh on 23/05/26.
//

import SwiftUI

struct HomeView: View {

    var body: some View {

        NavigationStack {

            VStack(
                spacing: 30
            ) {

                NavigationLink(
                    "Model Broadcaster"
                ) {
                    BroadcasterView()
                }

                NavigationLink(
                    "Audience"
                ) {
                    AudienceView()
                }

            }

        }

    }

}
