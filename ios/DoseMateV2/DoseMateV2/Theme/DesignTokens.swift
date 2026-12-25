import SwiftUI

enum DesignTokens {
    enum Colors {
        static let primaryTeal = Color(red: 13/255, green: 148/255, blue: 136/255) // #0D9488
        static let primaryDark = Color(red: 15/255, green: 118/255, blue: 110/255)
        static let accentCoral = Color(red: 244/255, green: 63/255, blue: 94/255)  // #F43F5E
        static let warningAmber = Color(red: 245/255, green: 158/255, blue: 11/255) // #F59E0B
        static let infoIndigo = Color(red: 99/255, green: 102/255, blue: 241/255)  // #6366F1
        static let successGreen = Color(red: 16/255, green: 185/255, blue: 129/255) // #10B981
        
        static let cardBackground = Color(.secondarySystemBackground)
        static let screenBackground = Color(.systemGroupedBackground)
        static let subtleBorder = Color(.separator).opacity(0.4)
    }
    
    enum Dimensions {
        static let cornerRadius: CGFloat = 16
        static let pillCornerRadius: CGFloat = 30
        static let cardPadding: CGFloat = 16
        static let spacingSmall: CGFloat = 8
        static let spacingMedium: CGFloat = 16
        static let spacingLarge: CGFloat = 24
    }
}
