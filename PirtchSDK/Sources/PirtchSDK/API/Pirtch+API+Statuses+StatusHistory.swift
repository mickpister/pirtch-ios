// Copyright © 2023 Mastodon gGmbH. All rights reserved.

import Foundation
import Combine

extension Pirtch.API.Statuses {
    private static func historyEndpointURL(domain: String, statusID: Pirtch.Entity.Status.ID) -> URL {
        return Pirtch.API.endpointURL(domain: domain)
            .appendingPathComponent("statuses")
            .appendingPathComponent(statusID)
            .appendingPathComponent("history")
    }

    private static func statusSourceEndpointURL(domain: String, statusID: Pirtch.Entity.Status.ID) -> URL {
        return Pirtch.API.endpointURL(domain: domain)
            .appendingPathComponent("statuses")
            .appendingPathComponent(statusID)
            .appendingPathComponent("source")
    }

    public static func statusSource(
        forStatusID statusID: Pirtch.Entity.Status.ID,
        session: URLSession,
        domain: String,
        authorization: Pirtch.API.OAuth.Authorization?
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.StatusSource>, Error> {
        let url = statusSourceEndpointURL(domain: domain, statusID: statusID)
        let request = Pirtch.API.get(url: url, authorization: authorization)

        RateLimitViewModel.shared.didMakeRequest("status source for \(statusID)")
        return session.dataTaskPublisher(for: request)
            .tryMap { (data: Data, response: URLResponse) in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.StatusSource.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()

    }


    /// Get all known versions of a status, including the initial and current states.
    ///
    /// - Since: 3.5.0
    ///
    /// # Last Update
    ///
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/statuses/#history)
    ///
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - statusID: id for status
    ///   - authorization: User token. Could be nil if status is public
    /// - Returns: `AnyPublisher` contains `StatusEdit` nested in the response
    public static func editHistory(
        forStatusID statusID: Pirtch.Entity.Status.ID,
        session: URLSession,
        domain: String,
        authorization: Pirtch.API.OAuth.Authorization?
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.StatusEdit]>, Error> {

        let url = historyEndpointURL(domain: domain, statusID: statusID)
        let request = Pirtch.API.get(url: url, authorization: authorization)

        RateLimitViewModel.shared.didMakeRequest("edit history for status \(statusID)")
        return session.dataTaskPublisher(for: request)
            .tryMap { (data: Data, response: URLResponse) in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.StatusEdit].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }

    /// Edit a given status to change its text, sensitivity, media attachments, or poll. Note that editing a poll’s options will reset the votes.
    ///
    /// - Since: 3.5.0
    /// - Version: 4.0.0
    /// # Last Update
    ///   2021/3/18
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/statuses/#edit)
    ///
    /// - Parameters:
    ///   - statusID: ID of the status that is to be edited
    ///   - editStatusQuery: Basically the edits (Status, Emoji, Media...), is a `EditStatusQuery`
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - authorization: User token
    /// - Returns: `AnyPublisher` that contains the updated `Status` nested in the response
    public static func editStatus(
        forStatusID statusID: Pirtch.Entity.Status.ID,
        editStatusQuery: EditStatusQuery,
        session: URLSession,
        domain: String,
        authorization: Pirtch.API.OAuth.Authorization?
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Status>, Error> {
        let url = statusEndpointURL(domain: domain, statusID: statusID)
        let request = Pirtch.API.put(url: url, query: editStatusQuery, authorization: authorization)
        RateLimitViewModel.shared.didMakeRequest("edit status \(statusID)")
        return session.dataTaskPublisher(for: request)
            .tryMap { (data: Data, response: URLResponse) in
                let editedStatus = try Pirtch.API.decode(type: Pirtch.Entity.Status.self, from: data, response: response)
                return Pirtch.Response.Content(value: editedStatus, response: response)
            }
            .eraseToAnyPublisher()
    }
}

extension Pirtch.API.Statuses {

    public struct MediaAttributes: Codable {
        let id: String
        let description: String?
        //TODO: Add focus at some point

        public init(id: String, description: String?) {
            self.id = id
            self.description = description
        }
        
        /// The default implementation would not send a nil description, which would not clear an existing value on the server
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(id, forKey: .id)
            try container.encode(description, forKey: .description)
        }
    }

    public struct Poll: Codable {
        public let options: [String]?
        public let expiresIn: Int?
        public let multipleAnswers: Bool?

        public init(options: [String]?, expiresIn: Int?, multipleAnswers: Bool?) {
            self.options = options
            self.expiresIn = expiresIn
            self.multipleAnswers = multipleAnswers
        }

        enum CodingKeys: String, CodingKey {
            case options
            case expiresIn = "expires_in"
            case multipleAnswers = "multiple_answers"
        }
    }

    public struct EditStatusQuery: Codable, PutQuery {
        public let status: String?
        public let mediaIDs: [String]?
        public let mediaAttributes: [MediaAttributes]?
        public let poll: Poll?
        public let sensitive: Bool?
        public let spoilerText: String?
        public let visibility: Pirtch.Entity.Status.Visibility?
        public let quotability: Pirtch.Entity.Source.QuotePolicy?
        public let language: String?

        public init(
            status: String?,
            mediaIDs: [String]?,
            mediaAttributes: [MediaAttributes]? = nil,
            poll: Poll?,
            sensitive: Bool?,
            spoilerText: String?,
            visibility: Pirtch.Entity.Status.Visibility?,
            quotability: Pirtch.Entity.Source.QuotePolicy?,
            language: String?
        ) {
            self.status = status
            self.mediaIDs = mediaIDs
            self.mediaAttributes = mediaAttributes
            self.poll = poll
            self.sensitive = sensitive
            self.spoilerText = spoilerText
            self.visibility = visibility
            self.quotability = quotability
            self.language = language
        }

        enum CodingKeys: String, CodingKey {
            case status
            case mediaIDs = "media_ids"
            case mediaAttributes = "media_attributes"
            case poll
            case sensitive
            case spoilerText = "spoiler_text"
            case visibility
            case quotability = "quote_approval_policy"
            case language
        }
    }
}
