//
//  MessageComposer.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/10/26.
//

import SwiftUI
import MessageUI

struct MessageComposer: UIViewControllerRepresentable {
    
    let recipients: [String]
    let body: String
    let onFinish: () -> Void
    
    static var canSendText: Bool {
        MFMessageComposeViewController.canSendText()
    }
    
    func makeUIViewController(context: Context) -> MFMessageComposeViewController {
        let message = MFMessageComposeViewController()
        message.messageComposeDelegate = context.coordinator
        message.recipients = recipients
        message.body = body
        return message
    }

    func updateUIViewController(_ uiViewController: MFMessageComposeViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onFinish: onFinish)
    }
    
    final class Coordinator: NSObject, MFMessageComposeViewControllerDelegate {
        let onFinish: () -> Void
        
        init(onFinish: @escaping () -> Void){
            self.onFinish = onFinish
        }
        
        func messageComposeViewController(_ controller: MFMessageComposeViewController, didFinishWith result: MessageComposeResult) {
            onFinish()
        }
    }
}
