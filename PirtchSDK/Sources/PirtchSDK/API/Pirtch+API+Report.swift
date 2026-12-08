//
//  File.swift
//  
//
//  Created by ihugo on 2021/4/19.
//

import Combine
import Foundation
import enum NIOHTTP1.HTTPResponseStatus

extension Pirtch.API.Reports {
    static func reportsEndpointURL(domain: String) -> URL {
        Pirtch.API.endpointURL(domain: domain).appendingPathComponent("reports")
    }

    /// File a report
    ///
    /// Version history:
    /// 1.1 - added
    /// 2.3.0 - add forward parameter
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/accounts/reports/)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - query: fileReportQuery query
    ///   - authorization: User token
    /// - Returns: `AnyPublisher` contains status indicate if report sucessfully.
    public static func fileReport(
        session: URLSession,
        domain: String,
        query: Pirtch.API.Reports.FileReportQuery,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Bool>, Error> {
        let request = Pirtch.API.post(
            url: reportsEndpointURL(domain: domain),
            query: query,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("file report")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                guard let response = response as? HTTPURLResponse else {
                    assertionFailure()
                    throw NSError()
                }
                
                if response.statusCode == 200 {
                    return Pirtch.Response.Content(
                        value: true,
                        response: response
                    )
                } else {
                    let httpResponseStatus = HTTPResponseStatus(statusCode: response.statusCode)
                    throw Pirtch.API.Error(
                        httpResponseStatus: httpResponseStatus,
                        pirtchError: nil
                    )
                }
            }
            .eraseToAnyPublisher()
    }
}


public extension Pirtch.API.Reports {
    class FileReportQuery: Codable, PostQuery {
        public let accountID: Pirtch.Entity.Account.ID
        public var statusIDs: [Pirtch.Entity.Status.ID]?
        public var collectionIDs: [Pirtch.Entity.Collection.ID]?
        public var comment: String?
        public let forward: Bool?
         
        public let category: Category?
        public let ruleIDs: [Pirtch.Entity.Instance.Rule.ID]?
        
        enum CodingKeys: String, CodingKey {
            case accountID = "account_id"
            case statusIDs = "status_ids"
            case collectionIDs = "collection_ids"
            case comment
            case forward
            case category
            case ruleIDs = "rule_ids"
            
        }
        
        public enum Category: String, Codable {
            case spam
            case violation
            case other
        }
        
        public init(
            accountID: Pirtch.Entity.Account.ID,
            statusIDs: [Pirtch.Entity.Status.ID]?,
            collectionIDs: [Pirtch.Entity.Collection.ID]?,
            comment: String?,
            forward: Bool?,
            category: Category?,
            ruleIDs: [Pirtch.Entity.Instance.Rule.ID]?
        ) {
            self.accountID = accountID
            self.statusIDs = statusIDs
            self.collectionIDs = collectionIDs
            self.comment = comment
            self.forward = forward
            self.category = category
            self.ruleIDs = ruleIDs
        }
    }
}
