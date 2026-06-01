import Foundation
import Combine

struct Ahorro: Identifiable {
    let id = UUID()
    let concepto: String
    let monto: Double
    let plazo: Int
    let fecha: Date
    var acumulado: Double = 0
    var mensajes: [String] = []
}

class AhorroManager: ObservableObject {
    @Published var ahorros: [Ahorro] = []

    func agregarAhorro(concepto: String, monto: Double, plazo: Int, fecha: Date) {
        let nuevo = Ahorro(concepto: concepto, monto: monto, plazo: plazo, fecha: fecha)
        ahorros.append(nuevo)
    }

    func abonar(id: UUID, cantidad: Double) {
        if let index = ahorros.firstIndex(where: { $0.id == id }) {
            ahorros[index].acumulado += cantidad
            let progreso = ahorros[index].acumulado / (ahorros[index].monto * Double(ahorros[index].plazo))
            let frase: String
            switch progreso {
            case 0..<0.33: frase = "¡Buen inicio!"
            case 0.33..<0.66: frase = "¡Ya casi llegas!"
            case 0.66..<1.0: frase = "¡Cada vez más cerca!"
            default: frase = "🎉 ¡Meta alcanzada!"
            }
            ahorros[index].mensajes.append("Abono de $\(Int(cantidad)) realizado. \(frase)")
        }
    }
}
