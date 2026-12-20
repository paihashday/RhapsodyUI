//
//  WLEDListView.swift
//  RhapsodyUI for iOS
//
//  Created by Ossi on 20/11/2026.
//

import SwiftUI
import WebKit

struct WLEDListView: View {
    @StateObject private var WLEDVM = WLEDViewModel()
    @State private var selectedWLED: WLED? = nil
    @State private var displayWLEDSheet: Bool = false
    @State private var displaySettingsSheet: Bool = false
    @State private var displayNewWLEDSheet: Bool = false
    
    var body: some View {
        NavigationView {
            Group {
                if WLEDVM.isLoading {
                    ProgressView("Chargement des leds...")
                } else if let error = WLEDVM.errorMessage {
                    Text(error)
                        .foregroundStyle(Color.red)
                        .multilineTextAlignment(.center)
                        .padding()
                } else {
                    List(WLEDVM.WLEDs) { wled in
                        WLEDItemView(wled: wled, reachabilityStatus: WLEDVM.statusByID[wled.id] ?? .unknown) {
                            selectedWLED = wled
                            displayWLEDSheet = true
                        }
                    }
                    /*
                    .sheet(item: $selectedWLED) { WLEDToDisplay in
                        if let url = URL(string: "http://\(WLEDToDisplay.IPAddress)") {
                            SafariSheetView(url: url)
                        } else {
                            Text("Address IP invalide : \(WLEDToDisplay.IPAddress)")
                                .padding()
                        }
                    }
                    */
                    .sheet(item: $selectedWLED) { WLEDToDisplay in
                        WLEDDetailView(wled: WLEDToDisplay)
                    }
                    .sheet(isPresented: $displayNewWLEDSheet) {
                        CreateWLEDView() { newWLED in
                            Task {
                                await WLEDVM.createWLED(wled: newWLED)
                                await WLEDVM.fetchWLEDs()
                            }
                        }
                    }
                    .refreshable {
                        await WLEDVM.refreshWLEDs()
                        await WLEDVM.checkAllStatuses()
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        displayNewWLEDSheet.toggle()
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .navigationTitle("WLEDs")
            .task {
                await WLEDVM.fetchWLEDs()
                await WLEDVM.checkAllStatuses()
            }
        }
    }
}

#Preview {
    WLEDListView()
}
