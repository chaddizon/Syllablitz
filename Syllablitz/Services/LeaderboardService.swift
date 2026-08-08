import Foundation
import CloudKit

struct LeaderboardEntry: Identifiable {
    let id: String
    let name: String
    let score: Int
    let avatar: AvatarConfig?
    let date: Date
}

/// Shared per-level-code leaderboard, backed by CloudKit's *public*
/// database — this is the one piece of state that genuinely needs to be
/// visible across different players' devices, so UserDefaults (which is
/// local-only) can't do this job; a shared backend is required.
///
/// ONE-TIME SETUP REQUIRED before this will work:
/// 1. In Xcode, select the app target → Signing & Capabilities →
///    "+ Capability" → add "iCloud" → check "CloudKit".
/// 2. This creates a default container (iCloud.<your-bundle-id>). Open
///    it in CloudKit Console (icloud.developer.apple.com) or let Xcode's
///    schema auto-create the "LeaderboardEntry" record type on first
///    write in development mode.
/// 3. Record type "LeaderboardEntry" needs fields: levelCode (String),
///    playerName (String), score (Int64), avatarNoggin (String),
///    avatarFace (String), avatarAccessory (String).
/// 4. Before shipping, promote the schema from Development to
///    Production in CloudKit Console, and mark the record type
///    queryable/sortable on "score" and "levelCode".
///
/// Without that setup, calls here will fail gracefully (see error
/// handling below) rather than crash — the game just won't show a
/// leaderboard until CloudKit is configured.
final class LeaderboardService {
    static let shared = LeaderboardService()

    private lazy var container = CKContainer.default()
    private lazy var publicDatabase = container.publicCloudDatabase
    private let recordType = "LeaderboardEntry"

    private init() {}

    /// Submits a score, then returns the current top entries for that
    /// level code (submit-then-refetch keeps this simple; a production
    /// version might combine these into one round-trip).
    func submitScore(
        levelCode: String,
        playerName: String,
        score: Int,
        avatar: AvatarConfig,
        completion: @escaping (Result<[LeaderboardEntry], Error>) -> Void
    ) {
        let record = CKRecord(recordType: recordType)
        record["levelCode"] = levelCode as CKRecordValue
        record["playerName"] = playerName as CKRecordValue
        record["score"] = score as CKRecordValue
        record["avatarNoggin"] = avatar.noggin as CKRecordValue
        record["avatarFace"] = avatar.face as CKRecordValue
        record["avatarAccessory"] = avatar.accessory as CKRecordValue

        publicDatabase.save(record) { [weak self] _, error in
            guard let self else { return }
            if let error {
                print("LeaderboardService: save failed — \(error)")
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
            print("LeaderboardService: save succeeded for levelCode \(levelCode), score \(score)")
            // CloudKit is eventually consistent — querying immediately
            // after a save doesn't always reflect it yet. A brief pause
            // gives the server a moment to catch up before we ask for
            // the updated list. Not a guarantee, but meaningfully more
            // reliable in practice.
            DispatchQueue.global().asyncAfter(deadline: .now() + 0.6) {
                self.fetchTop(levelCode: levelCode, limit: 20, completion: completion)
            }
        }
    }

    func fetchTop(
        levelCode: String,
        limit: Int = 8,
        completion: @escaping (Result<[LeaderboardEntry], Error>) -> Void
    ) {
        let predicate = NSPredicate(format: "levelCode == %@", levelCode)
        let query = CKQuery(recordType: recordType, predicate: predicate)
        query.sortDescriptors = [NSSortDescriptor(key: "score", ascending: false)]

        let operation = CKQueryOperation(query: query)
        operation.resultsLimit = limit

        var entries: [LeaderboardEntry] = []
        operation.recordMatchedBlock = { recordID, result in
            switch result {
            case .success(let record):
                guard
                    let playerName = record["playerName"] as? String,
                    let score = record["score"] as? Int
                else { return }

                let avatar: AvatarConfig?
                if let noggin = record["avatarNoggin"] as? String,
                   let face = record["avatarFace"] as? String,
                   let accessory = record["avatarAccessory"] as? String {
                    avatar = AvatarConfig(noggin: noggin, face: face, accessory: accessory)
                } else {
                    avatar = nil
                }

                entries.append(LeaderboardEntry(
                    id: recordID.recordName,
                    name: playerName,
                    score: score,
                    avatar: avatar,
                    date: record.creationDate ?? Date()
                ))
            case .failure:
                break
            }
        }
        operation.queryResultBlock = { result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    completion(.success(entries))
                case .failure(let error):
                    print("LeaderboardService: fetch failed — \(error)")
                    completion(.failure(error))
                }
            }
        }
        publicDatabase.add(operation)
    }
}
