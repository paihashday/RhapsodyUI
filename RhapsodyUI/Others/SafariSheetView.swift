//
//  SafariSheetView.swift
//  RhapsodyUI for iOS
//
//  Created by Ossi on 20/11/2026.
//

import Foundation
import SwiftUI
import SafariServices


struct SafariSheetView: UIViewControllerRepresentable {
    let url: URL
    
    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }
    
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}
