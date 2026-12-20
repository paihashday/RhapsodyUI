//
//  WLEDItemView.swift
//  RhapsodyUI for iOS
//
//  Created by Ossi on 21/11/2026.
//

import SwiftUI

struct WLEDItemView: View {
    @StateObject private var WLEDVM = WLEDViewModel()
    let wled: WLED
    let reachabilityStatus: ReachabilityStatus
    let onTap: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Image(systemName: "circle.fill")
                        .foregroundStyle(reachabilityStatus == .online ? Color.green : Color.red)
                    Text(wled.name)
                        .lineLimit(1)
                        .font(.headline)
                }
                Text(wled.IPAddress)
                    .font(.subheadline)
                    .foregroundStyle(Color.gray)
                
                Text("Relais : \(wled.relayId)")
                    .font(.caption2)
                    .foregroundStyle(Color.gray)
            }
            
            Spacer()
            
            Button {
                onTap()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: reachabilityStatus == .online ? "network" : "network.slash")
                    Text(reachabilityStatus == .online ? "VOIR" : "HORS-LIGNE")
                        .font(.caption2.bold())
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .foregroundStyle(reachabilityStatus == .online ? Color.blue : Color.gray)
                .background(reachabilityStatus == .online ? Color.blue.opacity(0.1) : Color.gray.opacity(0.1))
                .cornerRadius(12)
            }
            .disabled(reachabilityStatus != .online)
            .buttonStyle(.plain)
        }
    }
}

#Preview {
    let sampleWLED = WLED(
        id: "aZERdsZ",
        name: "Testouille",
        IPAddress: "192.168.1.8",
        relayId: 13,
        currentState: "{test}",
    )
    
    WLEDItemView(wled: sampleWLED, reachabilityStatus: .online) {
        print("Tu as cliqué sur le bouton")
    }
}
