//
//  PirtchSDK+API+OAuthTests.swift
//
//
//  Created by MainasuK Cirno on 2021/1/29.
//

import XCTest
import Combine
@testable import PirtchSDK

extension PirtchSDKTests {
    
    func testOAuthAuthorize() throws {
        try _testOAuthAuthorize(domain: domain)
    }
    
    func _testOAuthAuthorize(domain: String) throws {
        let query = Pirtch.API.OAuth.AuthorizeQuery(clientID: "StubClientID", redirectURI: "pirtch://joinmastodon.org/oauth")
        let authorizeURL = Pirtch.API.OAuth.authorizeURL(domain: domain, query: query)
        XCTAssertEqual(
            authorizeURL.absoluteString,
            "\(URL.httpScheme(domain: domain))://\(domain)/oauth/authorize?response_type=code&client_id=StubClientID&redirect_uri=pirtch://joinmastodon.org/oauth&scope=read%20write%20follow%20push"
        )
    }

    func testRevokeToken() throws {
        _testRevokeTokenFail()
    }

    func _testRevokeTokenFail() {
        let theExpectation = expectation(description: "Revoke Instance Information")
        let query = Pirtch.API.OAuth.RevokeTokenQuery(clientID: "StubClientID", clientSecret: "", token: "")
        Pirtch.API.OAuth.revokeToken(session: session, domain: domain, query: query)
            .receive(on: DispatchQueue.main)
            .sink { completion in
                switch completion {
                case .failure:
                    theExpectation.fulfill()
                case .finished:
                    XCTFail("Success in a failed test?")
                }
            } receiveValue: { response in
            }
            .store(in: &disposeBag)

        wait(for: [theExpectation], timeout: 10.0)
    }

}
