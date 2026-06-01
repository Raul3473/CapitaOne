//
//  CardDetailView.swift
//  AppCapitalOne
//
//  Created by Brianna Medrano on 25/10/25.
//

import SwiftUI
struct CardDetailView: View {
    let card: Card
    
    var body: some View {
        VStack(spacing: 20) {
            CardView(card: card)
                .padding()
            
            Text("")
                .font(.headline)
                .foregroundColor(.gray)
            
            Spacer()
        }
        .navigationTitle("Detalles de \(card.type)")
    }
}
