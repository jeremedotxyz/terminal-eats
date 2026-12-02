import SwiftUI

extension Font {
    // Display
    static let teDisplay    = Font.system(size: 32, weight: .bold,   design: .rounded)
    static let teTitle      = Font.system(size: 22, weight: .bold,   design: .rounded)
    static let teTitle2     = Font.system(size: 18, weight: .semibold, design: .rounded)
    static let teHeadline   = Font.system(size: 15, weight: .semibold, design: .default)

    // Body
    static let teBody       = Font.system(size: 15, weight: .regular, design: .default)
    static let teBodyMedium = Font.system(size: 15, weight: .medium,  design: .default)
    static let teCallout    = Font.system(size: 13, weight: .regular, design: .default)
    static let teCaption    = Font.system(size: 11, weight: .medium,  design: .default)
    static let teCaption2   = Font.system(size: 10, weight: .regular, design: .default)
}
