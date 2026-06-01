import SwiftUI

struct CardReporteView: View {
    
    @State private var movimientos: [Movimiento] = []
    @State private var showAdd = false
    @State private var errorText: String?

    var body: some View {
        NavigationView {
            List {
                Section("Movimientos") {
                    // ✅ CORREGIDO: ForEach con "F" mayúscula
                    ForEach(movimientos) { m in
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("\(m.tipo) • \(m.categoria)").font(.headline)
                                Text(m.descripcion).font(.subheadline).foregroundColor(.secondary)
                                Text(m.fecha).font(.caption).foregroundColor(.secondary)
                            }
                            Spacer()
                            Text(currency(m.monto))
                                .bold()
                                .foregroundColor(m.tipo == "GASTO" ? .red : .green)
                        }
                    }
                }
                if let e = errorText {
                    Section("Error") { Text(e).foregroundColor(.red) }
                }
            }
            .navigationTitle("Kakebo")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    NavigationLink {
                        WeeklyReportView()
                    } label: {
                        Text("Reporte")
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAdd = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        Task { await reload() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .task { await reload() }
            .sheet(isPresented: $showAdd) {
                AddMovementView { Task { await reload() } }
            }
        }
    }

    func reload() async {
        do {
            movimientos = try await APIClient.movimientos()
            errorText = nil
        } catch { errorText = error.localizedDescription }
    }

    func currency(_ v: Double) -> String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = "MXN"
        return f.string(from: NSNumber(value: v)) ?? "\(v)"
    }
}
