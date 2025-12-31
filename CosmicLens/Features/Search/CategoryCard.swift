//
//  CategoryCard.swift
//  CosmicLens
//
//  Created by Noel Franceschi on 12/30/25.
//

import SwiftUI

struct CategoryCard: View {
    let category: ImageCategory
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: category.iconName)
                    .font(.system(size: 28))
                Text(category.rawValue)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(category.description)
                    .font(.caption2)
                    .foregroundColor(.gray)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .padding(.horizontal, 8)
            .background(Color.gray.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: Constants.Layout.cornerRadiusMedium))
        }
        .foregroundColor(.white)
    }
}

#Preview {
    HStack(spacing: 12) {
        CategoryCard(category: .nircam, action: {})
        CategoryCard(category: .miri, action: {})
    }
    .padding()
    .background(Color.black)
}
