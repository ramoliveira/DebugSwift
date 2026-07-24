//
//  NetworkCellView.swift
//  DebugSwift
//
//  Created by Ramón Dias on 24/07/26.
//

import SwiftUI

struct NetworkCellView: View {
    private var model: HttpModel
    
    @State private var size: String = ""
    @State private var duration: String = ""
    @State private var numberColor: Color = .clear
    @State private var statusCodeColor: Color = .clear
    @State private var timestampColor: Color = .clear
    
    init(model: HttpModel) {
        self.model = model
    }
    
    var body: some View {
        HStack(alignment: .top) {
            performanceIndicatorView
            
            VStack(alignment: .leading) {
                HStack(spacing: 30) {
                    methodView
                    numberView
                    Spacer()
                    errorIndicatorView
                    statusCodeView
                }
                
                descriptionView
                
                HStack(spacing: 15) {
                    contentTypeIndicatorView
                    sizeView
                    durationView
                }
                .onAppear {
                    setupSizeAndDuration(model)
                }
                
                timestampView
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.bottom, 2)
            }
            .onAppear {
                setupStatusColors(model)
            }
        }
    }
    
    var methodView: some View {
        Text("[\(model.method ?? "")]")
            .font(.system(size: 12, weight: .bold))
            .foregroundColor(.white)
    }
    
    var numberView: some View {
        Text(model.id)
            .font(.system(size: 12, weight: .medium))
            .multilineTextAlignment(.trailing)
            .foregroundColor(numberColor)
    }
    
    var statusCodeView: some View {
        Text(model.statusCode ?? "")
            .font(.system(size: 14, weight: .bold))
            .multilineTextAlignment(.trailing)
            .foregroundColor(statusCodeColor)
    }
    
    var descriptionView: some View {
        Text(formatURL(model.url?.absoluteString))
            .font(.system(size: 14, weight: .regular))
            .foregroundColor(Color(UIColor.lightGray))
            .multilineTextAlignment(.leading)
            .lineLimit(0)
    }
    
    var timestampView: some View {
        Text(formatTimestamp(model.startTime))
            .font(.system(size: 10, weight: .regular))
            .foregroundColor(timestampColor)
            .multilineTextAlignment(.trailing)
    }
    
    var performanceIndicatorView: some View {
        RoundedRectangle(cornerRadius: 2)
            .frame(width: 4)
            .background(Color(getPerformanceColor(duration: model.totalDuration)))
    }
    
    var sizeView: some View {
        Text(model.size ?? "0B")
            .font(.system(size: 10, weight: .medium))
            .foregroundColor(Color(UIColor.systemBlue))
    }
    
    var durationView: some View {
        Text(duration)
            .font(.system(size: 10, weight: .medium))
            .foregroundColor(Color(UIColor.systemOrange))
    }
    
    var contentTypeIndicatorView: some View {
        Group {
            if let mimeType = model.mineType {
                Text(getContentTypeDisplay(mimeType))
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(Color(UIColor.systemPurple))
                    .padding(5)
                    .background(Color(UIColor.systemPurple).opacity(0.2))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                EmptyView()
            }
        }
    }
    
    var errorIndicatorView: some View {
        Group {
            if model.isSuccess {
                EmptyView()
            } else {
                Circle()
                    .frame(height: 8)
                    .foregroundColor(Color(UIColor.systemRed))
            }
        }
    }
    
    private func formatURL(_ urlString: String?) -> String {
        guard let urlString = urlString, let url = URL(string: urlString) else {
            return "Invalid URL"
        }
        
        // Show domain + path in a more readable format
        let domain = url.host ?? "unknown"
        let path = url.path.isEmpty ? "/" : url.path
        
        if let query = url.query, !query.isEmpty {
            return "\(domain)\(path)?\(query)"
        }
        
        return "\(domain)\(path)"
    }
    
    private func formatTimestamp(_ timestamp: String?) -> String {
        guard let timestamp = timestamp else { return "Unknown" }
        
        // Parse the timestamp and format it as HH:mm:ss - MM/dd
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "HH:mm:ss - dd/MM/yyyy"
        inputFormatter.locale = Locale(identifier: "pt_BR")
        
        if let date = inputFormatter.date(from: timestamp) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateFormat = "HH:mm:ss - MM/dd"
            return outputFormatter.string(from: date)
        }
        
        // Fallback: try to extract time portion if it's a different format
        if let range = timestamp.range(of: " ") {
            let timeString = String(timestamp[range.upperBound...])
            return timeString.components(separatedBy: ".").first ?? timeString
        }
        
        return timestamp
    }
    
    private func getPerformanceColor(duration: String?) -> UIColor {
        guard let duration = duration,
              let durationValue = Double(duration.replacingOccurrences(of: " (s)", with: "")) else {
            return .gray
        }
        
        // Performance color coding
        if durationValue < 0.1 { return .systemGreen }      // < 100ms - Excellent
        if durationValue < 0.5 { return .systemYellow }     // < 500ms - Good
        if durationValue < 1.0 { return .systemOrange }     // < 1s - Fair
        return .systemRed                                    // > 1s - Poor
    }
    
    private func setupSizeAndDuration(_ model: HttpModel) {
        size = model.size ?? "0B"
        
        if let duration = model.totalDuration {
            // Remove " (s)" suffix and format nicely
            let cleanDuration = duration.replacingOccurrences(of: " (s)", with: "")
            if let durationValue = Double(cleanDuration) {
                if durationValue < 1.0 {
                    self.duration = String(format: "%.0fms", durationValue * 1000)
                } else {
                    self.duration = String(format: "%.2fs", durationValue)
                }
            } else {
                self.duration = duration
            }
        } else {
            self.duration = "0ms"
        }
    }
    
    private func setupStatusColors(_ model: HttpModel) {
        let statusColor = Color(getStatusColor(model))
        numberColor = statusColor
        statusCodeColor = statusColor
        timestampColor = statusColor
    }
    
    private func getStatusColor(_ model: HttpModel) -> UIColor {
        guard let statusCode = model.statusCode, let code = Int(statusCode) else {
            return .systemRed
        }
        
        switch code {
        case 200..<300: return .systemGreen    // Success
        case 300..<400: return .systemBlue     // Redirection
        case 400..<500: return .systemOrange   // Client Error
        case 500..<600: return .systemRed      // Server Error
        default: return .systemGray            // Other
        }
    }
    
    private func getContentTypeDisplay(_ mimeType: String) -> String {
        let type = mimeType.lowercased()
        
        if type.contains("json") { return "JSON" }
        if type.contains("xml") { return "XML" }
        if type.contains("html") { return "HTML" }
        if type.contains("image") { return "IMG" }
        if type.contains("video") { return "VID" }
        if type.contains("audio") { return "AUD" }
        if type.contains("pdf") { return "PDF" }
        if type.contains("text") { return "TXT" }
        
        return "DATA"
    }
}

#Preview {
    NetworkCellView(model: NetworkCellView_HTTPModel_Mock().mock())
        .frame(height: 70)
}

class NetworkCellView_HTTPModel_Mock: HttpModel {
    func mock() -> Self {
        self.method = "GET"
        self.index = 1
        self.statusCode = "400"
        self.url = URL(string: "https://google.com.br")
        self.startTime = "17:49:18 - 24/07/2026"
        self.totalDuration = "30.0(s)"
        self.size = "0 KB"
        self.mineType = "json"
        self.errorDescription = "mock"
        return self
    }
}
