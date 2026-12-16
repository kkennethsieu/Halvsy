//
//  ReceiptImageSheet.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/10/26.
//

import SwiftUI

struct ReceiptImageSheet: View {
    // MARK: Data Coming in
    @Environment(\.dismiss) private var dismiss
    let imageData: Data
    
    // MARK: Data I Own
    @State private var scale: CGFloat = 1
    @State private var lastScale: CGFloat = 1
    
    var body: some View {
        NavigationStack{
            ScrollView{
                if let image = UIImage(data: imageData){
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .padding()
                        .gesture(
                            MagnifyGesture()
                                .onChanged { value in
                                    scale = max(1, lastScale * value.magnification)
                                }
                                .onEnded { _ in
                                    lastScale = scale
                                }
                        )
                        .onTapGesture(count: 2) {
                            withAnimation(.spring) {
                                scale = scale > 1 ? 1 : 2.5
                                lastScale = scale
                            }
                        }
                }
            }
            .screenBackground()
            .navigationTitle("Receipt")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

//#Preview {
//    ReceiptImageSheet()
//}
