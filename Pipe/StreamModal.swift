//
//  StreamModal.swift
//  Pipe
//
//  Created by Peter Wu on 1/3/26.
//

import SwiftUI

struct TaskWrapper: Sendable, Identifiable {
    let id: Int
    let task: Task<Void, Never>
}

struct StreamModal: View {
    let pipe = Pipe<Int>()
    @State private var tasks = [TaskWrapper]()
    @State private var id = 0
    
    
    @State private var streamingTask: Task<Void, Never>?
    
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Hello, world!")
                .padding(.bottom)
            
            Button("Start") {
                streamingTask = Task { [weak pipe] in
                    for value in 0...Int.max {
                        try? await Task.sleep(for: .seconds(1))
                        pipe?.send(value)
                    }
                }
            }
            .disabled(streamingTask != nil)
            
            Button("Finish") {
                pipe.finish()
                streamingTask?.cancel()
                streamingTask = nil
            }
            
            Button("New Stream") {
                id += 1
                let task = Task { [id, weak pipe] in
                    if let pipe {
                        for await value in pipe {
                            print("\(id): \(value)")
                        }
                    }
                }
                tasks.append(.init(id: id, task: task))
            }
            .padding()
            
            ForEach(tasks) { task in
                VStack {
                    Text("\(task.id)")
                    Button("Cancel") {
                        if let index = tasks.firstIndex (where: {
                            $0.id == task.id
                        }) {
                            tasks[index].task.cancel()
                            tasks.remove(at: index)
                        }
                    }
                }
                
            }
        }
        .padding()
    }
}

#Preview {
    StreamModal()
}
