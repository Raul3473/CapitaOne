import SwiftUI
struct ProgresoAhorroView: View {
    var ahorro: Ahorro
    @ObservedObject var ahorroManager: AhorroManager

    var progreso: Double {
        min(ahorro.acumulado / (ahorro.monto * Double(ahorro.plazo)), 1.0)
    }

    var colorProgreso: Color {
        if progreso < 0.33 { return .azulOscuro }
        else if progreso < 0.66 { return .blue }
        else { return .green }
    }

    var body: some View {
        VStack(spacing: 20) {
            Text("Progreso de Ahorro")
                .font(.title2)
                .bold()

            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 20)
                    .frame(width: 150, height: 150)

                Circle()
                    .trim(from: 0, to: progreso)
                    .stroke(colorProgreso, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 150, height: 150)

                VStack {
                    Text("Score")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("$\(Int(ahorro.acumulado))")
                        .font(.title)
                        .bold()
                        .foregroundColor(colorProgreso)
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("💬 Chat motivacional")
                    .font(.headline)

                ForEach(ahorro.mensajes, id: \.self) { mensaje in
                    Text("• \(mensaje)")
                        .font(.subheadline)
                        .foregroundColor(.azulOscuro)
                }
            }

            Button("Simular abono de nómina") {
                ahorroManager.abonar(id: ahorro.id, cantidad: ahorro.monto)
            }
            .padding()
            .background(Color.azulRey)
            .foregroundColor(.white)
            .cornerRadius(10)
        }
        .padding()
    }
}
