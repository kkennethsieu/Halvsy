//
//  HomeScreen.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 11/25/26.
//

import PhotosUI
import SwiftData
import SwiftUI
import VisionKit

struct HomeScreen: View {
    // MARK: Data share with me
    @Binding var path: [Route]
    @Binding var session: SplitSession?

    // MARK: Data Coming In
    @Environment(\.modelContext) private var context
    @Query(sort: \SplitRecord.createdAt, order: .reverse, animation:.default) private var records:
        [SplitRecord]

    // MARK: State I Own
    @State private var item: PhotosPickerItem?
    @State private var errorMsg: String?
    @State private var showErrorMsg = false
    @State private var showCamera = false
    @State private var scanningImage: UIImage?
    @State private var showProfile = false
    @State private var recordToDelete: SplitRecord?

    var body: some View {
        Group {
            if records.isEmpty {
                ContentUnavailableView {
                    Label("No splits yet", systemImage: "receipt")
                } description: {
                    Text("Scan a receipt to split your first bill.")
                } actions: {
                    Button("Try a sample receipt") {
                        Task { await scanSample() }
                    }
                    .buttonStyle(.bordered)
                    .disabled(scanningImage != nil)
                }
            } else {
                ScrollView {
                    ForEach(records) { record in
                        Button {
                            open(record)
                        } label: {
                            SplitRecordRow(record: record)
                        }
                        .transition(.asymmetric(
                            insertion: .opacity,
                            removal: .opacity.combined(with: .scale(scale: 0.9))
                        ))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .swipeActions {
                            Button("Delete", systemImage: "trash") { recordToDelete = record }
                                .tint(.red)
                        }
                        .contextMenu {
                            Button("Delete", systemImage: "trash", role: .destructive) {
                                recordToDelete = record
                            }
                        }
                        .confirmationDialog(
                            "Are you sure you want to delete this record?",
                            isPresented: Binding(
                                get: { recordToDelete != nil },
                                set: { if !$0 { recordToDelete = nil } }
                            ),
                            titleVisibility: .visible,
                            presenting: recordToDelete
                        ) { record in
                            Button("Delete", role: .destructive) {
                                Task {
                                    try? await Task.sleep(for: .milliseconds(300))   // let the dialog close first
                                    withAnimation {
                                        context.delete(record)
                                        try? context.save()
                                    }
                                }
                            }
                        }
                    }
                }
                .listStyle(.plain)
                .buttonStyle(.plain)
            }
        }
        .padding()
        .screenBackground()
        .safeAreaInset(edge: .bottom) { scanButton }
        .navigationTitle("Receipts")
        .toolbar{
            ToolbarItem(placement: .topBarLeading) {
                BrandMark()
            }
            .sharedBackgroundVisibility(.hidden)
            
            ToolbarItem(placement: .topBarTrailing){
                Button("Profile"){
                    showProfile = true
                }
            }
        }
        .toolbar(scanningImage == nil ? .visible : .hidden, for:.navigationBar)
        .task(id: item) {
            await scanPickedPhoto()
        }
        .overlay {
            if let scanningImage {
                ZStack {
                    Rectangle()
                        .fill(.ultraThinMaterial)
                        .ignoresSafeArea()
                    ScanningReceiptView(image: scanningImage)
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: scanningImage != nil)
        .fullScreenCover(isPresented: $showCamera) {
            DocumentCamera(
                onScan: { image in
                    print("Got a Scan", image.size)
                    showCamera = false
                    guard let data = image.jpegData(compressionQuality: 0.9)
                    else {
                        errorMsg =
                            ScanErrors.couldNotLoadImage.localizedDescription
                        return
                    }
                    Task { await process(data) }
                },
                onCancel: {
                    showCamera = false
                }
            )
            .ignoresSafeArea()
            .background(Color.black.ignoresSafeArea())

        }
        .alert(
            "Couldn't scan",
            isPresented: Binding(
                get: { errorMsg != nil },
                set: { if !$0 { errorMsg = nil } }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMsg ?? "")
        }
        .sheet(isPresented: $showProfile){
            ProfileSheet()
        }
    }

    // MARK: - Scan Button
    private var scanButton: some View {
        VStack {
            if VNDocumentCameraViewController.isSupported {
                Button {
                    showCamera = true
                } label: {
                    Label("Take a photo", systemImage: "camera")
                }
                .buttonStyle(.primary)
            }
            
            PhotosPicker(selection: $item, matching: .images) {
                Label(
                    "Choose a photo from library",
                    systemImage: "photos"
                )
                .font(.headline)
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.secondary)
        }
        .padding(.horizontal, Spacing.xl)
        .padding(.vertical, Spacing.md)
        .background(
            Rectangle()
                .fill(Color.screenBackground)
                .mask(
                    LinearGradient(
                        stops: [
                            .init(color: .black.opacity(0),    location: 0),
                            .init(color: .black.opacity(0.1),  location: 0.1),
                            .init(color: .black.opacity(0.3),  location: 0.2),
                            .init(color: .black.opacity(0.6),  location: 0.3),
                            .init(color: .black.opacity(0.85), location: 0.4),
                            .init(color: .black,               location: 0.5)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .padding(.top, -100)
                .ignoresSafeArea(edges: .bottom)
        )
        .disabled(scanningImage != nil)
    }

    private func scanPickedPhoto() async {
        guard let item else { return }

        defer { self.item = nil }

        do {
            guard let data = try await item.loadTransferable(type: Data.self)
            else {
                errorMsg = ScanErrors.couldNotLoadImage.localizedDescription
                return
            }
            await process(data)
        } catch {
            errorMsg = ScanErrors.couldNotLoadImage.localizedDescription
        }
    }

    // MARK: - Actions
    func process(_ data: Data) async {
        defer { scanningImage = nil }
        scanningImage = UIImage(data: data)

        do {
            let (receipt, flatImage) = try await ReceiptScanner().scan(data)
            
            let record = SplitRecord(scanned: receipt)
            record.receiptImage = ReceiptImage.compressed(flatImage)
            context.insert(record)
            session = SplitSession(record: record)
            path = [.people]
        } catch {
            print("🧾 scan failed:", error)
            errorMsg = error.localizedDescription
        }
    }
    
    func scanSample() async {
        guard let image = UIImage(named: "SampleReceipt"),
              let data = image.jpegData(compressionQuality: 0.9)
        else {
            errorMsg = ScanErrors.couldNotLoadImage.localizedDescription
            return
        }
        await process(data)
    }

    private func open(_ record: SplitRecord) {
        session = SplitSession(record: record)
        if record.isCompleted {
            path = [.people, .assign, .summary]
        } else {
            path = record.data.people.isEmpty ? [.people] : [.people, .assign]
        }
    }

}
#if DEBUG
#Preview {
    @Previewable @State var path: [Route] = []
    @Previewable @State var session: SplitSession?

    NavigationStack {
        HomeScreen(path: $path, session: $session)
            .environment(SplitSession.preview)
    }
}
#endif
