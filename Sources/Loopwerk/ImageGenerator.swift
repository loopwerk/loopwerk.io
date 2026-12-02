import Foundation
import Saga
import SwiftGD

class ImageGenerator {
  private let background: Image
  private let journalBackground: Image
  private let fontSize: Double
  private let titleFontPath: String
  private let bodyFontPath: String
  private let textColor = Color(hex: 0x2B2B_2BFF)

  init?() {
    guard
      let backgroundURL = Bundle.module.url(forResource: "background", withExtension: "png"),
      let journalBackgroundURL = Bundle.module.url(forResource: "background-journal", withExtension: "png"),
      let backgroundImage = Image(url: backgroundURL),
      let journalBackgroundImage = Image(url: journalBackgroundURL),
      let titleFontURL = Bundle.module.url(forResource: "title", withExtension: "ttf"),
      let bodyFontURL = Bundle.module.url(forResource: "main", withExtension: "ttf")
    else {
      print("Failed to load image generator resources.")
      return nil
    }
    background = backgroundImage
    journalBackground = journalBackgroundImage
    titleFontPath = titleFontURL.path
    bodyFontPath = bodyFontURL.path
    fontSize = 42
  }

  func generate(article: Item<ArticleMetadata>, outputPath: String) {
    let image: Image?
    
    if article.section == .journal {
      image = journalBackground.cloned()
    } else {
      image = background.cloned()
    }
    
    guard let image = image else { return }
    
    let wrappedText = article.title.splitByLineWidth(width: 26)

    // Draw the title on the image
    var offsetY = 160
    for line in wrappedText {
      image.renderText(line, from: Point(x: 90, y: offsetY), fontList: [titleFontPath], color: textColor, size: fontSize)
      offsetY += Int(fontSize) + 26
    }

    // Draw the date on the image
    let dateFormatter = DateFormatter()
    dateFormatter.dateFormat = "MMMM dd, yyyy"
    let date = dateFormatter.string(from: article.date)
    image.renderText(date, from: Point(x: 90, y: 540), fontList: [bodyFontPath], color: textColor, size: 20)

    // Draw the tags on the image
    let tags = article.expandedTags.sorted().map { "#\($0)" }.joined(separator: ", ")
    image.renderText(tags, from: Point(x: 90, y: 580), fontList: [bodyFontPath], color: textColor, size: 20)

    // Save the image as a PNG
    image.write(to: URL(fileURLWithPath: outputPath))
  }
}

extension String {
  /// A simple helper method to break text into lines
  func splitByLineWidth(width: Int) -> [String] {
    return components(separatedBy: .whitespaces).reduce([String]()) { acc, word in
      var acc = acc
      if let last = acc.last, (last + " " + word).count <= width {
        acc[acc.count - 1] = last + " " + word
      } else {
        acc.append(word)
      }
      return acc
    }
  }
}
