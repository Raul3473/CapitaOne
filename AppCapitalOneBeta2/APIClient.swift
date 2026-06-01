//
//  APIClient.swift
//  iOS_App1
//
//  Created by Raul Wong on 25/10/25.
//

import Foundation

enum APIError: Error { case badResponse }

final class APIClient {
    // Simulador iOS: localhost funciona; dispositivo físico: cambia a http://<IP-de-tu-Mac>:8000
    static var base = URL(string: "http://127.0.0.1:8000")!

    static func categorias() async throws -> [String] {
        let (data, _) = try await URLSession.shared.data(from: base.appendingPathComponent("categorias"))
        return try JSONDecoder().decode([String].self, from: data)
    }

    static func movimientos() async throws -> [Movimiento] {
        let (data, _) = try await URLSession.shared.data(from: base.appendingPathComponent("movimientos"))
        return try JSONDecoder().decode([Movimiento].self, from: data)
    }

    static func crearMovimiento(_ m: MovimientoIn) async throws -> Movimiento {
        var req = URLRequest(url: base.appendingPathComponent("movimientos"))
        req.httpMethod = "POST"; req.addValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONEncoder().encode(m)
        let (data, resp) = try await URLSession.shared.data(for: req)
        guard (resp as? HTTPURLResponse)?.statusCode == 201 else { throw APIError.badResponse }
        return try JSONDecoder().decode(Movimiento.self, from: data)
    }

    static func reporteSemana(ref: String) async throws -> ResumenSemana {
        var comp = URLComponents(url: base.appendingPathComponent("reportes/semana"), resolvingAgainstBaseURL: false)!
        comp.queryItems = [URLQueryItem(name: "ref", value: ref)]
        let (data, _) = try await URLSession.shared.data(from: comp.url!)
        return try JSONDecoder().decode(ResumenSemana.self, from: data)
    }

    static func descargarPDFSemana(ref: String) async throws -> URL {
        var comp = URLComponents(url: base.appendingPathComponent("reportes/semana/pdf"), resolvingAgainstBaseURL: false)!
        comp.queryItems = [URLQueryItem(name: "ref", value: ref)]
        let (data, _) = try await URLSession.shared.data(from: comp.url!)

        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("kakebo_reporte_\(ref).pdf")
        try data.write(to: tempURL, options: .atomic)
        return tempURL
    }
}

