import Foundation
import Combine

extension Pirtch.API.V2.Instance {

    private static func instanceEndpointURL(domain: String) -> URL {
        return Pirtch.API.endpointV2URL(domain: domain).appendingPathComponent("instance")
    }
    
    /// Information about the server
    ///
    /// - Since: 4.0.0
    /// - Version: 4.0.0
    /// # Last Update
    ///   2022/12/09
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
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.V2.Instance>, Error>  {
        let request = Pirtch.API.get(
            url: instanceEndpointURL(domain: domain),
            query: nil,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("get instance info for \(domain)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value: Pirtch.Entity.V2.Instance

                do {
                    value = try Pirtch.API.decode(type: Pirtch.Entity.V2.Instance.self, from: data, response: response)
                } catch {
                    if let response = response as? HTTPURLResponse, 400 ..< 500 ~= response.statusCode {
                        // For example, AUTHORIZED_FETCH may result in authentication errors
                        value = Pirtch.Entity.V2.Instance(domain: domain)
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
    ) async throws -> Pirtch.Entity.V2.Instance {
        let request = Pirtch.API.get(
            url: instanceEndpointURL(domain: domain),
            query: nil,
            authorization: authorization
        )
        
        RateLimitViewModel.shared.didMakeRequest("get instance \(domain)")
        let (data, response) = try await session.data(for: request)
        
        let value: Pirtch.Entity.V2.Instance
        
        do {
            value = try Pirtch.API.decode(type: Pirtch.Entity.V2.Instance.self, from: data, response: response)
        } catch {
            if let response = response as? HTTPURLResponse, 400 ..< 500 ~= response.statusCode {
                // For example, AUTHORIZED_FETCH may result in authentication errors
                value = Pirtch.Entity.V2.Instance(domain: domain)
            } else {
                throw error
            }
        }
        return value
    }
}
