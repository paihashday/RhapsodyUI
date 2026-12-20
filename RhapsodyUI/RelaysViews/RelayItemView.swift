//
//  RelayView.swift
//  RhapsodyUI
//
//  Created by Ossi on 15/11/2026.
//

import SwiftUI

struct RelayItemView: View {
    let relay: Relay
    let onToggle: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("#\(String(relay.id)) \(relay.name)")
                    .font(.headline)
                
                Text("Position : \(relay.position)")
                    .font(.subheadline)
                    .foregroundStyle(Color.gray)
            }
            
            Spacer()
            
            Button {
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.prepare()
                generator.impactOccurred()
                
                onToggle()
            } label: {
                HStack(spacing: 6) {
                    if relay.locked {
                        Image(systemName: "lock")
                    } else {
                        Circle()
                            .fill(relay.state ? Color.green.opacity(0.2) : Color.gray.opacity(0.3))
                            .frame(width: 12, height: 12)
                    }
                    
                    Text(relay.state ? "ON" : "OFF")
                        .font(.caption2.bold())
                        .foregroundStyle(relay.state ? Color.green : Color.gray)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(relay.state ? Color.green.opacity(0.1) : Color.gray.opacity(0.1))
                .cornerRadius(12)
            }
            .buttonStyle(.plain)
        }
    }
}

#Preview {
    let sampleRelay = Relay(
        id: 1,
        name: "Salon",
        position: 1,
        state: true,
        locked: false,
        hidden: false,
        relayboardID: "b59405"
    )
    
    RelayItemView(relay: sampleRelay) {
        print("Tu as cliqué sur le bouton !")
    }
}
