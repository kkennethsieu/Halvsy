//
//  ReceiptImage.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/10/26.
//

import UIKit

enum ReceiptImage {
    // Resizes so the longest side is at most `maxDimension` pixels, then compresses as JPEG
    static func compressed(_ data: Data, maxDimension: CGFloat = 2000) -> Data? {
        guard let image = UIImage(data: data) else { return nil }

        let longest = max(image.size.width, image.size.height)
        let scale = min(1, maxDimension / longest)              // never enlarge
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1                                        // size is in real pixels
        let resized = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
        return resized.jpegData(compressionQuality: 0.7)
    }
}
