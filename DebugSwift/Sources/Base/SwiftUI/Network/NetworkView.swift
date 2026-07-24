//
//  NetworkView.swift
//  DebugSwift
//
//  Created by Ramón Dias on 24/07/26.
//

import SwiftUI

enum NetworkInspectorMode_SwiftUI: Int, Identifiable, CaseIterable {
    case http = 0
    case websocket = 1
    case webview = 2
    
    var title: String {
        switch self {
        case .http:
            return "HTTP"
        case .websocket:
            return "WebSocket"
        case .webview:
            return "WebView"
        }
    }
    
    var id: Int {
        self.rawValue
    }
    
    var search: String {
        switch self {
        case .http:
            return "Search requests"
        case .websocket:
            return "Search connections"
        case .webview:
            return "Search WebView requests"
        }
    }
}

struct NetworkView: View {
    @StateObject private var viewModel: NetworkViewModel_SwiftUI
    
    var prompt: String {
        NetworkInspectorMode_SwiftUI.allCases.first(where: {$0.rawValue == viewModel.item})?.search ?? NetworkInspectorMode_SwiftUI.http.search
    }
    
    init(viewModel: NetworkViewModel_SwiftUI) {
        self._viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                Picker("", selection: $viewModel.item) {
                    ForEach(viewModel.items) { item in
                        Text(item.title)
                            .tag(item.rawValue)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.bottom, 8)
                
                ZStack {
                    switch viewModel.item {
                    case 0:
                        HTTPView(viewModel: viewModel)
                    case 1:
                        EmptyView()
                    case 2:
                        EmptyView()
                    default:
                        EmptyView()
                    }
                    
                    // TODO: Change to enum
    //                switch item {
    //                case .http:
    //                    HTTPView()
    //                case .websocket:
    //                    EmptyView()
    //                case .webview:
    //                    EmptyView()
    //                }
                }
            }
            .padding(.horizontal, 10)
            .navigationTitle("Network")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $viewModel.search, prompt: prompt)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        
                    } label: {
                        Image(systemName: "trash.circle")
                            .foregroundColor(Color(UIColor.systemRed))
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(Color(UIColor.systemBlue))
                    }
                }
            }
        }
    }
}

#Preview {
    let viewModel = NetworkViewModel_SwiftUI_Fake()
    NetworkView(viewModel: viewModel)
        .preferredColorScheme(.dark)
        .onAppear {
            viewModel.fetch()
        }
}
