import SwiftUI

extension Color {
    static let azulOscuro = Color(red: 10/255, green: 25/255, blue: 55/255)
    static let azulRey = Color(red: 0/255, green: 70/255, blue: 180/255)
}

struct HomeView: View {
    @State private var isCarouselMode = true
    @State private var rotationAngle: Double = 0
    @State private var apiStatusMessage: String = ""
    @State private var mostrarAlertaAhorro = false
    @State private var navegarMetodoAhorro = false
    @StateObject private var ahorroManager = AhorroManager()
    @State private var mostrarCoachVoz = false
    @State private var navegarReportes = false

    
    let userName: String
    
    let cards = [
        Card(id: 1, bank: "Tarjeta De Débito", balance: 12500.75, color1: .azulOscuro, color2: .azulRey, type: "Visa"),
        Card(id: 2, bank: "Tarjeta De Crédito", balance: 3200.50, color1: .azulOscuro, color2: .azulRey, type: "MasterCard"),
        Card(id: 3, bank: "Tarjeta De Ahorro", balance: 980.25, color1: .red, color2: .pink, type: "Visa")
    ]
    
    let actions: [ActionItem] = [
        .init(title: "Transferir", icon: "arrow.right.arrow.left"),
        .init(title: "Recargar", icon: "plus.circle"),
        .init(title: "Pagar Tarjeta", icon: "creditcard"),
        .init(title: "Retiro sin Tarjeta", icon: "banknote"),
        .init(title: "Método de Ahorro", icon: "target"),
        .init(title: "Reportes", icon: "folder"),
        .init(title: "Invertir", icon: "chart.bar"),
        .init(title: "Ofertas", icon: "tag"),
        .init(title: "Asistencia", icon: "questionmark.circle")
    ]
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // 🏦 Logo del banco centrado
                    ZStack {
                        Image("CapitalOneLogo.png")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 120)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal)
                    
                    // 🌤️ Saludo dinámico centrado
                    Text("¡\(getGreeting()), \(userName)!")
                        .font(.title)
                        .bold()
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.horizontal)
                    
                    // 🔄 Picker estático
                    Picker("Modo de vista", selection: $isCarouselMode) {
                        Text("Wallet").tag(true)
                        Text("Lista").tag(false)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal)
                    .onChange(of: isCarouselMode) {
                        withAnimation(.easeInOut(duration: 0.6)) {
                            rotationAngle += 180
                        }
                    }
                    
                    // 💬 Asistente virtual
                    HStack(spacing: 12) {
                        Text("¿Te puedo ayudar en algo? Soy tu asistente virtual")
                            .font(.subheadline)
                            .padding(.vertical, 8)
                            .padding(.horizontal, 14)
                            .background(Color.gray.opacity(0.15))
                            .cornerRadius(20)
                        
                        Button(action: {
                            mostrarCoachVoz = true
                        }) {
                            Image(systemName: "mic.circle.fill")
                                .resizable()
                                .frame(width: 36, height: 36)
                                .foregroundColor(.azulRey)
                        }
                    }
                    .padding(.horizontal)
                    
                    // 💳 Tarjetas
                    ZStack {
                        if isCarouselMode {
                            TabView {
                                ForEach(cards) { card in
                                    NavigationLink(destination: CardDetailView(card: card)) {
                                        CardView(card: card)
                                            .padding(.horizontal, 8)
                                    }
                                }
                            }
                            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .automatic))
                            .frame(height: 220)
                            .transition(.asymmetric(insertion: .scale.combined(with: .opacity), removal: .opacity))
                        } else {
                            VStack(spacing: 20) {
                                ForEach(cards) { card in
                                    NavigationLink(destination: CardDetailView(card: card)) {
                                        CardView(card: card)
                                            .padding(.horizontal)
                                    }
                                }
                            }
                            .transition(.asymmetric(insertion: .scale.combined(with: .opacity), removal: .opacity))
                        }
                    }
                    .animation(.easeInOut(duration: 0.6), value: isCarouselMode)
                    
                    // 🧭 Acciones
                    LazyVGrid(columns: columns, spacing: 20) {
                        ForEach(actions) { action in
                            VStack(spacing: 9) {
                                if action.title == "Método de Ahorro" {
                                    Button(action: {
                                        mostrarAlertaAhorro = true
                                    }) {
                                        VStack {
                                            Image(systemName: action.icon)
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 30, height: 30)
                                                .padding()
                                                .background(Color.azulRey)
                                                .clipShape(Circle())
                                                .foregroundColor(.white)
                                            
                                            Text(action.title)
                                                .font(.caption)
                                                .multilineTextAlignment(.center)
                                                .foregroundColor(.black)
                                        }
                                    }
                                    .alert("¿Quieres conocer el método de ahorro?", isPresented: $mostrarAlertaAhorro) {
                                        Button("Continuar") {
                                            navegarMetodoAhorro = true
                                        }
                                        Button("Cancelar", role: .cancel) { }
                                    } message: {
                                        Text("Este módulo te permite simular un ahorro automático desde tu nómina. Podrás definir cuánto ahorrar, por cuánto tiempo, y ver si es viable antes de aceptar.")
                                    }
                                    
                                    NavigationLink(destination: MetodoAhorroView(ahorroManager: ahorroManager), isActive: $navegarMetodoAhorro) {
                                        EmptyView()
                                    }
                                    
                                } else if action.title == "Reportes" {
                                    Button(action: {
                                        navegarReportes = true
                                    }) {
                                        VStack {
                                            Image(systemName: action.icon)
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 30, height: 30)
                                                .padding()
                                                .background(Color.azulRey)
                                                .clipShape(Circle())
                                                .foregroundColor(.white)
                                            
                                            Text(action.title)
                                                .font(.caption)
                                                .multilineTextAlignment(.center)
                                                .foregroundColor(.black)
                                        }
                                    }
                                    
                                    NavigationLink(destination: CardReporteView(), isActive: $navegarReportes) {
                                        EmptyView()
                                    }
                                    
                                } else {
                                    Button(action: {
                                        print("\(action.title) tapped")
                                    }) {
                                        VStack {
                                            Image(systemName: action.icon)
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 30, height: 30)
                                                .padding()
                                                .background(Color.azulRey)
                                                .clipShape(Circle())
                                                .foregroundColor(.white)
                                            
                                            Text(action.title)
                                                .font(.caption)
                                                .multilineTextAlignment(.center)
                                                .foregroundColor(.black)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        

            .sheet(isPresented: $mostrarCoachVoz) {
                CoachVozView()
            }
        }
    }
    
    func getGreeting() -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 6..<12: return "Buenos días"
        case 12..<18: return "Buenas tardes"
        default: return "Buenas noches"
        }
    }
    
    struct ActionItem: Identifiable {
        let id = UUID()
        let title: String
        let icon: String
    }
}

#Preview {
    HomeView(userName: "Brianna")
}
