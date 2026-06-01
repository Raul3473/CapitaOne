import SwiftUI

struct Card: Identifiable {
    let id: Int
    let bank: String
    let balance: Double
    let color1: Color
    let color2: Color
    let type: String
}

struct CardView: View {
    let card: Card
    
    var body: some View {
        ZStack(alignment: .leading) {
            LinearGradient(colors: [card.color1, card.color2],
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)
                .cornerRadius(20)
                .shadow(radius: 8)
            
            VStack(alignment: .leading, spacing: 10) {
                Text(card.bank)
                    .font(.headline)
                    .foregroundColor(.white)
                Text(card.type)  // ahora mostramos el type
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.9))
                Text(String(format: "$%.2f", card.balance))
                    .font(.title2)
                    .bold()
                    .foregroundColor(.white)
                Spacer()
                Text("••••3453")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding()
        }
        .frame(height: 180)
    }
}

#Preview {
    CardView(card: Card(id: 1, bank: "Capital One", balance: 2500, color1: .purple, color2: .blue, type: "Visa"))
}
