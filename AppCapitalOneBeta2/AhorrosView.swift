import SwiftUI

struct AhorrosView: View {
    @ObservedObject var ahorroManager: AhorroManager

    var body: some View {
        VStack(spacing: 20) {
            Text("Tus Ahorros")
                .font(.title2)
                .bold()

            if ahorroManager.ahorros.isEmpty {
                Text("No tienes ahorros registrados aún.")
                    .foregroundColor(.gray)
            } else {
                List(ahorroManager.ahorros) { ahorro in
                    VStack(alignment: .leading) {
                        Text(ahorro.concepto)
                            .font(.headline)
                        Text("Monto mensual: $\(Int(ahorro.monto))")
                        Text("Plazo: \(ahorro.plazo) meses")
                        Text("Fecha inicio: \(ahorro.fecha.formatted(date: .abbreviated, time: .omitted))")
                    }
                }
            }
        }
        .padding()
    }
}
