//
//  EffectModel.swift
//  EffectsShowcase
//
//  Created by Apsara Kurumbooru Venugopal on 28.06.26.
//

import SwiftUI

struct EffectItem: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let icon: String
    let destination: AnyView
}
