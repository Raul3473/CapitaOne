import Foundation

struct Transaction: Codable {
    let amount: Double
    let description: String
    let hour: Int
    let is_foreign: Bool
    let is_online: Bool
}

struct TransactionAnalysisResponse: Codable {
    let success: Bool
    let fraud_risk: Double
    let risk_factors: [String]
    let category: String
    let recommendations: [String]
    let timestamp: String
}

class APIService {
    static let shared = APIService()
    let baseURL = "http://10.22.68.143:5000"
    
    func analyzeTransaction(_ transaction: Transaction, completion: @escaping (TransactionAnalysisResponse?) -> Void) {
        guard let url = URL(string: "\(baseURL)/api/analyze-transaction") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            let body = try JSONEncoder().encode(transaction)
            request.httpBody = body
        } catch {
            print("❌ Error al codificar transacción:", error)
            completion(nil)
            return
        }
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("❌ Error de red:", error.localizedDescription)
                DispatchQueue.main.async {
                    completion(nil)
                }
                return
            }

            guard let data = data else {
                print("❌ No se recibió data")
                DispatchQueue.main.async {
                    completion(nil)
                }
                return
            }

            DispatchQueue.main.async {
                do {
                    let result = try JSONDecoder().decode(TransactionAnalysisResponse.self, from: data)
                    print("📡 Decodificación exitosa")
                    completion(result)
                } catch {
                    print("❌ Error al decodificar:", error)
                    print("📦 Respuesta cruda:", String(data: data, encoding: .utf8) ?? "No se pudo convertir")
                    completion(nil)
                }
            }
        }.resume()

        
    }
    
}
