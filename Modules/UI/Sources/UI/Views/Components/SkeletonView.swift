//
//  SkeletonView.swift
//  UI
//
//  Created by IOS-Developer on 08/11/2025.
//

import SwiftUI

/// Skeleton loading placeholder view
public struct SkeletonView: View {
    @State private var isAnimating = false
    
    public init() {}
    
    public var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color.gray.opacity(0.2))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.gray.opacity(0.2),
                                Color.gray.opacity(0.4),
                                Color.gray.opacity(0.2)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .offset(x: isAnimating ? 200 : -200)
            )
            .clipped()
            .onAppear {
                withAnimation(
                    Animation.linear(duration: 1.5)
                        .repeatForever(autoreverses: false)
                ) {
                    isAnimating = true
                }
            }
    }
}

/// Skeleton view for character list item
public struct CharacterListItemSkeleton: View {
    public init() {}
    
    public var body: some View {
        HStack(spacing: 16) {
            SkeletonView()
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            
            VStack(alignment: .leading, spacing: 8) {
                SkeletonView()
                    .frame(height: 20)
                    .frame(maxWidth: 200)
                
                SkeletonView()
                    .frame(height: 16)
                    .frame(maxWidth: 150)
                
                SkeletonView()
                    .frame(height: 16)
                    .frame(maxWidth: 100)
            }
            
            Spacer()
        }
        .padding()
    }
}

