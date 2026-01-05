//
//  PipeApp.swift
//  Pipe
//
//  Created by Peter Wu on 1/3/26.
//

import SwiftUI

@main
struct PipeApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}


struct ContentView: View {
    @State private var presentModal = false
    var body: some View {
        Button("Present Modal") {
            presentModal = true
        }
        .sheet(isPresented: $presentModal) {
            StreamModal()
        }
    }
}

#Preview {
    ContentView()
}
