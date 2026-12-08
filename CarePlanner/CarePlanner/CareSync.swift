//
//  CareSync.swift
//  CarePlanner
//
//  Raw materials, recipes, batches and the shelf kept alike on every
//  device of the same Apple ID through the private CloudKit database
//  (container iCloud.de.hpm64625.CarePlanner, zone "CarePlanner"), built
//  like CookPlanner's CloudSync: CKSyncEngine sends what changed and
//  fetches what other devices changed — at launch, when the app comes to
//  the front, and on CloudKit's silent pushes. No account, no server of
//  our own.
//
//  One record per entry ("Material", "Recipe", "Batch", "Stock"), the entry
//  as JSON in "payload" with its format in "format", so a record of a later
//  format is left alone instead of half read. Record names are
//  "<kind>-<id>". The local store stays the truth on each device; this
//  class only carries changes. When two devices changed the same record,
//  the later change wins — also across a relaunch, as the time of every
//  local change is kept on disk. Saves CloudKit refused for lack of space
//  are kept and sent again; the shopping list and the settings stay per
//  device.
//

import BakePlannerCore
import CloudKit
import Foundation
import Observation

@Observable @MainActor
final class CareSync: CKSyncEngineDelegate {

    static let shared = CareSync()
    static let containerID = "iCloud.de.hpm64625.CarePlanner"
    /// The payload format this build writes and reads.
    static let payloadFormat = 1

    /// Whether iCloud can be used, for the settings.
    enum Status: Equatable {
        case unknown, available, noAccount, restricted, failed(String)
    }

    private(set) var status: Status = .unknown
    private(set) var lastSync: Date?
    /// Another Apple ID signed in: whether this device's data goes up to it
    /// is asked, not assumed.
    private(set) var accountSwitchPending = false

    @ObservationIgnored private var engine: CKSyncEngine?
    @ObservationIgnored private weak var library: CareLibrary?
    @ObservationIgnored private let zoneID = CKRecordZone.ID(zoneName: "CarePlanner")
    @ObservationIgnored private var systemFields: [String: Data] = [:]
    @ObservationIgnored private var localEdits: [String: Date] = [:] { didSet { persistExtrasSoon() } }
    @ObservationIgnored private var deferredSaves: Set<String> = [] { didSet { persistExtrasSoon() } }
    @ObservationIgnored private var unreadable: Set<String> = [] { didSet { persistExtrasSoon() } }
    @ObservationIgnored private var loadingExtras = false
    /// A write of the extras is due; one write covers every change of the
    /// same turn (a fetch touches the three sets many times in a row).
    @ObservationIgnored private var extrasWritePending = false

    private let folder: URL
    private var stateURL: URL { folder.appendingPathComponent("sync-state.json") }
    private var fieldsURL: URL { folder.appendingPathComponent("sync-records.json") }
    private var extrasURL: URL { folder.appendingPathComponent("sync-extras.json") }

    private struct Extras: Codable {
        var localEdits: [String: Date] = [:]
        var deferredSaves: Set<String> = []
        var unreadable: Set<String> = []
    }

    private init() {
        folder = URL.applicationSupportDirectory.appendingPathComponent("CarePlanner", isDirectory: true)
    }

    // MARK: Starting

    /// Starts the engine once; on the very first start everything already
    /// on this device is sent, so what was there before the sync comes along.
    func start(library: CareLibrary) {
        guard engine == nil else { return }
        self.library = library
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        if let data = try? Data(contentsOf: fieldsURL), let fields = try? JSONDecoder().decode([String: Data].self, from: data) {
            systemFields = fields
        }
        if let data = try? Data(contentsOf: extrasURL), let extras = try? JSONDecoder().decode(Extras.self, from: data) {
            loadingExtras = true
            localEdits = extras.localEdits
            deferredSaves = extras.deferredSaves
            unreadable = extras.unreadable
            loadingExtras = false
        }
        let state = (try? Data(contentsOf: stateURL))
            .flatMap { try? JSONDecoder().decode(CKSyncEngine.State.Serialization.self, from: $0) }
        let container = CKContainer(identifier: Self.containerID)
        engine = CKSyncEngine(CKSyncEngine.Configuration(database: container.privateCloudDatabase,
                                                         stateSerialization: state, delegate: self))
        if state == nil { sendEverything() }
        retryDeferredSaves()
        Task { await refreshStatus() }
    }

