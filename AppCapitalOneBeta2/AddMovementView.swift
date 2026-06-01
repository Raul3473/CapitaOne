//
//  AddMovementView.swift
//  iOS_App1
//
//  Created by Raul Wong on 25/10/25.
//

import SwiftUI

struct AddMovementView: View {
    @Environment(\.dismiss) var dismiss
    @State private var tipo = "GASTO"
    @State private var categoria = "Necesidades"
    @State private var monto = ""
    @State private var fecha = Date()
    @State private var descripcion = ""
    @State private var categorias: [String] = ["Necesidades","Opcionales","Cultura","Imprevistos","Ahorro"]
    let onSaved: () -> Void

    var body: some View {
        NavigationView {
            Form {
                Picker("Tipo", selection: $tipo) {
                    Text("GASTO").tag("GASTO")
                    Text("INGRESO").tag("INGRESO")
                }
                Picker("Categoría", selection: $categoria) {
                    ForEach(categorias, id:\.self) { Text($0) }
                }
                TextField("Monto", text: $monto).keyboardType(.decimalPad)
                DatePicker("Fecha", selection: $fecha, displayedComponents: .date)
                TextField("Descripción", text: $descripcion)
            }
            .navigationTitle("Nuevo movimiento")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") { Task { await save() } }
                        .disabled(Double(monto) == nil)
                }
            }
            .task {
                if let remote = try? await APIClient.categorias() { categorias = remote }
            }
        }
    }

    func save() async {
        guard let m = Double(monto), m > 0 else { return }
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withFullDate]
        let payload = MovimientoIn(
            tipo: tipo,
            categoria: categoria,
            monto: m,
            fecha: iso.string(from: fecha),
            descripcion: descripcion
        )
        do {
            _ = try await APIClient.crearMovimiento(payload)
            onSaved()
            dismiss()
        } catch {
            // podrías mostrar un alert aquí
        }
    }
}

