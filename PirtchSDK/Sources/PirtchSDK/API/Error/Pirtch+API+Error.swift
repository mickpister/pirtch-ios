//
//  Pirtch+API+Error.swift
//  
//
//  Created by MainasuK Cirno on 2021/1/26.
//

import Foundation
import enum NIOHTTP1.HTTPResponseStatus

extension Pirtch.API {
    public struct Error: Swift.Error {
        
        public var httpResponseStatus: HTTPResponseStatus?
        public var pirtchError: PirtchError?
        
        init(
            httpResponseStatus: HTTPResponseStatus?,
            pirtchError: Pirtch.API.Error.PirtchError?
        ) {
            self.httpResponseStatus = httpResponseStatus
            self.pirtchError = pirtchError
        }
        
        init(
            httpResponseStatus: HTTPResponseStatus,
            error: Pirtch.Entity.Error
        ) {
            self.init(
                httpResponseStatus: httpResponseStatus,
                pirtchError: PirtchError(error: error)
            )
        }
        
    }
}
