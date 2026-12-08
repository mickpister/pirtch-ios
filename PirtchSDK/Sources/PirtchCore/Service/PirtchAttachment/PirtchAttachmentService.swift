//
//  PirtchAttachmentService.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021-3-17.
//

import UIKit
import Combine
import PhotosUI
import GameplayKit
import MobileCoreServices
import PirtchSDK

public protocol PirtchAttachmentServiceDelegate: AnyObject {
    func pirtchAttachmentService(_ service: PirtchAttachmentService, uploadStateDidChange state: PirtchAttachmentService.UploadState?)
}

public final class PirtchAttachmentService {
    
    public var disposeBag = Set<AnyCancellable>()
    public weak var delegate: PirtchAttachmentServiceDelegate?
    
    public let identifier = UUID()
        
    // input
    public let context: AppContext
    public var authenticationBox: PirtchAuthenticationBox?
    public let file = CurrentValueSubject<Pirtch.Query.MediaAttachment?, Never>(nil)
    public let description = CurrentValueSubject<String?, Never>(nil)
    
    // output
    public let thumbnailImage = CurrentValueSubject<UIImage?, Never>(nil)
    public let attachment = CurrentValueSubject<Pirtch.Entity.Attachment?, Never>(nil)
    public let error = CurrentValueSubject<Error?, Never>(nil)
    
    public private(set) lazy var uploadStateMachine: GKStateMachine = {
        // exclude timeline middle fetcher state
        let stateMachine = GKStateMachine(states: [
            UploadState.Initial(service: self),
            UploadState.Uploading(service: self),
            UploadState.Processing(service: self),
            UploadState.Fail(service: self),
            UploadState.Finish(service: self),
        ])
        stateMachine.enter(UploadState.Initial.self)
        return stateMachine
    }()
    public lazy var uploadStateMachineSubject = CurrentValueSubject<PirtchAttachmentService.UploadState?, Never>(nil)

    public init(
        context: AppContext,
        pickerResult: PHPickerResult,
        initialAuthenticationBox: PirtchAuthenticationBox?
    ) {
        self.context = context
        self.authenticationBox = initialAuthenticationBox
        // end init
        
        setupServiceObserver()
        
        Just(pickerResult)
            .flatMap { result -> AnyPublisher<Pirtch.Query.MediaAttachment?, Error> in
                if result.itemProvider.hasRepresentationConforming(toTypeIdentifier: UTType.image.identifier, fileOptions: []) {
                    return ItemProviderLoader.loadImageData(from: result).eraseToAnyPublisher()
                }
                if result.itemProvider.hasRepresentationConforming(toTypeIdentifier: UTType.movie.identifier, fileOptions: []) {
                    return ItemProviderLoader.loadVideoData(from: result).eraseToAnyPublisher()
                }
                return Fail(error: AttachmentError.invalidAttachmentType).eraseToAnyPublisher()
            }
            .sink { [weak self] completion in
                guard let self = self else { return }
                switch completion {
                case .failure(let error):
                    self.error.value = error
                    self.uploadStateMachine.enter(UploadState.Fail.self)
                case .finished:
                    break
                }
            } receiveValue: { [weak self] file in
                guard let self = self else { return }
                self.file.value = file
                self.uploadStateMachine.enter(UploadState.Initial.self)
            }
            .store(in: &disposeBag)
    }
    
    public init(
        context: AppContext,
        image: UIImage,
        initialAuthenticationBox: PirtchAuthenticationBox?
    ) {
        self.context = context
        self.authenticationBox = initialAuthenticationBox
        // end init
        
        setupServiceObserver()
        
        file.value = .jpeg(image.jpegData(compressionQuality: 0.75))
        uploadStateMachine.enter(UploadState.Initial.self)
    }
    
    public init(
        context: AppContext,
        documentURL: URL,
        initialAuthenticationBox: PirtchAuthenticationBox?
    ) {
        self.context = context
        self.authenticationBox = initialAuthenticationBox
        // end init
        
        setupServiceObserver()
        
        Just(documentURL)
            .flatMap { documentURL -> AnyPublisher<Pirtch.Query.MediaAttachment, Error> in
                return PirtchAttachmentService.loadAttachment(url: documentURL)
            }
            .sink { [weak self] completion in
                guard let self = self else { return }
                switch completion {
                case .failure(let error):
                    self.error.value = error
                    self.uploadStateMachine.enter(UploadState.Fail.self)
                case .finished:
                    break
                }
            } receiveValue: { [weak self] file in
                guard let self = self else { return }
                self.file.value = file
                self.uploadStateMachine.enter(UploadState.Initial.self)
            }
            .store(in: &disposeBag)

        uploadStateMachine.enter(UploadState.Initial.self)
    }
    
