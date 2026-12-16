//
//  ContentView.swift
//  MacAssistant
//
//  Created by Bela Kind on 16.12.26.
//


import SwiftUI

struct ContentView: View {
    @State private var name: String = ""
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)    }
        
        TextField(
            "Search for files",
            text: $name
        )
        .padding()
    }
}

#Preview {
    ContentView()
}
