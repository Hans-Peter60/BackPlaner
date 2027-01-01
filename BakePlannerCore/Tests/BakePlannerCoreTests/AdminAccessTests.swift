//
//  AdminAccessTests.swift
//  BakePlannerCoreTests
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("An administrator is whoever has a document in admins")
struct AdminAccessTests {

    @Test("The document carries the user ID")
    func document() {
        #expect(AdminAccess.document(for: "abc123") == "admins/abc123")
    }

    @Test("Found means administrator, not found means none")
    func decided() {
        #expect(AdminAccess.isAdmin(httpStatus: 200, cached: false))
        #expect(!AdminAccess.isAdmin(httpStatus: 404, cached: true))
    }

    @Test("Any other answer keeps what was known", arguments: [0, 401, 403, 429, 500, 503])
    func undecided(status: Int) {
        #expect(AdminAccess.isAdmin(httpStatus: status, cached: true))
        #expect(!AdminAccess.isAdmin(httpStatus: status, cached: false))
    }
}
