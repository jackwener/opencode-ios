//
//  AppError.swift
//  OpenCode
//

import Foundation

enum AppError: Error, Equatable {
    case connectionFailed(String)
    case serverError(String)
    case invalidResponse
    case unauthorized
    case sessionNotFound
    case fileNotFound(String)
    case operationFailed(String)
    case unknown(String)

    var localizedDescription: String {
        switch self {
        case .connectionFailed(let detail):
            return "Connection failed: \(detail)"
        case .serverError(let detail):
            return "Server error: \(detail)"
        case .invalidResponse:
            return "Invalid response from server"
        case .unauthorized:
            return "Unauthorized – check username/password"
        case .sessionNotFound:
            return "Session not found"
        case .fileNotFound(let path):
            return "File not found: \(path)"
        case .operationFailed(let detail):
            return "Operation failed: \(detail)"
        case .unknown(let detail):
            return "Unknown error: \(detail)"
        }
    }

    static func from(_ error: Error) -> AppError {
        if let appError = error as? AppError { return appError }
        let errorString = error.localizedDescription
        if errorString.contains("401") || errorString.contains("Unauthorized") { return .unauthorized }
        if errorString.contains("invalid URL") || errorString.contains("Invalid URL") { return .operationFailed("Invalid base URL") }
        if errorString.contains("HTTP") { return .serverError(errorString) }
        let nsError = error as NSError
        if nsError.domain == NSURLErrorDomain { return .connectionFailed(errorString) }
        return .unknown(errorString)
    }
}

extension AppError {
    var isConnectionError: Bool {
        if case .connectionFailed = self { return true }
        return false
    }

    var isRecoverable: Bool {
        switch self {
        case .connectionFailed, .unauthorized, .serverError: return true
        case .invalidResponse, .sessionNotFound, .fileNotFound, .operationFailed, .unknown: return false
        }
    }
}
