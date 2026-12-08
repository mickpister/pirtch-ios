//
//  Pirtch+API+Error+PirtchAPIError.swift
//  
//
//  Created by MainasuK Cirno on 2021/1/27.
//

import Foundation

extension Pirtch.API.Error {
    public enum PirtchError: Swift.Error {
        case generic(error: Pirtch.Entity.Error)
        case decodeError(message: String)
        
        init(error: Pirtch.Entity.Error) {
            self = .generic(error: error)
        }
    }
}

// MARK: - LocalizedError
extension Pirtch.API.Error.PirtchError: LocalizedError {
    
    public var errorDescription: String? {
        switch self {
        case .generic(let error):
            return error.error
        case .decodeError(let message):
            return message
        }
    }
    
    public var failureReason: String? {
        switch self {
        case .generic(let error):
            return error.errorDescription
        case .decodeError(let message):
            return message
        }
    }
    
}
