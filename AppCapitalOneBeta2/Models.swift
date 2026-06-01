import Foundation

struct Movimiento: Identifiable, Codable {
    let id: UUID
    let tipo: String
    let categoria: String
    let descripcion: String
    let monto: Double
    let fecha: String
}

struct MovimientoIn: Codable {
    let tipo: String
    let categoria: String
    let monto: Double
    let fecha: String
    let descripcion: String
}

struct ResumenSemana: Codable {
    let lunes: String
    let domingo: String
    let ingresos: Double
    let gastos: Double
    let balance: Double
    let por_categoria: [String: Double]
}
