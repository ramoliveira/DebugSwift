//
//  TabBarView.swift
//  DebugSwift
//
//  Created by Ramón Dias on 24/07/26.
//

import SwiftUI

struct TabBarView: View {
    var body: some View {
        TabView {
            NetworkView(viewModel: NetworkViewModel_SwiftUI())
                .tabItem {
                    Label("Network", systemImage: "network")
                }
            
            Text("Performance")
                .tabItem {
                    Label("Performance", systemImage: "speedometer")
                }
            
            Text("Interface")
                .tabItem {
                    Label("Interface", systemImage: "square.grid.2x2")
                }
            
            Text("Resources")
                .tabItem {
                    Label("Resources", systemImage: "filemenu.and.selection")
                }
            
            Text("App")
                .tabItem {
                    Label("App", systemImage: "app")
                }
        }
    }
}

#Preview {
    TabBarView()
}
