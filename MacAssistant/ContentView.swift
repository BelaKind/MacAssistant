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
    @State private var files_found: [File] = []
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
                    ForEach(files_found, id: \.path) { file in
                        let file_url = URL(fileURLWithPath: file.path)
                        HStack{
                            Button(action: {NSWorkspace.shared.open(file_url)}, label: {
                                Image(nsImage: NSWorkspace.shared.icon(forFile: file.path))
                                VStack(alignment: .leading){
                                    Text(file_url.lastPathComponent)
                                    Text(file.path)
                                        .foregroundStyle(.gray)
                                    HStack {
                                        Text("\(file.modify_date, style: .date)")
                                            .foregroundStyle(.gray)
                                            .font(.caption2)
                                        Text("\(file.modify_date, style: .time)")
                                            .foregroundStyle(.gray)
                                            .font(.caption2)
                                    }
                                    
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
            if Task.isCancelled { // check if cancelled
                return
            }
            let search_query = search_text
            let limited = limit_search
            let result = await Task.detached {
                let paths = search_files(search_query: search_query, only_in_home_dir: limited)
                return sort_files(files_to_sort: paths)
            }.value
            if Task.isCancelled { // check if cancelled
                return
            }
            files_found = result
            number_of_all_results = files_found.count
            show_status_text = true
            files_found = Array(files_found.prefix(100))
        }
    }
    
    struct File {
        var path: String
        var modify_date: Date
    }
    
    nonisolated func sort_files(files_to_sort: [String]) -> [File] {
        var sorted_results_list: [File] = []
        // for every path in the array ->
        for file in files_to_sort {
            let file_url = URL(fileURLWithPath: file)
            let file_create_date = try? file_url.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate
            let current_file = File(path: file, modify_date: file_create_date ?? Date.distantPast) // create a File for every path/date combination
            sorted_results_list.append(current_file) // add File to sorted_results_list Array
        }
        
        // - sort the array by the date
        sorted_results_list = sorted_results_list.sorted(by: { a, b in
            return a.modify_date > b.modify_date
        })
        return sorted_results_list
    }
}

#Preview {
    ContentView()
}
