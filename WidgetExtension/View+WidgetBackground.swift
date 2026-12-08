// Copyright © 2024 Pirtch gGmbH. All rights reserved.

import SwiftUI

extension View {
    func emptyWidgetBackground() -> some View {
        widgetBackground(EmptyView())
    }
    
    func widgetBackground(_ backgroundView: some View) -> some View {
        return containerBackground(for: .widget) {
            backgroundView
        }
    }
}
