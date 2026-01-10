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
    @StateObject private var viewModel = ViewModel()
    
    var body: some View {
        ScrollView {
            VStack {
                Image(systemName: "globe")
                    .imageScale(.large)
                    .foregroundStyle(.tint)
                Text("Hello, world!")
                    .padding(.bottom)
                
                Button("Start") {
                    viewModel.startButtonTapped()
                }
                .disabled(viewModel.isStartButtonDisabled)
                
                Button("Finish") {
                    viewModel.finishButtonTapped()
                }
                
                Button("New Stream") {
                    viewModel.newStreamButtonTapped()
                }
                .padding()
                
                ForEach(viewModel.tasks) { task in
                    VStack {
                        Text("\(task.id)")
                        Button("Cancel") {
                            viewModel.cancelButtonTappedForTask(id: task.id)
                        }
                    }
                    
                }
            }
            .padding()
            Spacer()
        }
    }
}

import Combine

extension StreamModal {
    typealias ViewModel = StreamModalViewModel
    
    
    final class StreamModalViewModel: ObservableObject {
        @Published private(set) var tasks = [TaskWrapper]()
        @Published private(set) var isStartButtonDisabled = false

        private var id = 0
        private let pipe = Pipe<Int>()

        private var streamingTask: Task<Void, Never>? {
            didSet {
                isStartButtonDisabled = streamingTask != nil
            }
        }
        
        
        func newStreamButtonTapped() {
            id += 1
            let task = Task { [id, weak pipe] in
                if let pipe {
                    let stream = pipe.makeStream()
                    for await value in stream {
                        print("\(id): \(value)")
                    }
                }
            }
            tasks.append(.init(id: id, task: task))
        }
        
        func cancelButtonTappedForTask(id: TaskWrapper.ID) {
            if let index = tasks.firstIndex (where: {
                $0.id == id
            }) {
                tasks[index].task.cancel()
                tasks.remove(at: index)
            }
        }
        
        func startButtonTapped() {
            streamingTask = Task { [weak pipe] in
                for value in 0...Int.max {
                    try? await Task.sleep(for: .seconds(1))
                    pipe?.send(value)
                }
            }
        }
        
        func finishButtonTapped() {
            pipe.finish()
            streamingTask?.cancel()
            streamingTask = nil
        }
    }
}

#Preview {
    StreamModal()
}
