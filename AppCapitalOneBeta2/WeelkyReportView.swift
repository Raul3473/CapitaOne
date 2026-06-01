//
//  WeelkyReportView.swift
//  iOS_App1
//
//  Created by Raul Wong on 25/10/25.
//
import SwiftUI
import Charts

// Selector de modo de gráfica circular
fileprivate enum ChartMode: String, CaseIterable, Identifiable {
    case gastos = "Gastos", ingresos = "Ingresos"
    var id: String { rawValue }
}

// Serie diaria interna
fileprivate struct DiaGasto: Identifiable {
    let id = UUID()
    let fecha: Date
    let total: Double
}

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    let applicationActivities: [UIActivity]? = nil
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: applicationActivities)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct WeeklyReportView: View {
    // Estado principal
    @State private var refDate = Date()
    @State private var resumen: ResumenSemana?

    // Datos para gráficas
    @State private var serieDiaria: [DiaGasto] = []            // Gastos por día
    @State private var catGastos: [(categoria: String, monto: Double)] = []
    @State private var catIngresos: [(categoria: String, monto: Double)] = []

    // UI / acciones
    @State private var chartMode: ChartMode = .gastos
    @State private var pdfURL: URL?
    @State private var showShare = false
    @State private var errorText: String?

    // Para una transición más suave al alternar
    @Namespace private var donutNamespace

    var body: some View {
        Form {
            // Controles de cabecera
            Section {
                DatePicker("Fecha de referencia", selection: $refDate, displayedComponents: .date)
                HStack {
                    Button("Calcular semana") {
                        // ✅ CORREGIDO: Sintaxis más explícita para Task
                        Task {
                            await load()
                        }
                    }
                    Spacer()
                    Button {
                        // ✅ CORREGIDO: Sintaxis más explícita para Task
                        Task {
                            await exportPDF()
                        }
                    } label: {
                        Label("Exportar PDF", systemImage: "doc.richtext")
                    }
                    .disabled(resumen == nil)
                }
                Picker("Vista", selection: $chartMode) {
                    ForEach(ChartMode.allCases) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: chartMode) { _ in
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { }
                }
            }

            // Totales + rango
            if let r = resumen {
                Section("Semana") {
                    Text("\(r.lunes) → \(r.domingo)")
                }
                Section("Totales") {
                    HStack { Text("Ingresos"); Spacer(); Text(currency(r.ingresos)) }
                    HStack { Text("Gastos");   Spacer(); Text(currency(r.gastos)) }
                    HStack { Text("Balance");  Spacer(); Text(currency(r.balance)) }
                }

                // ===== Gráfica circular con transición (Gastos / Ingresos) =====
                Section {
                    ZStack {
                        if chartMode == .gastos {
                            DonutChartView(
                                title: "Gastos por categoría",
                                pairs: catGastos,
                                currency: currency(_:),
                                percent: percent(_:_:)
                            )
                            .matchedGeometryEffect(id: "donut", in: donutNamespace)
                            .transition(.scale.combined(with: .opacity))
                        } else {
                            DonutChartView(
                                title: "Ingresos por categoría",
                                pairs: catIngresos,
                                currency: currency(_:),
                                percent: percent(_:_:)
                            )
                            .matchedGeometryEffect(id: "donut", in: donutNamespace)
                            .transition(.scale.combined(with: .opacity))
                        }
                    }
                }

                // ===== Gráfica diaria (GASTOS) =====
                Section("Gastos por día (semana)") {
                    if !serieDiaria.isEmpty {
                        Chart(serieDiaria) { punto in
                            LineMark(
                                x: .value("Día", punto.fecha),
                                y: .value("Gasto", punto.total)
                            )
                            AreaMark(
                                x: .value("Día", punto.fecha),
                                y: .value("Gasto", punto.total)
                            )
                            .opacity(0.2)
                            PointMark(
                                x: .value("Día", punto.fecha),
                                y: .value("Gasto", punto.total)
                            )
                            .annotation(position: .top) {
                                if punto.total > 0 {
                                    Text(currency(punto.total)).font(.caption2)
                                }
                            }
                        }
                        .chartXAxis {
                            AxisMarks(values: .automatic(desiredCount: 7)) { _ in
                                AxisGridLine()
                                AxisTick()
                                AxisValueLabel(format: .dateTime.weekday(.abbreviated))
                            }
                        }
                        .frame(height: 260)
                    } else {
                        Text("Sin datos en la semana seleccionada.")
                            .foregroundStyle(.secondary)
                    }
                }
            }

            // Errores
            if let e = errorText {
                Section("Error") { Text(e).foregroundColor(.red) }
            }
        }
        .navigationTitle("Reporte semanal")
        .sheet(isPresented: $showShare) {
            if let url = pdfURL {
                ShareSheet(activityItems: [url])
            }
        }
        .onAppear {
            // ✅ CORREGIDO: Sintaxis más explícita para Task
            Task {
                await load()
            }
        }
    }

    // MARK: - Carga y PDF

    /// Carga resumen, movimientos y prepara datasets (catGastos/catIngresos/serieDiaria).
    fileprivate func load() async {
        do {
            let iso = ISO8601DateFormatter()
            iso.formatOptions = [.withFullDate]

            // ✅ CORREGIDO: Sintaxis más explícita para async let
            async let resumenTask: ResumenSemana = APIClient.reporteSemana(ref: iso.string(from: refDate))
            async let movimientosTask: [Movimiento] = APIClient.movimientos()
            
            let (res, lista) = try await (resumenTask, movimientosTask)

            // Rango de la semana (lunes..domingo ISO)
            let cal = Calendar(identifier: .iso8601)
            let monday = cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: refDate))!
            let sunday = cal.date(byAdding: .day, value: 6, to: monday)!

            // Filtro por semana
            let parser = ISO8601DateFormatter()
            parser.formatOptions = [.withFullDate]
            let inWeek: (Movimiento) -> Bool = { m in
                guard let d = parser.date(from: m.fecha) else { return false }
                return d >= cal.startOfDay(for: monday) && d <= cal.date(bySettingHour: 23, minute: 59, second: 59, of: sunday)!
            }

            // Serie diaria (SOLO GASTOS)
            self.serieDiaria = calcularSerieDiaria(ref: refDate, movimientos: lista)

            // Categorías GASTOS (del backend ya tenemos r.por_categoria, pero aseguramos orden/filtrado)
            self.catGastos = res.por_categoria
                .map { (categoria: $0.key, monto: $0.value) }
                .filter { $0.monto > 0 }
                .sorted { $0.categoria < $1.categoria }

            // Categorías INGRESOS (se calcula del cliente con los movimientos de la semana)
            var ingresosMap: [String: Double] = [:]
            lista.filter { $0.tipo == "INGRESO" && inWeek($0) }.forEach { m in
                ingresosMap[m.categoria, default: 0] += m.monto
            }
            self.catIngresos = ingresosMap
                .map { (categoria: $0.key, monto: $0.value) }
                .filter { $0.monto > 0 }
                .sorted { $0.categoria < $1.categoria }

            self.resumen = res
            self.errorText = nil
        } catch {
            self.errorText = error.localizedDescription
        }
    }

    /// Descarga el PDF de la semana y abre Share Sheet.
    func exportPDF() async {
        do {
            let iso = ISO8601DateFormatter()
            iso.formatOptions = [.withFullDate]
            let url = try await APIClient.descargarPDFSemana(ref: iso.string(from: refDate))
            self.pdfURL = url
            self.showShare = true
        } catch {
            self.errorText = error.localizedDescription
        }
    }

    // MARK: - Helpers

    /// Serie de gastos por día (lunes..domingo ISO)
    fileprivate func calcularSerieDiaria(ref: Date, movimientos: [Movimiento]) -> [DiaGasto] {
        let cal = Calendar(identifier: .iso8601)
        let monday = cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: ref))!
        let days = (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: monday) }

        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]

        var map: [Date: Double] = [:]
        for d in days { map[cal.startOfDay(for: d)] = 0 }

        movimientos.forEach { m in
            guard m.tipo == "GASTO", let d = formatter.date(from: m.fecha) else { return }
            if d >= days.first! && d <= days.last! {
                let key = cal.startOfDay(for: d)
                map[key, default: 0] += m.monto
            }
        }
        return days.map { DiaGasto(fecha: cal.startOfDay(for: $0), total: map[cal.startOfDay(for: $0)] ?? 0) }
    }

    func currency(_ v: Double) -> String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = "MXN"
        return f.string(from: NSNumber(value: v)) ?? "\(v)"
    }

    func percent(_ value: Double, _ total: Double) -> String {
        guard total > 0 else { return "0%" }
        let p = (value / total) * 100.0
        return String(format: "%.0f%%", p)
    }
}

