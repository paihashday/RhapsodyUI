//
//  RelayListView.swift
//  RhapsodyUI
//
//  Created by Ossi on 16/11/2026.
//

import SwiftUI

struct RelayListView: View {
    @StateObject private var relayVM = RelayViewModel()
    @State private var selectedRelay: Relay? = nil
    @State private var displayRelayboardsSheet: Bool = false
    @State private var displayCreateRelaySheet: Bool = false
    
    var displayLockedRelays: Bool {
        get {
            UserDefaults.standard.bool(forKey: "displayLockedRelays")
        }
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if relayVM.isLoading {
                    ProgressView("Chargement des relais...")
                } else if let error = relayVM.errorMessage {
                    Text(error)
                        .foregroundStyle(Color.red)
                        .multilineTextAlignment(.center)
                        .padding()
                } else {
                    List(relayVM.relays) { relay in
                        if !displayLockedRelays || !relay.locked {
                            RelayItemView(relay: relay) {
                                Task {
                                    await relayVM.toggleRelay(id: relay.id, newState: !relay.state)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selectedRelay = relay
                            }
                        }
                    }
                    .sheet(item: $selectedRelay) { relayToEdit in
                        RelayDetailView(relay: relayToEdit) { updatedRelay in
                            await relayVM.updateRelay(relay: updatedRelay)
                        }
                    }
                    .refreshable {
                        await relayVM.refreshRelays()
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        displayRelayboardsSheet.toggle()
                    } label: {
                        Image(systemName: "rectangle.3.group.fill")
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        displayCreateRelaySheet.toggle()
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $displayRelayboardsSheet) {
                RelayboardsListView()
            }
            .sheet(isPresented: $displayCreateRelaySheet) {
                CreateRelayView() { newRelay in
                    await relayVM.createRelay(relay: newRelay)
                    await relayVM.fetchRelays()
                }
            }
            .navigationTitle("Relays")
            .task {
                await relayVM.fetchRelays()
            }
        }
    }
}

#Preview {
    RelayListView()
}




