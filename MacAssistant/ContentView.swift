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
    @State private var limit_search: Bool = true
    @State private var number_of_all_results: Int = 0
    @State private var search_task: Task<Void, Never>?
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                TextField(
                    "Search for files",
                    text: $search_text
                )
                .onChange(of: search_text) {
                    start_search()
                }
                Button("search") {
                    start_search()
                }
                
                
            }
            Toggle("only search in home directory", isOn: $limit_search)
                .toggleStyle(.checkbox)
            if show_status_text {
                Text("Files found: \(files_found.count) of \(number_of_all_results)")
                List{
                    ForEach(files_found, id: \.self) { file in
                        let file_url = URL(fileURLWithPath: file)
                        HStack{
                            Button(action: {NSWorkspace.shared.open(file_url)}, label: {
                                Image(nsImage: NSWorkspace.shared.icon(forFile: file))
                                VStack(alignment: .leading){
                                    Text(file_url.lastPathComponent)
                                    Text(file)
                                        .foregroundStyle(.gray)
                                }
                            })
                            .buttonStyle(.plain)
                            
                            
                            Spacer()
                            Button("open in finder", systemImage: "arrow.up.forward.app.fill") {
                                NSWorkspace.shared.activateFileViewerSelecting([file_url])
                            }
                        }
                        .padding()
                    }
                }
            }

        }
        
        .padding()
    }
    
    
    nonisolated func search_files(search_query: String, only_in_home_dir: Bool) -> Array<String>{
        if(search_query.count < 3) {
            return []
        }
        // create a process and set its output to a pipe
        let pipe = Pipe()
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/mdfind")
        if only_in_home_dir {
            process.arguments = ["-onlyin", FileManager.default.homeDirectoryForCurrentUser.path, "-name", search_query]
        }else {
            process.arguments = ["-name", search_query]
        }
        process.standardOutput = pipe
        
        do {
            // start process
            try process.run()
            // write mdfind output to data variable
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            // convert raw bytes output to string
            if let output = String(data: data, encoding: .utf8) {
                // split output at new lines and make every part a string
                let files_found = output.split(whereSeparator: \.isNewline).map{String($0)}
                return files_found
            }
            
        } catch {
            print("Error \(error)")
        }
        return []
    }
    
    func start_search() {
        search_task?.cancel() // cancel old task if one exists
        search_task = Task {
            try? await Task.sleep(for: .seconds(0.3)) // wait for 0.3 sec before executing the tasks code
            if Task.isCancelled { // check if canelled
                return
            }
            let search_query = search_text
            let limited = limit_search
            let result = await Task.detached {
                return search_files(search_query: search_query, only_in_home_dir: limited)
            }.value
            if Task.isCancelled {
                return
            }
            files_found = result
            number_of_all_results = files_found.count
            show_status_text = true
            files_found = Array(files_found.prefix(100))
        }
    }
}

#Preview {
    ContentView()
}
