import SwiftUI

struct CoachVozView: View {
    @StateObject private var asistente = AsistenteVoz()

    var body: some View {
        VStack(spacing: 30) {
            Spacer()

            // 🔊 Botón de voz con animación
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [.azulRey, .red], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 80, height: 80)
                    .shadow(radius: 10)

                if asistente.estaHablando {
                    Circle()
                        .stroke(Color.red.opacity(0.5), lineWidth: 2)
                        .scaleEffect(1.2)
                        .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: asistente.estaHablando)
                }

                Image(systemName: "mic.fill")
                    .foregroundColor(.white)
                    .font(.title)
            }
            .onTapGesture {
                asistente.iniciarReconocimiento()
            }

            // 📝 Texto reconocido
            VStack(spacing: 10) {
                Text("Lo que dijiste:")
                    .font(.caption)
                    .foregroundColor(.gray)

                Text(asistente.textoReconocido)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            // 🗣 Respuesta del bot
            VStack(spacing: 10) {
                Text("Respuesta del asistente:")
                    .font(.caption)
                    .foregroundColor(.gray)

                Text(asistente.respuestaBot)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Spacer()
        }
        .padding()
    }
}
