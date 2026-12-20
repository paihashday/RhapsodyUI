//
//  SettingsView.swift
//  RhapsodyUI for iOS
//
//  Created by Ossi on 17/11/2026.
//

import SwiftUI

struct RelayboardsListView: View {
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var relayboardVM = RelayboardViewModel()
    
    @AppStorage("serverURL") private var serverURL: String = ""
    @AppStorage("displayLockedRelays") private var displayLockedRelays: Bool = false
    
    @State private var displayCreateRelayboardSheet: Bool = false
    
    var body: some View {
        NavigationView {
            Group {
                Form {
                    Section {
                        List(relayboardVM.relayboards) { relayboard in
                            NavigationLink(destination: RelayboardDetailView(relayboard: relayboard, onSave: { updatedRelayboard in
                                await relayboardVM.updateRelayboard(relayboard: updatedRelayboard)
                            })) {
                                Text(relayboard.name)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Relayboards")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        displayCreateRelayboardSheet.toggle()
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $displayCreateRelayboardSheet) {
                CreateRelayboardView() { newRelayboard in
                    await relayboardVM.createRelayboard(relayboard: newRelayboard)
                    await relayboardVM.fetchRelayboards()
                }
            }
            .task {
                await relayboardVM.fetchRelayboards()
            }
        }
    }
}

#Preview {
    RelayboardsListView()
}
