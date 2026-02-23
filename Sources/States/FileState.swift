import Foundation
import Observation

@Observable
@MainActor
final class FileState {
    var sessionDiffs: [FileDiff] = []
    var selectedDiffFile: String?

    var fileTreeRoot: [FileNode] = []
    var fileStatusMap: [String: String] = [:]
    var expandedPaths: Set<String> = []
    var fileChildrenCache: [String: [FileNode]] = [:]
    var fileSearchQuery: String = ""
    var fileSearchResults: [String] = []

    var fileToOpenInFilesTab: String?
    var previewFilePath: String?
}
