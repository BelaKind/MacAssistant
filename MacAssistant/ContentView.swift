//
//  ContentView.swift
//  MacAssistant
//
//  Created by Bela Kind on 16.12.26.
//


import SwiftUI

struct ContentView: View {
    @State private var search_text: String = ""
    @State private var show_status_text: Bool = false
    @State private var files_found: [String] = []
    var body: some View {
        VStack {
            HStack {
                TextField(
                    "Search for files",
                    text: $search_text
                )
                Button("search") {
                    search_files(file_name: search_text)
                    
                }
                
                
            }
            if show_status_text {
                Text("Files found: \(files_found)")
                
            }

        }
        
        .padding()
    }
    
    func search_files(file_name: String){
        show_status_text = true
        let pipe = Pipe()
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/mdfind")
        process.arguments = ["-name", file_name]
        process.standardOutput = pipe
        
        do {
            try process.run()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            
            if let output = String(data: data, encoding: .utf8) {
                files_found = output.split(whereSeparator: \.isNewline).map{String($0)}
                print(files_found)
                
                
            }
            
        } catch {
            print("Error \(error)")
        }
    }
}

#Preview {
    ContentView()
}
