//
//  Pirtch+API+Instance.swift
//  
//
//  Created by MainasuK Cirno on 2021-2-5.
//

import Foundation
import Combine

public typealias TranslationLanguages = [String: [String]]

extension Pirtch.API.Instance {

    static func instanceEndpointURL(domain: String) -> URL {
        return Pirtch.API.endpointURL(domain: domain).appendingPathComponent("instance")
    }
    
    /// Information about the server
    ///
    /// - Since: 1.1.0
    /// - Version: 3.3.0
    /// # Last Update
    ///   2021/2/5
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/instance/)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    /// - Returns: `AnyPublisher` contains `Instance` nested in the response
    public static func instance(
        session: URLSession,
        authorization: Pirtch.API.OAuth.Authorization?,
        domain: String
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Instance>, Error>  {
        let request = Pirtch.API.get(url: instanceEndpointURL(domain: domain), authorization: authorization)
        RateLimitViewModel.shared.didMakeRequest("fetch instance \(domain)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value: Pirtch.Entity.Instance

                do {
                    value = try Pirtch.API.decode(type: Pirtch.Entity.Instance.self, from: data, response: response)
                } catch {
                    if let response = response as? HTTPURLResponse, 400 ..< 500 ~= response.statusCode {
                        // For example, AUTHORIZED_FETCH may result in authentication errors
                        value = Pirtch.Entity.Instance(domain: domain)
                    } else {
                        throw error
                    }
                }
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    public static func instance(
        session: URLSession,
        authorization: Pirtch.API.OAuth.Authorization?,
        domain: String
    ) async throws -> Pirtch.Entity.Instance {
        let request = Pirtch.API.get(url: instanceEndpointURL(domain: domain), authorization: authorization)
        RateLimitViewModel.shared.didMakeRequest("instance \(domain)")
        let (data, response) = try await session.data(for: request)
        
        let value: Pirtch.Entity.Instance
        
        do {
            value = try Pirtch.API.decode(type: Pirtch.Entity.Instance.self, from: data, response: response)
        } catch {
            if let response = response as? HTTPURLResponse, 400 ..< 500 ~= response.statusCode {
                // For example, AUTHORIZED_FETCH may result in authentication errors
                value = Pirtch.Entity.Instance(domain: domain)
            } else {
                throw error
            }
        }
        return value
    }

    static func extendedDescriptionEndpointURL(domain: String) -> URL {
        return Pirtch.API.endpointURL(domain: domain).appendingPathComponent("instance").appendingPathComponent("extended_description")
    }

    /// Extended description of the server
    ///
    /// - Returns: A ``PirtchSDK.Pirtch.Entity.ExtendedDescription``
    ///
    /// ## Reference:
    /// [Document](https://docs.joinmastodon.org/methods/instance/#extended_description)
    public static func extendedDescription(
        session: URLSession,
        authorization: Pirtch.API.OAuth.Authorization?,
        domain: String
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.ExtendedDescription>, Error>  {
        let request = Pirtch.API.get(url: extendedDescriptionEndpointURL(domain: domain), authorization: authorization)
        RateLimitViewModel.shared.didMakeRequest("get extended description for instance \(domain)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.ExtendedDescription.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
}
