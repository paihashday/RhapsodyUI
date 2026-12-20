//
//  WLEDDetailView.swift
//  RhapsodyUI for iOS
//
//  Created by Ossi on 10/12/2026.
//


import SwiftColorWheel
import SwiftUI


enum WLEDDetailTab: String, CaseIterable, Identifiable {
    case effects = "wand.and.rays"
    case colors = "paintpalette.fill"
    case infos = "info"
    
    var id: String { rawValue }
}


struct WLEDDetailView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State var wled: WLED
    @StateObject private var WLEDVM = WLEDViewModel()
    @StateObject private var relayVM = RelayViewModel()
    
    @State private var selectedTab: WLEDDetailTab = .effects
    
    @State private var effectID: Int = 41
    @State private var speed: Double = 120
    @State private var velocity: Double = 200
    
    
    var body: some View {
        NavigationStack {
            Group {
                Picker("Section", selection: $selectedTab) {
                    ForEach(WLEDDetailTab.allCases) { tab in
                        Image(systemName: tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                
                switch selectedTab {
                case .effects:
                    effectsTabView
                case .colors:
                    colorsTabView
                case .infos:
                    withAnimation {
                        WLEDInfosEditTabView(wled: wled) { updatedWLED in
                            await WLEDVM.updateWLED(wled: updatedWLED)
                        }
                    }
                }
                
                Spacer()
            }
            .navigationTitle(wled.name)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    var effectsTabView: some View {
        Form {
            Text("Effects tab view")
        }
    }
    
    var colorsTabView: some View {
        Form {
            Text("Colors tab view")
        }
    }
    
    var infosTabView: some View {
        Form {
            Section("Nom") {
                TextField("Nom de la carte", text: $wled.name)
            }
            
            Section("Identification") {
                TextField("Adresse IP de la carte", text: $wled.IPAddress)
                Text(wled.id)
            }
            
            Section(header: Text("Relais"), footer: Text("Indique le relais sur lequel est branchée la carte WLED")) {
                Picker("Relais", selection: $wled.relayId) {
                    Text("Choisir un relais").tag(Optional<Relay.ID>.none)
                    ForEach(relayVM.relays) { relay in
                        Text("#\(relay.id) \(relay.name)")
                            .tag(Optional(relay.id))
                    }
                }
            }
            
            Section {
                Button {
                    
                } label: {
                    Text("Enregistrer")
                }
                .buttonStyle(.glassProminent)
            }
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button {
                    dismiss()
                } label: {
                    Text("Enregistrer")
                }
                .buttonStyle(.glassProminent)
            }
        }
        .task {
            await relayVM.fetchRelays()
        }
    }
}


#Preview {
    let sampleWLED = WLED(
        id: "testouille",
        name: "Un nom générique",
        IPAddress: "192.168.1.254",
        relayId: 2,
        currentState: "oui"
    )
    
    
    WLEDDetailView(wled: sampleWLED)
}
