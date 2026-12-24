//
//  RHTimer12232026View.swift
//  SwiftUIWorkspace
//
//  Created by Siran Li on 12/24/26.
//

import SwiftUI

struct RHTimer12232026View: View {
    
    @State private var times = Array(repeating: 0, count: 50)
    @State private var isVisible = Set<Int>()
    @State private var isStopped = Set<Int>()
    
    var body: some View {
        List(times.indices, id: \.self) { id in
            let dotOpacity = Double(10 - times[id] % 10) / Double(10)
            Button {
                if isStopped.contains(id) {
                    isStopped.remove(id)
                } else {
                    isStopped.insert(id)
                }
            } label: {
                HStack {
                    Circle()
                        .frame(width: 10, height: 10)
                        .foregroundStyle(.red)
                        .opacity (
                            dotOpacity
                        )
                    Text(String(format: "%.1f", Double(times[id]) / Double(10)))
                        .monospacedDigit()
                }
                .onAppear {
                    isVisible.insert(id)
                }
                .onDisappear {
                    isVisible.remove(id)
                }
            }
        }
        .listStyle(.plain)
        .task {
            while !Task.isCancelled {
                do {
                    try await Task.sleep(for: .milliseconds(100))
                } catch {
                    return
                }
                
                for id in isVisible {
                    if isStopped.contains(id) {
                        continue
                    }
                    times[id] += 1
                }
            }
        }
    }
}

#Preview {
    RHTimer12232026View()
}

/**
 50 rows
 value for each row start at 0
 increment time on screen 0.1 sec
 paused off screen
 tap the row toggle stop/start
 blinking red dot
 
 
 array 0 * 50
 list
button  hstack
 
 circle
 text
 onappear
 ondisappear
 visisble set<int>
 
 .task {
    sleep 0.1 sec
 
 array[id] += 1
 
 stopped set<int>
 circle.hidden opacity(0.0)
 }
 */
