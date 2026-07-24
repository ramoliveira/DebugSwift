//
//  HTTPView.swift
//  DebugSwift
//
//  Created by Ramón Dias on 24/07/26.
//

import SwiftUI

struct HTTPView: View {    
    @ObservedObject var viewModel: NetworkViewModel_SwiftUI
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                headerView
                filterButtonView
            }
            .padding(.vertical, 10)
            
            List(viewModel.models, id: \.id) { model in
                NetworkCellView(model: model)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }
    
    var headerView: some View {
        HStack {
            statisticsLabel(
                title: "Total",
                value: $viewModel.totalRequests,
                color: Color(UIColor.systemBlue)
            )
            
            statisticsLabel(
                title: "Success",
                value: $viewModel.successRate,
                color: Color(UIColor.systemGreen)
            )
            
            statisticsLabel(
                title: "Avg Time",
                value: $viewModel.avgResponseTime,
                color: Color(UIColor.systemOrange)
            )
            
            statisticsLabel(
                title: "Total time",
                value: $viewModel.totalTime,
                color: Color(UIColor.systemPurple)
            )
        }
        .padding(.horizontal, 5)
        .padding(.vertical, 6)
        .background(Color(UIColor.systemGray6).opacity(0.3))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    
    var filterButtonView: some View {
        Button {
            
        } label: {
            Image(systemName: "line.3.horizontal.decrease.circle")
                .foregroundColor(Color(UIColor.systemBlue))
                .padding(5)
                .background(Color(UIColor.systemGray6).opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 18))
        }
    }
    
    func statisticsLabel(
        title: String,
        value: Binding<String>,
        color: Color
    ) -> some View {
        VStack(alignment: .center, spacing: 2) {
            Text(value.wrappedValue)
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(color)
                .multilineTextAlignment(.center)
            
            Text(title)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(Color(UIColor.lightGray))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    let viewModel = NetworkViewModel_SwiftUI_Fake()
    HTTPView(viewModel: viewModel)
        .onAppear {
            viewModel.fetch()
        }
}

final class NetworkViewModel_SwiftUI_Fake: NetworkViewModel_SwiftUI {
    func fetch() {
        self.totalRequests = "7"
        self.successRate = "71.4%"
        self.avgResponseTime = "411ms"
        self.totalTime = "2.88ms"
        self.models = [
            NetworkCellView_HTTPModel_Mock().mock()
        ]
    }
}
