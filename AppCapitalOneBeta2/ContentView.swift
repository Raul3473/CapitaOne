import SwiftUI

struct ContentView: View {
    @State private var username = "brianna"
    @State private var password = "1234"
    @State private var isLoggedIn = false
    
    var body: some View {
        if isLoggedIn {
            HomeView(userName: username) // Navega al Home
        } else {
            VStack(spacing: 30) {
                Spacer()
                
                // 🏦 Logo
                Image(systemName: "creditcard.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100)
                    .foregroundColor(.blue)
                
                Text("Banco Briana 💳")
                    .font(.largeTitle)
                    .bold()
                
                // Campos de texto
                VStack(alignment: .leading, spacing: 20) {
                    TextField("Usuario", text: $username)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .autocapitalization(.none)
                    
                    SecureField("Contraseña", text: $password)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                .padding(.horizontal, 40)
                
                // Botón de login
                Button(action: {
                    withAnimation {
                        isLoggedIn = true
                    }
                }) {
                    Text("Iniciar Sesión")
                        .bold()
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .padding(.horizontal, 40)
                }
                
                Spacer()
            }
        }
    }
}

#Preview {
    ContentView()
}
