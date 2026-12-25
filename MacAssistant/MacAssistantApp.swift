//
//  MacAssistantApp.swift
//  MacAssistant
//
//  Created by Bela Kind on 16.12.26.
//

import SwiftUI

@main
struct MacAssistantApp: App {
    var body: some Scene {
        MenuBarExtra(
            "MacAssistant",
            systemImage: "text.page.badge.magnifyingglass"
        ) {
            ContentView()
                .overlay(alignment: .topTrailing) {
                    Button (
                        "quit",
                        systemImage: "xmark.circle"
                    ){
                        NSApp.terminate(nil)
                    }
                    .padding(6)
                    .labelStyle(.iconOnly)
                }
                .frame(width: 600, height: 360)
            
        }
        .menuBarExtraStyle(.window)
    }
}
