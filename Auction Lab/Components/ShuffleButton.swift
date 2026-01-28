//
//  ShuffleButton.swift
//  Auction Lab
//
//  Created by Mohammed Janish on 30/07/25.
//

import SwiftUI

struct ShuffleButton: View {
    let items: [Player]
    @State private var currentIndex = 0
    @State private var isAnimating = false
    
    var onSelectionComplete: ((Player) -> Void)?
    
    var body: some View {
        VStack(spacing: 40) {
            if !items.isEmpty {
                Text(items[currentIndex].name)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .transition(.scale.combined(with: .opacity))
                    .id(currentIndex)
                    .animation(.spring(), value: currentIndex)
            }
            
            
            if !isAnimating {
                Button("Shuffle") {
                    startCuriosityAnimation()
                }
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .clipShape(Capsule())
            }
        }
    }
    
    private func startCuriosityAnimation() {
        isAnimating = true
        var ticks = 0
        let totalTicks = 20
        
        if !items.isEmpty{
            Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
                currentIndex = Int.random(in: 0..<items.count)
                ticks += 1
                
                if ticks >= totalTicks {
                    timer.invalidate()
                    isAnimating = false
                    onSelectionComplete?(items[currentIndex]) // ✅ Call completion
                }
            }
        }
        
        
    }
}

//#Preview {
//    ShuffleButton { selection in
//        print("Final Selection: \(selection)")
//    }
//}