    func resolveAccountSwitch(uploadLocalData: Bool) {
        accountSwitchPending = false
        if uploadLocalData { sendEverything() }
    }

    /// Fetches what the other devices changed and sends what waits; called
    /// when the app comes to the front and from the settings.
    func fetchNow() async {
        guard let engine else { return }
        await refreshStatus()
        retryDeferredSaves()
        do {
            try await engine.fetchChanges()
            try await engine.sendChanges()
            lastSync = .now
        } catch {
            // The engine retries by itself; the settings show the status.
        }
    }

    private func refreshStatus() async {
        do {
            switch try await CKContainer(identifier: Self.containerID).accountStatus() {
            case .available: status = .available
            case .noAccount: status = .noAccount
            case .restricted, .temporarilyUnavailable: status = .restricted
            default: status = .unknown
            }
        } catch {
            status = .failed(error.localizedDescription)
        }
    }

    private func retryDeferredSaves() {
        guard let engine, !deferredSaves.isEmpty else { return }
        engine.state.add(pendingRecordZoneChanges: deferredSaves.map { .saveRecord(recordID($0)) })
        deferredSaves = []
    }

    private func persistExtrasSoon() {
        guard !loadingExtras, !extrasWritePending else { return }
        extrasWritePending = true
        Task { @MainActor in
            self.extrasWritePending = false
            self.persistExtras()
        }
    }

    private func persistExtras() {
        guard !loadingExtras else { return }
        let extras = Extras(localEdits: localEdits, deferredSaves: deferredSaves, unreadable: unreadable)
        if let data = try? JSONEncoder().encode(extras) { try? data.write(to: extrasURL, options: .atomic) }
    }

    private func sendEverything() {
        guard let engine, let library else { return }
        engine.state.add(pendingDatabaseChanges: [.saveZone(CKRecordZone(zoneID: zoneID))])
        let names = library.materials.map { CareRecordKind.material.recordName($0.id) }
            + library.recipes.map { CareRecordKind.recipe.recordName($0.id) }
            + library.batches.map { CareRecordKind.batch.recordName($0.id) }
            + library.stockItems.map { CareRecordKind.stock.recordName($0.id) }
            + library.stirDays.map { CareRecordKind.stirDay.recordName($0.id) }
        engine.state.add(pendingRecordZoneChanges: names.map { .saveRecord(recordID($0)) })
    }

    // MARK: Local changes

    /// A save or removal in this app (SyncingCosmeticStore).
    func changed(_ kind: CareRecordKind, id: String, deleted: Bool) {
        guard let engine else { return }
        let name = kind.recordName(id)
        if deleted {
            localEdits[name] = nil
            engine.state.add(pendingRecordZoneChanges: [.deleteRecord(recordID(name))])
        } else {
            localEdits[name] = .now
            engine.state.add(pendingRecordZoneChanges: [.saveRecord(recordID(name))])
        }
    }

    private func recordID(_ name: String) -> CKRecord.ID {
        CKRecord.ID(recordName: name, zoneID: zoneID)
    }