    private func setupServiceObserver() {
        uploadStateMachineSubject
            .sink { [weak self] state in
                guard let self = self else { return }
                self.delegate?.pirtchAttachmentService(self, uploadStateDidChange: state)
            }
            .store(in: &disposeBag)
        
        
        file
            .map { file -> UIImage? in
                guard let file = file else {
                    return nil
                }
                
                switch file {
                case .jpeg(let data), .png(let data):
                    return data.flatMap { UIImage(data: $0) }
                case .gif:
                    // TODO:
                    return nil
                case .other(let url, _, _):
                    guard let url = url, FileManager.default.fileExists(atPath: url.path) else { return nil }
                    let asset = AVURLAsset(url: url)
                    let assetImageGenerator = AVAssetImageGenerator(asset: asset)
                    assetImageGenerator.appliesPreferredTrackTransform = true   // fix orientation
                    do {
                        let cgImage = try assetImageGenerator.copyCGImage(at: CMTimeMake(value: 0, timescale: 1), actualTime: nil)
                        let image = UIImage(cgImage: cgImage)
                        return image
                    } catch {
                        return nil
                    }
                }
            }
            .assign(to: \.value, on: thumbnailImage)
            .store(in: &disposeBag)
    }
    
    
}

extension PirtchAttachmentService {
    public enum AttachmentError: Error {
        case invalidAttachmentType
        case attachmentTooLarge
    }
}

extension PirtchAttachmentService {
    // FIXME: needs reset state for multiple account posting support
    func uploading(pirtchAuthenticationBox: PirtchAuthenticationBox) -> Bool {
        authenticationBox = pirtchAuthenticationBox
        return uploadStateMachine.enter(UploadState.self)
    }
}

extension PirtchAttachmentService: Equatable, Hashable {
    
    public static func == (lhs: PirtchAttachmentService, rhs: PirtchAttachmentService) -> Bool {
        return lhs.identifier == rhs.identifier
    }
    
    public func hash(into hasher: inout Hasher) {
        hasher.combine(identifier)
    }
    
}

extension PirtchAttachmentService {
    
    private static func createWorkingQueue() -> DispatchQueue {
        return DispatchQueue(label: "org.joinpirtch.app.PirtchAttachmentService.\(UUID().uuidString)")
    }
    
    static func loadAttachment(url: URL) -> AnyPublisher<Pirtch.Query.MediaAttachment, Error> {
        guard let uti = UTType(filenameExtension: url.pathExtension) else {
            return Fail(error: AttachmentError.invalidAttachmentType).eraseToAnyPublisher()
        }
        
        if uti.conforms(to: .image) {
            return loadImageAttachment(url: url)
        } else if uti.conforms(to: .movie) {
            return loadVideoAttachment(url: url)
        } else {
            return Fail(error: AttachmentError.invalidAttachmentType).eraseToAnyPublisher()
        }
    }
    
    static func loadImageAttachment(url: URL) -> AnyPublisher<Pirtch.Query.MediaAttachment, Error> {
        Future<Pirtch.Query.MediaAttachment, Error> { promise in
            createWorkingQueue().async {
                do {
                    guard url.startAccessingSecurityScopedResource() else { return }
                    defer { url.stopAccessingSecurityScopedResource() }
                    let imageData = try Data(contentsOf: url)
                    promise(.success(.jpeg(imageData)))
                } catch {
                    promise(.failure(error))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    static func loadVideoAttachment(url: URL) -> AnyPublisher<Pirtch.Query.MediaAttachment, Error> {
        Future<Pirtch.Query.MediaAttachment, Error> { promise in
            createWorkingQueue().async {
                guard url.startAccessingSecurityScopedResource() else { return }
                defer { url.stopAccessingSecurityScopedResource() }
                
                let fileName = UUID().uuidString
                let tempDirectoryURL = FileManager.default.temporaryDirectory
                let fileURL = tempDirectoryURL.appendingPathComponent(fileName).appendingPathExtension(url.pathExtension)
                do {
                    try FileManager.default.createDirectory(at: tempDirectoryURL, withIntermediateDirectories: true, attributes: nil)
                    try FileManager.default.copyItem(at: url, to: fileURL)
                    let file = Pirtch.Query.MediaAttachment.other(fileURL, fileExtension: fileURL.pathExtension, mimeType: UTType.movie.preferredMIMEType ?? "video/mp4")
                    promise(.success(file))
                } catch {
                    promise(.failure(error))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
}
