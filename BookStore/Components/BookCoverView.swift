import SwiftUI

/// Book cover. Falls back to a deterministic, title-colored placeholder when
/// there is no image (all mock data), so lists never look empty.
struct BookCoverView: View {
    let url: URL?
    let title: String
    var author: String = ""

    init(url: URL?, title: String, author: String = "") {
        self.url = url
        self.title = title
        self.author = author
    }

    init(book: Book) {
        self.init(url: book.coverURL, title: book.title, author: book.author)
    }

    var body: some View {
        Group {
            if let url {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image): image.resizable().scaledToFill()
                    case .empty: ZStack { AppColor.cardBackground; ProgressView() }
                    default: fallback
                    }
                }
            } else {
                fallback
            }
        }
        .aspectRatio(2 / 3, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: Radius.card))
        .overlay(RoundedRectangle(cornerRadius: Radius.card).strokeBorder(.black.opacity(0.08)))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title.isEmpty ? "Book cover" : "Cover of \(title)")
    }

    private var fallback: some View {
        ZStack {
            LinearGradient(colors: [baseColor, baseColor.opacity(0.65)], startPoint: .topLeading, endPoint: .bottomTrailing)
            VStack(spacing: Spacing.xs) {
                Text(title)
                    .font(.system(size: 15, weight: .bold, design: .serif))
                    .lineLimit(4)
                    .multilineTextAlignment(.center)
                if !author.isEmpty {
                    Text(author)
                        .font(.system(size: 10, design: .serif))
                        .lineLimit(1)
                        .opacity(0.85)
                }
            }
            .minimumScaleFactor(0.4)
            .foregroundStyle(.white)
            .padding(Spacing.s)
        }
    }

    /// Stable across launches (unlike `hashValue`).
    private var baseColor: Color {
        let palette: [Color] = [.indigo, .teal, .brown, .purple, .orange, .pink, .mint, .blue]
        let seed = title.unicodeScalars.reduce(0) { $0 &+ Int($1.value) }
        return palette[seed % palette.count]
    }
}

#Preview {
    HStack {
        BookCoverView(book: MockData.books[0]).frame(width: 120)
        BookCoverView(book: MockData.books[2]).frame(width: 120)
    }
    .padding()
}