    // MARK: Records

    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }()

    /// The record for a pending save, from what this device has now; nil
    /// when the entry is gone meanwhile or this build could not read it.
    private func record(for id: CKRecord.ID) -> CKRecord? {
        let name = id.recordName
        guard !unreadable.contains(name), let library, let (kind, entryID) = CareRecordKind.parse(name) else { return nil }
        let payload: Data?
        switch kind {
        case .material: payload = library.materialsByID[entryID].flatMap { try? Self.encoder.encode($0) }
        case .recipe: payload = library.recipe(id: entryID).flatMap { try? Self.encoder.encode($0) }
        case .batch: payload = library.batches.first { $0.id == entryID }.flatMap { try? Self.encoder.encode($0) }
        case .stock: payload = library.stockItems.first { $0.id == entryID }.flatMap { try? Self.encoder.encode($0) }
        case .stirDay: payload = library.stirDays.first { $0.id == entryID }.flatMap { try? Self.encoder.encode($0) }
        }
        guard let payload else { return nil }
        let record = baseRecord(type: kind.recordType, id: id)
        record["payload"] = payload as CKRecordValue
        record["format"] = Self.payloadFormat as CKRecordValue
        // Recipes and batches take their photo along as an asset.
        let photoID: String?
        switch kind {
        case .recipe: photoID = library.recipe(id: entryID)?.photoID
        case .batch: photoID = library.batches.first { $0.id == entryID }?.photoID
        case .material, .stock, .stirDay: photoID = nil
        }
        if kind == .recipe || kind == .batch {
            if let photoID, CarePhotoStore.exists(photoID) {
                record["photo"] = CKAsset(fileURL: CarePhotoStore.url(photoID))
            } else {
                record["photo"] = nil as CKAsset?
            }
        }
        return record
    }

    private func baseRecord(type: CKRecord.RecordType, id: CKRecord.ID) -> CKRecord {
        if let data = systemFields[id.recordName], let coder = try? NSKeyedUnarchiver(forReadingFrom: data) {
            coder.requiresSecureCoding = true
            defer { coder.finishDecoding() }
            if let record = CKRecord(coder: coder) { return record }
        }
        return CKRecord(recordType: type, recordID: id)
    }

    private func remember(_ record: CKRecord) {
        let coder = NSKeyedArchiver(requiringSecureCoding: true)
        record.encodeSystemFields(with: coder)
        coder.finishEncoding()
        systemFields[record.recordID.recordName] = coder.encodedData
    }

    private func persistFields() {
        if let data = try? JSONEncoder().encode(systemFields) { try? data.write(to: fieldsURL, options: .atomic) }
    }

    /// Reads records other devices changed into one batch for the library;
    /// a record of a later format, or one this build cannot decode, is
    /// marked and never written back from here.
    private func apply(_ records: [CKRecord]) {
        var remote = CareLibrary.RemoteChanges()
        let decoder = JSONDecoder()
        for record in records {
            let name = record.recordID.recordName
            // Changed here and not yet sent: the later change wins, as when
            // sending; keep the server's fields so the save goes through.
            if let local = localEdits[name], local > (record.modificationDate ?? .distantPast) {
                remember(record)
                unreadable.remove(name)
                continue
            }
            let format = record["format"] as? Int ?? 1
            guard format <= Self.payloadFormat, let data = record["payload"] as? Data,
                  let (kind, _) = CareRecordKind.parse(name) else {
                unreadable.insert(name)
                continue
            }
            var read = true
            switch kind {
            case .material: if let value = try? decoder.decode(CosmeticMaterial.self, from: data) { remote.materials.append(value) } else { read = false }
            case .recipe:
                if let value = try? decoder.decode(CosmeticRecipe.self, from: data) {
                    takePhoto(of: record, as: value.photoID)
                    remote.recipes.append(value)
                } else { read = false }
            case .batch:
                if let value = try? decoder.decode(CosmeticBatch.self, from: data) {
                    takePhoto(of: record, as: value.photoID)
                    remote.batches.append(value)
                } else { read = false }
            case .stock: if let value = try? decoder.decode(CosmeticStockItem.self, from: data) { remote.stock.append(value) } else { read = false }
            case .stirDay: if let value = try? decoder.decode(CosmeticStirDay.self, from: data) { remote.stirDays.append(value) } else { read = false }
            }
            if read {
                remember(record)
                localEdits[name] = nil
                unreadable.remove(name)
            } else {
                unreadable.insert(name)
            }
        }
        if !remote.isEmpty { library?.applyRemote(remote) }
    }

    /// Copies a fetched record's photo into the photo folder under the id
    /// its entry names, before the entry itself is kept.
    private func takePhoto(of record: CKRecord, as photoID: String?) {
        guard let photoID, !CarePhotoStore.exists(photoID), let url = (record["photo"] as? CKAsset)?.fileURL,
              let data = try? Data(contentsOf: url) else { return }
        // Within the size limit, whatever another device sent.
        CarePhotoStore.write(CarePhotoStore.incoming(data), as: photoID)
    }

    private func removeLocal(_ name: String) {
        systemFields[name] = nil
        localEdits[name] = nil
        unreadable.remove(name)
        deferredSaves.remove(name)
        if let (kind, id) = CareRecordKind.parse(name) { library?.removeRemote(kind, id: id) }
    }

    // MARK: CKSyncEngineDelegate

    func handleEvent(_ event: CKSyncEngine.Event, syncEngine: CKSyncEngine) async {
        switch event {
        case .stateUpdate(let update):
            if let data = try? JSONEncoder().encode(update.stateSerialization) {
                try? data.write(to: stateURL, options: .atomic)
            }

        case .accountChange(let change):
            switch change.changeType {
            case .signIn:
                sendEverything()
            case .switchAccounts:
                systemFields = [:]
                persistFields()
                unreadable = []
                deferredSaves = []
                accountSwitchPending = true
            case .signOut:
                systemFields = [:]
                persistFields()
                unreadable = []
                deferredSaves = []
            @unknown default:
                break
            }
            await refreshStatus()

        case .fetchedDatabaseChanges(let changes):
            // The zone was removed (iCloud data deleted in the settings):
            // what is here stays and is sent again.
            if changes.deletions.contains(where: { $0.zoneID == zoneID }) {
                systemFields = [:]
                persistFields()
                sendEverything()
            }

        case .fetchedRecordZoneChanges(let changes):
            apply(changes.modifications.map(\.record))
            for deletion in changes.deletions { removeLocal(deletion.recordID.recordName) }
            persistFields()
            lastSync = .now

        case .sentRecordZoneChanges(let sent):
            for record in sent.savedRecords {
                remember(record)
                localEdits[record.recordID.recordName] = nil
                deferredSaves.remove(record.recordID.recordName)
            }
            for id in sent.deletedRecordIDs {
                systemFields[id.recordName] = nil
                deferredSaves.remove(id.recordName)
            }
            var retry: [CKSyncEngine.PendingRecordZoneChange] = []
            for failure in sent.failedRecordSaves {
                let id = failure.record.recordID
                switch failure.error.code {
                case .serverRecordChanged:
                    // Changed on another device too: the later change wins.
                    guard let server = failure.error.serverRecord else { break }
                    // A record a later build wrote is never overwritten from here.
                    let newerFormat = (server["format"] as? Int ?? 1) > Self.payloadFormat
                    if !newerFormat, let local = localEdits[id.recordName], local > (server.modificationDate ?? .distantPast) {
                        remember(server)
                        retry.append(.saveRecord(id))
                    } else {
                        apply([server])
                    }
                case .zoneNotFound:
                    syncEngine.state.add(pendingDatabaseChanges: [.saveZone(CKRecordZone(zoneID: zoneID))])
                    systemFields[id.recordName] = nil
                    retry.append(.saveRecord(id))
                case .unknownItem:
                    systemFields[id.recordName] = nil
                    retry.append(.saveRecord(id))
                case .quotaExceeded, .limitExceeded, .assetFileNotFound, .assetFileModified,
                     .serverRejectedRequest, .batchRequestFailed:
                    deferredSaves.insert(id.recordName)
                default:
                    break
                }
            }
            if !retry.isEmpty { syncEngine.state.add(pendingRecordZoneChanges: retry) }
            persistFields()
            lastSync = .now

        default:
            break
        }
    }

    func nextRecordZoneChangeBatch(_ context: CKSyncEngine.SendChangesContext,
                                   syncEngine: CKSyncEngine) async -> CKSyncEngine.RecordZoneChangeBatch? {
        let pending = syncEngine.state.pendingRecordZoneChanges.filter { context.options.scope.contains($0) }
        guard !pending.isEmpty else { return nil }
        var records: [CKRecord.ID: CKRecord] = [:]
        for change in pending {
            if case .saveRecord(let id) = change, let record = record(for: id) { records[id] = record }
        }
        let ready = records
        return await CKSyncEngine.RecordZoneChangeBatch(pendingChanges: pending) { id in ready[id] }
    }
}
