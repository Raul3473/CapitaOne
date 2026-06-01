//
//   MetodoAhorro.swift
//  AppCapitalOneBeta2
//
//  Created by Brianna Medrano on 25/10/25.
//

import SwiftUI

struct AhorroContrato {
    var sueldoMensual: Double
    var montoMensual: Double
    var plazoMeses: Int
    var aceptado: Bool
}


struct MetodoAhorroView: View {
    @State private var concepto = ""
    @State private var fecha = Date()
    @State private var monto: Double = 500
    @State private var descuentoNomina = true
    @State private var simularAntes = true
    @State private var contratoAceptado = false
    @State private var ahorroAcumulado: Double = 0
    @ObservedObject var ahorroManager: AhorroManager
    @State private var irAhorros = false
    @State private var irAProgreso = false
    @State private var ahorroCreadoID: UUID?
    

    

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Ahorro por Nómina")
                    .font(.title2)
                    .bold()
                    .padding(.top)
                
                // Concepto
                Text("Indique el motivo del ahorro.")
                    .padding(.horizontal)
                TextField("Enganche De Automovil, Viaje, etc.", text: $concepto)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal)
                
                // Fecha estimado
                DatePicker("Tiempo estimado de ahorro", selection: $fecha, displayedComponents: .date)
                    .padding(.horizontal)
                
                HStack(spacing: 12) {
                    Text("Cantidad a ahorrar $ ")
                        .font(.subheadline)
                    
                    TextField("$", value: $monto, format: .number)
                        .keyboardType(.numberPad)
                        .frame(width: 80)
                        .padding(6)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                    
                    Button(action: {
                        monto += 100
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.azulRey)
                            .font(.title3)
                    }
                    
                    Button(action: {
                        if monto > 100 { monto -= 100 }
                    }) {
                        Image(systemName: "minus.circle.fill")
                            .foregroundColor(.azulRey)
                            .font(.title3)
                    }
                    
                    Spacer()
                }
                .padding(.horizontal)
                
                
                // Descuento a nómina
                VStack(alignment: .leading) {
                    Text("¿Desearias descuento directo a nomina?")
                    Picker("Descuento", selection: $descuentoNomina) {
                        Text("Sí").tag(true)
                        Text("No").tag(false)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                .padding(.horizontal)
                
                Button("Aceptar") {
                    ahorroManager.agregarAhorro(concepto: concepto, monto: monto, plazo: 6, fecha: fecha)
                    ahorroCreadoID = ahorroManager.ahorros.last?.id
                    irAProgreso = true
                }
                
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.azulRey)
                .foregroundColor(.white)
                .cornerRadius(10)
                .padding(.horizontal)
            
                if let id = ahorroCreadoID, 
                   let ahorro = ahorroManager.ahorros.first(where: { $0.id == id }) {
                        NavigationLink(
                        destination: ProgresoAhorroView(ahorro: ahorro, ahorroManager: ahorroManager),
                        isActive: $irAProgreso
                    ) {
                        EmptyView()
                    }
                }

            }
        }
    }
}
