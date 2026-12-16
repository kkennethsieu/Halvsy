//
//  Flatten.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 11/25/26.
//

// Used to flatten an image before sending to parser in the case of a tilted image

import CoreImage
import CoreImage.CIFilterBuiltins
import Vision


struct Quad {
    let tl, tr, bl, br: NormalizedPoint
}

func flatten(_ data: Data) async -> Data {
    // Apply EXIF orientation so Vision's coordinates match the pixels
    guard let image = CIImage(data: data, options: [.applyOrientationProperty: true]) else { return data }

    guard let quad = await receiptCorners(in: image) else {
        return data
    }
    
    let xs = [quad.tl.x, quad.tr.x, quad.bl.x, quad.br.x]
    let ys = [quad.tl.y, quad.tr.y, quad.bl.y, quad.br.y]
    let coverage = (xs.max()! - xs.min()!) * (ys.max()! - ys.min()!)
    guard coverage > 0.15 else { return data }

    // Normalized (0–1) → pixel coordinates
    let e = image.extent
    func pt(_ p: NormalizedPoint) -> CGPoint {
        CGPoint(x: e.minX + p.x * e.width, y: e.minY + p.y * e.height)
    }

    let filter = CIFilter.perspectiveCorrection()
    filter.inputImage = image
    filter.topLeft = pt(quad.tl)
    filter.topRight = pt(quad.tr)
    filter.bottomLeft = pt(quad.bl)
    filter.bottomRight = pt(quad.br)

    guard let output = filter.outputImage,
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
        let flatData = CIContext().jpegRepresentation(
            of: output,
            colorSpace: colorSpace
        )
    else {
        return data
    }

    return flatData
}

func receiptCorners(in image: CIImage) async -> Quad? {
    // 1. Apple's document detector
    if let doc = try? await DetectDocumentSegmentationRequest().perform(on: image) {
        return Quad(tl: doc.topLeft, tr: doc.topRight, bl: doc.bottomLeft, br: doc.bottomRight)
    }

    // 2. Backup: rectangle detector, loosened for long, thin receipts
    var request = DetectRectanglesRequest()
    request.minimumAspectRatio = 0.1      // default 0.5 rejects receipts
    request.maximumAspectRatio = 1.0
    request.minimumSize = 0.2             // at least 20% of the image
    request.quadratureToleranceDegrees = 20
    request.maximumObservations = 1

    if let rect = try? await request.perform(on: image).first {
        #if DEBUG
        print("✂️ Corners from rectangle detector")
        #endif
        return Quad(tl: rect.topLeft, tr: rect.topRight, bl: rect.bottomLeft, br: rect.bottomRight)
    }

    return nil
}
