//
//  InvertedCircleView.swift
//  HaruFit
//
//  Created by Angelo Andrioli Netho on 12/10/25.
//


import SwiftUI

struct InvertedCircleView: View {
    
    @Binding var width: CGFloat
    @Binding var height: CGFloat
    
    var body: some View {
        ZStack {
            Color.white
            
            Circle()
                .frame(width: width, height: height)
                .blendMode(.destinationOut)
        }
        .compositingGroup()
        .allowsHitTesting(false)
    }
}

