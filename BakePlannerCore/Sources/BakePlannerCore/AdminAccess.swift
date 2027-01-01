//
//  AdminAccess.swift
//  BakePlannerCore
//

import Foundation

/// The administrators' list in Firestore (`admins/{uid}`, kept in the
/// Firebase console only). An administrator has Pro in every app without
/// the purchase, and the Functions lift the import limits for them. The
/// rules let a signed-in user read their own document and nothing else.
public enum AdminAccess {

    /// The document that exists exactly when `uid` is an administrator.
    public static func document(for uid: String) -> String {
        "admins/\(uid)"
    }

    /// What reading that document through Firestore's REST interface says:
    /// 200 means listed, 404 not listed. Anything else (offline, a refused
    /// token, a server error) decides nothing and keeps what was known, so
    /// a bad connection neither grants nor takes away.
    public static func isAdmin(httpStatus: Int, cached: Bool) -> Bool {
        switch httpStatus {
        case 200: return true
        case 404: return false
        default: return cached
        }
    }
}
