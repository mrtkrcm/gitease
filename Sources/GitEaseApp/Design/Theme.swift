import SwiftUI

/// Design system for GitEase - Modern, crystal-clear UI
public enum Theme {
    // MARK: - Colors

    public enum Colors {
        // Background colors
        public static let backgroundPrimary = Color(nsColor: .controlBackgroundColor)
        public static let backgroundSecondary = Color(nsColor: .textBackgroundColor)
        public static let backgroundTertiary = Color(nsColor: .unemphasizedSelectedContentBackgroundColor)

        // Text colors
        public static let textPrimary = Color.primary
        public static let textSecondary = Color.secondary
        public static let textTertiary = Color(nsColor: .tertiaryLabelColor)

        // Semantic colors
        public static let addition = Color.green
        public static let deletion = Color.red
        public static let modification = Color.orange
        public static let staged = Color.green
        public static let unstaged = Color.secondary

        // Status colors
        public static let added = Color.green
        public static let modified = Color.blue
        public static let deleted = Color.red
        public static let renamed = Color.orange
        public static let copied = Color.purple

        // UI accents
        public static let accent = Color.accentColor
        public static let divider = Color(nsColor: .separatorColor)
        public static let hover = Color.accentColor.opacity(0.1)
        public static let selected = Color.accentColor.opacity(0.2)
    }

    // MARK: - Typography

    public enum Typography {
        // Code fonts - SF Mono for optimal readability
        public static let code = Font.system(.body, design: .monospaced)
        public static let codeSmall = Font.system(.caption, design: .monospaced)
        public static let codeLarge = Font.system(.title3, design: .monospaced)

        // UI fonts
        public static let title = Font.system(.title, design: .rounded).weight(.semibold)
        public static let headline = Font.system(.headline, design: .rounded)
        public static let body = Font.system(.body)
        public static let callout = Font.system(.callout)
        public static let caption = Font.system(.caption)
        public static let footnote = Font.system(.footnote)

        // File tree
        public static let fileName = Font.system(size: 13, weight: .medium)
        public static let fileStats = Font.system(size: 11, weight: .medium)

        // Line numbers
        public static let lineNumber = Font.system(size: 11, design: .monospaced).weight(.regular)
    }

    // MARK: - Spacing

    public enum Spacing {
        public static let xxs: CGFloat = 2
        public static let xs: CGFloat = 4
        public static let sm: CGFloat = 8
        public static let md: CGFloat = 12
        public static let lg: CGFloat = 16
        public static let xl: CGFloat = 24
        public static let xxl: CGFloat = 32
    }

    // MARK: - Corner Radius

    public enum CornerRadius {
        public static let small: CGFloat = 4
        public static let medium: CGFloat = 8
        public static let large: CGFloat = 12
    }

    // MARK: - Shadows

    public enum Shadows {
        public static let small = Color.black.opacity(0.05)
        public static let medium = Color.black.opacity(0.1)
        public static let large = Color.black.opacity(0.15)
    }

    // MARK: - Icons

    public enum Icons {
        // File status
        public static let added = "plus.circle.fill"
        public static let modified = "pencil.circle.fill"
        public static let deleted = "minus.circle.fill"
        public static let renamed = "arrow.right.circle.fill"
        public static let copied = "doc.on.doc.fill"

        // Staging
        public static let staged = "checkmark.circle.fill"
        public static let unstaged = "circle"
        public static let stage = "plus.circle"
        public static let unstage = "minus.circle"

        // Actions
        public static let refresh = "arrow.clockwise"
        public static let search = "magnifyingglass"
        public static let clear = "xmark.circle.fill"
        public static let copy = "doc.on.doc"

        // View modes
        public static let sideBySide = "square.split.2x1"
        public static let unified = "square.split.1x2"

        // Navigation
        public static let branch = "arrow.triangle.branch"
        public static let stats = "chart.bar.doc.horizontal"
        public static let file = "doc.text"
    }

    // MARK: - Animation

    public enum Animation {
        public static let quick = SwiftUI.Animation.easeInOut(duration: 0.15)
        public static let standard = SwiftUI.Animation.easeInOut(duration: 0.25)
        public static let slow = SwiftUI.Animation.easeInOut(duration: 0.35)
    }
}

// MARK: - View Extensions

public extension View {
    /// Apply crystal-clear card style
    func cardStyle() -> some View {
        self
            .background(Theme.Colors.backgroundSecondary)
            .cornerRadius(Theme.CornerRadius.medium)
            .shadow(color: Theme.Shadows.small, radius: 2, y: 1)
    }

    /// Apply subtle hover effect
    func hoverEffect() -> some View {
        self
            .contentShape(Rectangle())
            .onHover { hovering in
                if hovering {
                    NSCursor.pointingHand.push()
                } else {
                    NSCursor.pop()
                }
            }
    }
}
