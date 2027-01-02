import Foundation
import Testing
@testable import Capturr

struct PairedDeletionTests {
    @Test(arguments: ["[[]]", "^^^^"])
    func removesOnlyEmptyPair(_ pair: String) {
        for prefix in ["", "Hello ", "🎉", "e\u{301}👩🏽‍💻"] {
            let offset = prefix.utf16.count
            let text = prefix + pair + (prefix.isEmpty ? "" : " end")
            let match = emptyPairRange(
                in: text, selection: NSRange(location: offset + 2, length: 0),
                deletion: NSRange(location: offset + 1, length: 1)
            )
            #expect(match == NSRange(location: offset, length: 4))
        }
    }

    @Test
    func preservesOrdinaryBackspaceAndBlockBoundaries() {
        for text in ["", "[[", "]]", "^^", "abc", "[[abc]]", "^^abc^^", "[[ ]]", "[[^^", "[]()", "![]()", "🎉"] {
            for cursor in 0...text.utf16.count {
                let match = emptyPairRange(
                    in: text, selection: NSRange(location: cursor, length: 0),
                    deletion: NSRange(location: max(0, cursor - 1), length: min(1, cursor))
                )
                #expect(match == nil)
            }
        }
    }

    @Test
    func ignoresSelectionsForwardDeleteAndBulkDeletion() {
        for (start, length, deleted, count) in [
            (2, 1, 1, 1), (1, 1, 1, 1), (0, 4, 0, 4), (2, 0, 2, 1), (2, 0, 0, 2)
        ] {
            let match = emptyPairRange(
                in: "[[]]", selection: NSRange(location: start, length: length),
                deletion: NSRange(location: deleted, length: count)
            )
            #expect(match == nil)
        }
    }
}
