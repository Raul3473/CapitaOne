import Foundation
import AVFoundation
import Speech
import Combine

class AsistenteVoz: NSObject, ObservableObject {
    @Published var textoReconocido = ""
    @Published var respuestaBot = ""
    @Published var estaHablando = false
    
    private let sintetizador = AVSpeechSynthesizer()
    private let reconocedor = SFSpeechRecognizer(locale: Locale(identifier: "es-MX"))
    private let audioEngine = AVAudioEngine()
    private var request = SFSpeechAudioBufferRecognitionRequest()
    
    func iniciarReconocimiento() {
        estaHablando = true
        textoReconocido = ""
        respuestaBot = ""
        
        let node = audioEngine.inputNode
        let format = node.outputFormat(forBus: 0)
        node.removeTap(onBus: 0)
        request = SFSpeechAudioBufferRecognitionRequest()
        
        node.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            self.request.append(buffer)
        }
        audioEngine.prepare()
        try? audioEngine.start()
        
        reconocedor?.recognitionTask(with: request) { result, error in
            if let result = result {
                DispatchQueue.main.async {
                    self.textoReconocido = result.bestTranscription.formattedString
                    self.enviarAlBot(self.textoReconocido)
                }
            }
            if error != nil {
                self.audioEngine.stop()
                self.request.endAudio()
                DispatchQueue.main.async {
                    self.estaHablando = false
                }
            }
        }
    }
    
    func hablar(_ texto: String) {
        let utterance = AVSpeechUtterance(string: texto)
        utterance.voice = AVSpeechSynthesisVoice(language: "es-MX")
        utterance.rate = 0.5
        sintetizador.speak(utterance)
        estaHablando = false
    }
    
    func enviarAlBot(_ texto: String) {
        guard let url = URL(string: "http://10.22.68.143:5000/mensaje") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = ["mensaje": texto]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { data, _, _ in
            if let data = data,
               let respuesta = try? JSONDecoder().decode(RespuestaBot.self, from: data) {
                DispatchQueue.main.async {
                    self.respuestaBot = respuesta.texto
                    self.hablar(respuesta.texto)
                }
            }
        }.resume()
    }
    
    struct RespuestaBot: Decodable {
        let texto: String
    }
}
