//
//  APIService+CustomEmojiViewModel.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021-3-15.
//

import Foundation
import Combine
import PirtchSDK

extension APIService {

    func customEmoji(
        domain: String,
        authenticationBox: PirtchAuthenticationBox
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.Emoji]>, Error> {

        return Pirtch.API.CustomEmojis.customEmojis(
            session: session,
            domain: domain,
            authorization: authenticationBox.userAuthorization
        )
    }

}
