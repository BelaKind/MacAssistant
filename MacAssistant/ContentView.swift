//
//  ContentView.swift
//  MacAssistant
//
//  Created by Bela Kind on 16.12.26.
//


import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @Environment(\.appearsActive) var appearsActive
    @Environment(\.dismiss) var dismiss
    
    @State private var search_text: String = ""
    @State private var show_status_text: Bool = false
    @State private var files_found: [File] = []
    @State private var limit_search: Bool = true
    @State private var number_of_all_results: Int = 0
    @State private var search_task: Task<Void, Never>?
    @State private var search_dropdown: SortOptions = .newest
    @State private var filter_dropdown: FilterOptions = .all
    @State private var results_shown_dropdown: Int = 100
    @State private var ResultsOptions: [Int] = [50, 100, 200, 300, 400]
    @State private var suggested_filename: String = ""
    @FocusState private var isTextInputFocused: Bool
    
    enum SortOptions: String, CaseIterable, Identifiable {
        case newest = "newest"
        case oldest = "oldest"
        case size = "size"
        case modified = "modified"
        case name = "A-Z"
        case name_reverse = "Z-A"
        var id: Self { self }
    }
    
    enum FilterOptions: String, CaseIterable, Identifiable {
        case all = "all"
        case pictures = "pictures"
        case folders = "folders"
        case files = "files"
        case apps = "apps"
        var id: Self { self}
    }
    
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack(alignment: .top) {
                VStack {
                    HStack {
                        ZStack(alignment: .leading) {
                            TextField(
                                "search for files",
                                text: $search_text
                            )
                            .onChange(of: search_text) {
                                start_search()
                            }
                            .textFieldStyle(.plain)
                            HStack(spacing: 0.0){
                                Text(search_text)
                                    .opacity(0.0) // set invisible to only work as a spaceholder
                                Text(suggested_filename.dropFirst(search_text.count))
                                     .foregroundStyle(.gray)
                            }
                           
                        }
                        .onKeyPress(.tab) {
                            search_text = suggested_filename
                            return .handled
                        }
                        .padding(4)
                        .overlay {
                            if isTextInputFocused {
                                RoundedRectangle(cornerRadius: 7)
                                    .stroke(Color.accentColor, lineWidth: 2)
                                    .opacity(0.5)
                                    
                            }else{
                                RoundedRectangle(cornerRadius: 7)
                                    .stroke(Color.gray, lineWidth: 2)
                                    .opacity(0.5)
                            }
                        }
                        
                        .focused($isTextInputFocused)
                    }
                    HStack {
                        Toggle("Only search in home directory", isOn: $limit_search)
                            .toggleStyle(.checkbox)
                            .onChange(of: limit_search) {
                                start_search()
                            }
                        Spacer()
                        Picker("Filter", selection: $filter_dropdown) {
                            ForEach(FilterOptions.allCases) { option in
                                Text(option.rawValue)
                            }
                        }
                        .onChange(of: filter_dropdown) {
                            start_search()
                        }
                        Picker("Sort by", selection: $search_dropdown) {
                            ForEach(SortOptions.allCases) { option in
                                Text(option.rawValue)
                            }
                        }
                        .onChange(of: search_dropdown) {
                            start_search()
                        }
                        Picker("Results shown", selection: $results_shown_dropdown) {
                            ForEach(ResultsOptions, id: \.self) { number in
                                Text("\(number)")
                            }
                        }
                        .onChange(of: results_shown_dropdown) {
                            start_search()
                        }
                    }
                }
            }
            
            
            Spacer()
            
            if show_status_text {
                if !files_found.isEmpty {
                    Text("Files found: \(files_found.count) of \(number_of_all_results)")
                }else{
                    Text("no files found - make sure to at least type 3 characters or choose a filter")
                        .padding(3)
                        .background {
                            Rectangle()
                                .fill(.gray)
                                .opacity(0.2)
                        }
                }
                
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
                                        .lineLimit(1)
                                        .truncationMode(.head)
                                        .help(Text(file.path))
                                    HStack {
                                        
                                        
                                        
                                        let meta_data_text = get_meta_data_text_from_sorting(sort_by: search_dropdown, file: file)
                                        Text("\(meta_data_text)")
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
                                            }
                }
            }
            HStack(alignment: .bottom){
                
                Button (
                    "quit window",
                    systemImage: "xmark.circle.fill"
                ){
                    dismiss()
                }
                .labelStyle(.iconOnly)
                .help(Text("close the app window"))
                Spacer()
                Button (
                    "quit",
                    systemImage: "power.circle.fill"
                ){
                    NSApp.terminate(nil)
                }
                .labelStyle(.iconOnly)
                .help(Text("shut down the app"))
            }
        }
        .onChange(of: appearsActive) {
            if appearsActive == false {
                dismiss()
            }
        }
        .padding(8)
    }
    
    
    
    nonisolated func search_files(search_query: String, only_in_home_dir: Bool, current_filter_option: FilterOptions) -> Array<String>{
        if(search_query.count < 3 && !(current_filter_option == .apps || current_filter_option == .pictures)) {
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
        if search_query.count == 0 && (current_filter_option == .apps) {
            process.arguments = ["kMDItemContentType == 'com.apple.application-bundle'"]
        }
        if search_query.count == 0 && (current_filter_option == .pictures) {
            process.arguments = ["kMDItemContentTypeTree == 'public.image'"]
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
            get_folder_permissions() // call function that reads the content of secured folders to trigger MacOS' folder permission message
            if Task.isCancelled { // check if cancelled
                return
            }
            let search_query = search_text
            let limited = limit_search
            let sort_option = search_dropdown
            let filter_option = filter_dropdown
            let result = await Task.detached {
                let paths = search_files(search_query: search_query, only_in_home_dir: limited, current_filter_option: filter_option)
                let filtered_files = filter_files(files_to_filter: paths, filter_type: filter_option)
                return sort_files(files_to_sort: filtered_files, sort_by: sort_option)
            }.value
            if Task.isCancelled { // check if cancelled
                return
            }
            files_found = result
            let recently_opened_files = get_recently_opened_files(file_list: result)
            suggested_filename = suggest_filename(possible_names: recently_opened_files, search_query: search_query)
            number_of_all_results = files_found.count
            show_status_text = true
            files_found = Array(files_found.prefix(results_shown_dropdown))
        }
    }
    
    struct File {
        var path: String
        var modify_date: Date
        var creation_date: Date
        var size: Int
        var name: String
    }
    
    nonisolated func sort_files(files_to_sort: [String], sort_by: SortOptions) -> [File] {
        var sorted_results_list: [File] = []
        // for every path in the array ->
        for file in files_to_sort {
            let file_url = URL(fileURLWithPath: file)
            let file_meta_data = try? file_url.resourceValues(forKeys: [.contentModificationDateKey, .creationDateKey, .fileSizeKey, .isDirectoryKey])
            var object_size: Int = file_meta_data?.fileSize ?? 0
            if file_meta_data?.isDirectory ?? false && sort_by == .size{
                object_size = get_folder_size_from_url(folder_url: file_url)
            }
            let current_file = File(path: file, modify_date: file_meta_data?.contentModificationDate ?? Date.distantPast, creation_date: file_meta_data?.creationDate ?? Date.distantPast, size: object_size, name: file_url.lastPathComponent) // create a File with the needed meta data
            sorted_results_list.append(current_file) // add File to sorted_results_list Array
        }
        switch sort_by {
        case .newest:
            sorted_results_list = sorted_results_list.sorted(by: { a, b in
                return a.creation_date > b.creation_date
            })
        case .oldest:
            sorted_results_list = sorted_results_list.sorted(by: { a, b in
                return a.creation_date < b.creation_date
            })
        case .size:
            sorted_results_list = sorted_results_list.sorted(by: { a, b in
                return a.size > b.size
            })
        case .name:
            sorted_results_list = sorted_results_list.sorted(by: { a, b in
                return a.name < b.name
            })
        case .name_reverse:
            sorted_results_list = sorted_results_list.sorted(by: { a, b in
                return a.name > b.name
            })
        case .modified:
            sorted_results_list = sorted_results_list.sorted(by: { a, b in
                return a.modify_date > b.modify_date
            })
        }
        
        return sorted_results_list
    }
    
    nonisolated func filter_files(files_to_filter: [String], filter_type: FilterOptions) -> [String] {
        var filtered_results_list: [String] = []
        switch filter_type {
        case .all:
            filtered_results_list = files_to_filter
        case .apps:
            filtered_results_list = get_specific_file_type(file_list: files_to_filter, image_type: .application)
        case .files:
            filtered_results_list = get_specific_file_type(file_list: files_to_filter, image_type: .data)
        case .folders:
            filtered_results_list = get_specific_file_type(file_list: files_to_filter, image_type: .folder)
        case .pictures:
            filtered_results_list = get_specific_file_type(file_list: files_to_filter, image_type: .image)
        }
        return filtered_results_list
    }
    
    nonisolated func get_specific_file_type(file_list: [String], image_type: UTType) -> [String] {
        var filtered_results_list: [String] = []
        for file in file_list {
            let file_url = URL(fileURLWithPath: file)
            let file_type = try? file_url.resourceValues(forKeys: [.contentTypeKey]).contentType
            if let unwrapped_file_type = file_type {
                if unwrapped_file_type.conforms(to: image_type) {
                    filtered_results_list.append("\(file)")
                }
            }
           
        }
        return filtered_results_list
    }
    
    func get_meta_data_text_from_sorting(sort_by: SortOptions, file: File) -> String {
        var meta_data_text: String = ""
        switch search_dropdown {
        case .newest:
            meta_data_text = file.creation_date.formatted(date: .abbreviated, time: .shortened)
        case .oldest:
            meta_data_text = file.creation_date.formatted(date: .abbreviated, time: .shortened)
        case .size:
            meta_data_text = file.size.formatted(.byteCount(style: .file))
        case .modified:
            meta_data_text = file.modify_date.formatted(date: .abbreviated, time: .shortened)
        case .name:
            meta_data_text = "\(file.name.prefix(1))"
        case .name_reverse:
            meta_data_text = "\(file.name.prefix(1))"
        }
        return meta_data_text
    }
    
    func get_folder_permissions() {
        let home_folder = FileManager.default.homeDirectoryForCurrentUser.lastPathComponent
        let secured_folders: [String] = ["/Users/\(home_folder)/Documents", "/Users/\(home_folder)/Desktop", "/Users/\(home_folder)/Downloads", "/Users/\(home_folder)/Applications"]
        for folder in secured_folders {
            let folder_url = URL(fileURLWithPath: "\(folder)")
            do {
                let folder_items = try FileManager.default.contentsOfDirectory(
                    at: folder_url, includingPropertiesForKeys: nil,
                    options: [.skipsHiddenFiles])
                
            } catch {
                print("Cannot read directory\(error)")
            }
        }
    }
    
   nonisolated func get_folder_size_from_url(folder_url: URL) -> Int {
        var folder_size: Int = 0
        do {
            let folder_items = FileManager.default.enumerator(
                at: folder_url, includingPropertiesForKeys: nil,
            )
            if let unwrapped_item = folder_items{
                for item in unwrapped_item {
                    if let url = item as? URL {
                        let item_size = try? url.resourceValues(forKeys:[.fileSizeKey]).fileSize
                        if let unwrapped_item_size = item_size {
                            folder_size += unwrapped_item_size as Int
                        }
                    }
                }
            }
        }
        return folder_size
    }
    
    // get a list of the opened files from the past month
    
    nonisolated func get_recently_opened_files(file_list: [File]) -> [String]{
        var recently_opened_files: [String] = []
        for file in file_list {
            let file_url = URL(fileURLWithPath: file.path)
            let file_access_date = try? file_url.resourceValues(forKeys: [.contentAccessDateKey]).contentAccessDate
            let last_month = Calendar.current.date(byAdding: .month, value: -1, to: Date.now)
            if let unwrapped_date = last_month, let unwrapped_access_date = file_access_date{
                if unwrapped_access_date > unwrapped_date {
                    recently_opened_files.append(file.path)
                }
            }
            
        }
        return recently_opened_files
    }
    
    nonisolated func suggest_filename(possible_names: [String], search_query: String ) -> String{
        var suggested_filename: String = ""
        var last_files_access_date: Date? = Date.distantPast
        for file in possible_names {
            let file_url = URL(fileURLWithPath: file)
            let file_access_date = try? file_url.resourceValues(forKeys: [.contentAccessDateKey]).contentAccessDate
            if file_url.lastPathComponent.lowercased().starts(with: search_query.lowercased()) {
                if let unwrapped_last_files_access_date = last_files_access_date, let unwrapped_file_access_date = file_access_date {
                    if unwrapped_file_access_date > unwrapped_last_files_access_date {
                        last_files_access_date = file_access_date
                        suggested_filename = file_url.lastPathComponent
                        print(suggested_filename)
                    }
                }
            }
        }
        return suggested_filename
    }
}


#Preview {
    ContentView()
}
