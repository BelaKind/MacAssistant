//
//  ContentView.swift
//  MacAssistant
//
//  Created by Bela Kind on 16.12.26.
//


import SwiftUI

struct ContentView: View {
    @State private var search_text: String = ""
    var body: some View {
        HStack {
            TextField(
                "Search for files",
                text: $search_text
            )
            Button("search") {
                search_files(file_name: search_text)
            }

        }
                .padding()
    }
    
    func search_files(file_name: String){
        print(file_name)
    }
}

#Preview {
    ContentView()
}
