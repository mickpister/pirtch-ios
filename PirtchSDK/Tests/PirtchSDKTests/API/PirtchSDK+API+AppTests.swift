//
//  PirtchSDK+API+AppTests.swift
//  
//
//  Created by MainasuK Cirno on 2021/1/29.
//

import XCTest
import Combine
@testable import PirtchSDK

extension PirtchSDKTests {
    
    func testCreateAnApplication() async throws {
        try await _testCreateAnApplication(domain: domain)
    }
    
    func _testCreateAnApplication(domain: String) async throws {
        let query = Pirtch.API.App.CreateQuery(
            clientName: "XCTest",
            redirectURIs: "pirtch://joinmastodon.org/oauth",
            website: nil
        )
        let response = try await Pirtch.API.App.create(session: session, domain: domain, query: query)
        XCTAssertEqual(response.name, "XCTest")
        XCTAssertEqual(response.website, nil)
        XCTAssertEqual(response.redirectURI, "urn:ietf:wg:oauth:2.0:oob")
    }

}

extension PirtchSDKTests {
    
    func testVerifyAppCredentials() throws {
        try _testVerifyAppCredentials(domain: domain, accessToken: testToken)
    }
    
    func _testVerifyAppCredentials(domain: String, accessToken: String) throws {
        let theExpectation = expectation(description: "Verify App Credentials")
        
        let authorization = Pirtch.API.OAuth.Authorization(accessToken: accessToken, domain: domain)
        Pirtch.API.App.verifyCredentials(
            session: session,
            domain: domain,
            authorization: authorization
        )
        .receive(on: DispatchQueue.main)
        .sink { completion in
            switch completion {
            case .failure(let error):
                XCTFail(error.localizedDescription)
            case .finished:
                break
            }
        } receiveValue: { response in
            XCTAssertEqual(response.value.name, "XCTest")
            XCTAssertEqual(response.value.website, nil)
            theExpectation.fulfill()
        }
        .store(in: &disposeBag)
        
        wait(for: [theExpectation], timeout: 5.0)
    }
    
}
