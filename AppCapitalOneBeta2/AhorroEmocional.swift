import Foundation

struct AhorroEmocional: Identifiable {
    let id = UUID()
    let concepto: String
    let montoMensual: Double
    let plazoMeses: Int
    var acumulado: Double = 0
    var mensajes: [String] = []
}
