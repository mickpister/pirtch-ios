import XCTest
import Combine
@testable import PirtchSDK

final class PirtchSDKTests: XCTestCase {
    
    var disposeBag = Set<AnyCancellable>()

    let session = URLSession(configuration: .ephemeral)
    var domain: String { PirtchSDKTests.environmentVariable(key: "domain") }

    // TODO: replace with test account token
    var testToken = ""
    
    static func environmentVariable(key: String) -> String {
        return ProcessInfo.processInfo.environment[key]!
    }

}