// MARK: - Donut reusable

fileprivate struct DonutChartView: View {
    let title: String
    let pairs: [(categoria: String, monto: Double)]
    let currency: (Double) -> String
    let percent: (Double, Double) -> String

    var body: some View {
        if pairs.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text(title).font(.headline)
                Text("Sin datos en la semana seleccionada.")
                    .foregroundStyle(.secondary)
            }
        } else {
            let total = pairs.reduce(0) { $0 + $1.monto }
            VStack(alignment: .leading, spacing: 12) {
                Text(title).font(.headline)
                ZStack {
                    Chart(pairs, id: \.categoria) { item in
                        SectorMark(
                            angle: .value("Monto", item.monto),
                            innerRadius: .ratio(0.60),
                            outerRadius: .inset(0)
                        )
                        .foregroundStyle(by: .value("Categoría", item.categoria))
                        .cornerRadius(2)
                        .annotation(position: .overlay, alignment: .center) {
                            if item.monto / total >= 0.10 {
                                Text("\(item.categoria)\n\(percent(item.monto, total))")
                                    .multilineTextAlignment(.center)
                                    .font(.caption2)
                                    .bold()
                                    .shadow(radius: 1)
                            }
                        }
                    }
                    .chartLegend(.visible)
                    .frame(height: 280)

                    VStack(spacing: 4) {
                        Text("Total").font(.caption).foregroundStyle(.secondary)
                        Text(currency(total)).font(.headline).bold()
                    }
                }
            }
        }
    }
}

// ✅ SOLUCIÓN ALTERNATIVA: En lugar de ShareSheet, usa ActivityViewController directamente
struct ActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]
    let applicationActivities: [UIActivity]? = nil
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: applicationActivities)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
