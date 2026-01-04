//
//  Pipe.swift
//  Pipe
//
//  Created by Peter Wu on 1/3/26.
//

import Foundation
import os


struct Pipe<Element: Sendable>: Sendable, AsyncSequence {
    typealias AsyncIterator = AsyncStream<Element>.AsyncIterator
    typealias Continuation = AsyncStream<Element>.Continuation
    private let store = OSAllocatedUnfairLock(initialState: [UUID: Continuation]())
    
    // Broadcast values to all continuations
    func send(_ value: Element) {
        store.withLock {
            for continuation in $0.values {
                continuation.yield(value)
            }
        }
    }
    
    // Calls finish and remove continuations
    func finish() {
        store.withLock {
            for (id, continuation) in $0 {
                continuation.finish()
                $0[id] = nil
            }
        }
    }
    
    func makeAsyncIterator() -> AsyncIterator {
        let (stream, continuation) = AsyncStream<Element>.makeStream()
        let id = UUID()
        // Store continuation
        store.withLock {
            $0[id] = continuation
        }
        // Remove continuation when sequence is cancelled
        continuation.onTermination = { termination in
            print("Termination: \(termination)")
            switch termination {
            case .cancelled:
                store.withLock {
                    $0[id] = nil
                }
            case .finished:
                // When `finish()` is called, the store is already accessed within the lock
                // We don't want to access the lock again as it's not a recursive lock, and doing so will trigger a runtime exception
                // Instead we've cleaned up in `finish()`, so nothing to do here
                break
            @unknown default:
                // No-op
                break
            }
        }
        return stream.makeAsyncIterator()
    }
}


struct Counter: AsyncSequence {
    typealias Element = Int
    let howHigh: Int


    struct AsyncIterator: AsyncIteratorProtocol {
        let howHigh: Int
        var current = 1


        mutating func next() async -> Int? {
            // A genuinely asynchronous implementation uses the `Task`
            // API to check for cancellation here and return early.
            guard current <= howHigh else {
                return nil
            }


            let result = current
            current += 1
            return result
        }
    }


    func makeAsyncIterator() -> AsyncIterator {
        return AsyncIterator(howHigh: howHigh)
    }
}
