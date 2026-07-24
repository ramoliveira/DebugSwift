//
//  NetworkViewModel_SwiftUI.swift
//  DebugSwift
//
//  Created by Ramón Dias on 24/07/26.
//

import SwiftUI

@MainActor
class NetworkViewModel_SwiftUI: ObservableObject {
    @Published var item: Int = .zero
    // TODO: Change to enum
//    @Published private var item: NetworkInspectorMode_SwiftUI = .http
    @Published var items: [NetworkInspectorMode_SwiftUI] = NetworkInspectorMode_SwiftUI.allCases
    @Published var search: String = ""
    
    @Published var models: [HttpModel] = []
    @Published var totalRequests: String = "0"
    @Published var successRate: String = String(format: "%.1f%%", 0.0)
    @Published var avgResponseTime: String = "0ms"
    @Published var totalTime: String = "0s"
}
