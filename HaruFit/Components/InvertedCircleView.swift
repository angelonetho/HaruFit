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
            // Cor de fundo principal (pode ser um gradiente, imagem, etc.)
            Color.white
            
            // Círculo "invertido"
            Circle()
                .frame(width: width, height: height)
                // Faz o círculo recortar o fundo
                .blendMode(.destinationOut)
        }
        // Necessário para que o blend funcione
        .compositingGroup()
        // Colore o fundo visível
        //.background(Color.white)
        //.ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

