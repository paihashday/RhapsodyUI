//
//  APIClient.swift
//  RhapsodyUI
//
//  Created by Ossi on 13/11/2026.
//

import Foundation


enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}



enum APIError: LocalizedError {
    case invalidURL
    case serverError(statusCode: Int, message: String)
    case decodingError(Error)
    case networkError(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Provided URL is invalid"
        case .serverError(let code, let message):
            return "Server error : [\(code)] - \(message)"
        case .decodingError(let error):
            return "Decoding error : \(error)"
        case .networkError(let error):
            return "Network error : \(error.localizedDescription)"
        }
    }
}


class APIClient {
    static let shared = APIClient()
    var baseURL: String {
        get {
            UserDefaults.standard.string(forKey: "serverURL") ?? ""
        }
    }

    /// Sends a request to the API
    /// - Parameters:
    ///     - endpoint: The endpoint of the API where request will be send
    ///     - method: The method used on the endpoint
    /// - Returns: Je ne sais pas encore
    func request<T: Decodable>(endpoint: String, method: HTTPMethod = .get
    ) async throws -> T {
        return try await performRequest(endpoint: endpoint, method: method, body: Optional<Data>.none)
    }
    
    
    /// Sends a requests with a body to the API
    /// - Parameters:
    ///     - endpoint: The endpoint of the API where the request will be send
    ///     - method: The method used to call the API
    ///     - body: The payload of the request
    func request<T: Decodable, B: Encodable>(endpoint: String, method: HTTPMethod, body: B
    ) async throws -> T {
        print(endpoint)
        let encodedBody = try JSONEncoder().encode(body)
        return try await performRequest(endpoint: endpoint, method: method, body: encodedBody)
    }
    
    
    /// Performs a request
    ///  - Parameters:
    ///     - endpoint: The endpoint of the API where the request will be send
    ///     - method: The method used to call the API
    ///     - body: The payload of the request
    private func performRequest<T: Decodable>(endpoint: String, method: HTTPMethod, body: Data?) async throws -> T {
        print(baseURL)
        let urlString = baseURL + endpoint
        print(urlString)
        
        guard let url = URL(string: urlString) else {
            throw APIError.invalidURL
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = method.rawValue
        urlRequest.setValue("application/JSON", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = body
        
        let data: Data
        let response: URLResponse
        
        do {
            (data, response) = try await URLSession.shared.data(for: urlRequest)
        } catch {
            throw APIError.networkError(error)
        }
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.serverError(statusCode: 0, message: "Invalid HTTP response")
        }
        
        if !(200...299).contains(httpResponse.statusCode) {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown server error"
            throw APIError.serverError(statusCode: httpResponse.statusCode, message: errorMessage)
        }
        
        do {
            let decoder = JSONDecoder()
            return try decoder.decode(T.self, from: data)
        } catch {
            print("JSON decoding error on endpoint \(endpoint) : \(error)")
            throw APIError.decodingError(error)
        }
    }
}


class WLEDAPIClient {
    // Not implemented yet
}
