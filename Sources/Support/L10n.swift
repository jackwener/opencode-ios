import Foundation

enum L10n {
    enum Language: String, CaseIterable, Identifiable {
        case auto = "auto"
        case en = "en"
        case zh = "zh"

        var id: String { rawValue }

        var displayName: String {
            switch self {
            case .auto: return "Auto"
            case .en: return "English"
            case .zh: return "中文"
            }
        }
    }

    enum Key: String, CaseIterable {
        case appChat, appClose, appDone, appLoading, appNoContent, appError
        case appSearchFiles, appSearchFilesTitle
        case commonOk, commonCancel

        case navFiles, navSettings, navPreview, navWorkspace

        case settingsTitle, settingsServerAddress, settingsUsername, settingsPassword
        case settingsStatus, settingsConnected, settingsDisconnected, settingsTestConnection
        case settingsConnectionTip
        case settingsAutoTheme, settingsLightTheme, settingsDarkTheme
        case settingsAppearance, settingsTheme
        case settingsLanguage

        case chatSelectSessionFirst, chatSendPlaceholder, chatNoMessages
        case chatSessionBusy, chatSessionRetrying, chatSessionIdle
        case chatTurnCompleted
        case chatSessionStatusBusy, chatSessionStatusRetrying, chatSessionStatusIdle
        case chatPullToLoadMore, chatLoadingMoreHistory

        case permissionRequired, permissionAllowOnce, permissionAllowAlways, permissionDeny, permissionReject
        case permissionDescription

        case filesTitle, filesEmpty, filesSearch, filesBinaryFile
        case filesDiffBefore, filesDiffAfter, filesDiffChanges

        case toolPath, toolOutput, toolOpenInFileTree, toolOpenFile, toolSelectFile
        case toolReason, toolCommandInput

        case patchFilesChangedOne, patchFilesChangedMany

        case contextUsageHelp, contextUsageTitle, contextUsageClose
        case contextUsageInputTokens, contextUsageOutputTokens
        case contextUsageCacheRead, contextUsageCacheWrite
        case contextUsageCost
        case contextUsageNoCostData, contextUsageLoadingConfig
        case contextUsageNoUsageData, contextUsageConfigNotLoaded
        case contextUsageSectionSession, contextUsageSectionModel, contextUsageSectionTokens, contextUsageSectionCost
        case contextUsageTitleLabel, contextUsageIdLabel
        case contextUsageProviderLabel, contextUsageModelLabel, contextUsageLimitLabel
        case contextUsageTotalLabel, contextUsageInputLabel, contextUsageOutputLabel
        case contextUsageReasoningLabel, contextUsageCachedReadLabel, contextUsageCachedWriteLabel

        case contentPreviewUnavailableTitle, contentPreviewUnavailableDescription, contentRefreshHelp

        case sessionTitle, sessionsTitle, sessionsEmptyTitle, sessionsEmptyDescription
        case sessionsClose, sessionsUntitled
        case sessionsFilesOne, sessionsFilesMany
        case sessionsStatusBusy, sessionsStatusRetry, sessionsStatusIdle

        case errorServerAddressEmpty, errorInvalidBaseURL, errorWanRequiresHttps
        case errorUsingLanHttp
        case errorUnauthorized, errorSessionNotFound, errorFileNotFound
        case errorOperationFailed, errorUnknown, errorServerError

        case activityThinking, activityRetrying, activityDelegating, activityPlanning
        case activityGatheringContext, activitySearchingCodebase, activitySearchingWeb
        case activityMakingEdits, activityRunningCommands, activityGatheringThoughts
    }

    // MARK: - Current language

    static var currentLanguage: Language = .auto

    private static var resolvedLanguage: String {
        switch currentLanguage {
        case .en: return "en"
        case .zh: return "zh"
        case .auto:
            let preferred = Locale.preferredLanguages.first ?? "en"
            return preferred.hasPrefix("zh") ? "zh" : "en"
        }
    }

    private static var currentStrings: [String: String] {
        resolvedLanguage == "zh" ? zh : en
    }

    // MARK: - English

    private static let en: [String: String] = [
        Key.appChat.rawValue: "Chat",
        Key.appClose.rawValue: "Close",
        Key.appDone.rawValue: "Done",
        Key.appLoading.rawValue: "Loading...",
        Key.appNoContent.rawValue: "No content",
        Key.appError.rawValue: "Error",
        Key.appSearchFiles.rawValue: "Search files…",
        Key.appSearchFilesTitle.rawValue: "Search Files",
        Key.commonOk.rawValue: "OK",
        Key.commonCancel.rawValue: "Cancel",

        Key.navFiles.rawValue: "Files",
        Key.navSettings.rawValue: "Settings",
        Key.navPreview.rawValue: "Preview",
        Key.navWorkspace.rawValue: "Workspace",

        Key.settingsTitle.rawValue: "Settings",
        Key.settingsServerAddress.rawValue: "Server Address",
        Key.settingsUsername.rawValue: "Username",
        Key.settingsPassword.rawValue: "Password",
        Key.settingsStatus.rawValue: "Status",
        Key.settingsConnected.rawValue: "Connected",
        Key.settingsDisconnected.rawValue: "Disconnected",
        Key.settingsTestConnection.rawValue: "Test Connection",
        Key.settingsConnectionTip.rawValue: "Server address (e.g. 192.168.1.100:3000)",
        Key.settingsAutoTheme.rawValue: "Auto",
        Key.settingsLightTheme.rawValue: "Light",
        Key.settingsDarkTheme.rawValue: "Dark",
        Key.settingsAppearance.rawValue: "Appearance",
        Key.settingsTheme.rawValue: "Theme",
        Key.settingsLanguage.rawValue: "Language",

        Key.chatSelectSessionFirst.rawValue: "Select a session first",
        Key.chatSendPlaceholder.rawValue: "Send a message…",
        Key.chatNoMessages.rawValue: "No messages yet",
        Key.chatSessionBusy.rawValue: "Busy",
        Key.chatSessionRetrying.rawValue: "Retrying...",
        Key.chatSessionIdle.rawValue: "Idle",
        Key.chatTurnCompleted.rawValue: "Completed",
        Key.chatSessionStatusBusy.rawValue: "Busy",
        Key.chatSessionStatusRetrying.rawValue: "Retrying",
        Key.chatSessionStatusIdle.rawValue: "Idle",
        Key.chatPullToLoadMore.rawValue: "Pull to load more…",
        Key.chatLoadingMoreHistory.rawValue: "Loading older messages…",

        Key.permissionRequired.rawValue: "Permission Required",
        Key.permissionAllowOnce.rawValue: "Allow Once",
        Key.permissionAllowAlways.rawValue: "Allow Always",
        Key.permissionDeny.rawValue: "Deny",
        Key.permissionReject.rawValue: "Reject",
        Key.permissionDescription.rawValue: "Permission requested",

        Key.filesTitle.rawValue: "Files",
        Key.filesEmpty.rawValue: "No files",
        Key.filesSearch.rawValue: "Search",
        Key.filesBinaryFile.rawValue: "Binary file",
        Key.filesDiffBefore.rawValue: "Before",
        Key.filesDiffAfter.rawValue: "After",
        Key.filesDiffChanges.rawValue: "Changes",

        Key.toolPath.rawValue: "Path",
        Key.toolOutput.rawValue: "Output",
        Key.toolOpenInFileTree.rawValue: "Open \"%@\" in File Tree",
        Key.toolOpenFile.rawValue: "Open File",
        Key.toolSelectFile.rawValue: "Select file to open",
        Key.toolReason.rawValue: "Reason",
        Key.toolCommandInput.rawValue: "Input",

        Key.patchFilesChangedOne.rawValue: "%d file changed",
        Key.patchFilesChangedMany.rawValue: "%d files changed",

        Key.contextUsageHelp.rawValue: "Context usage",
        Key.contextUsageTitle.rawValue: "Token Usage",
        Key.contextUsageClose.rawValue: "Close",
        Key.contextUsageInputTokens.rawValue: "Input",
        Key.contextUsageOutputTokens.rawValue: "Output",
        Key.contextUsageCacheRead.rawValue: "Cache Read",
        Key.contextUsageCacheWrite.rawValue: "Cache Write",
        Key.contextUsageCost.rawValue: "Cost",
        Key.contextUsageNoCostData.rawValue: "No cost data",
        Key.contextUsageLoadingConfig.rawValue: "Loading provider config...",
        Key.contextUsageNoUsageData.rawValue: "No usage data",
        Key.contextUsageConfigNotLoaded.rawValue: "Provider config not loaded",
        Key.contextUsageSectionSession.rawValue: "Session",
        Key.contextUsageSectionModel.rawValue: "Model",
        Key.contextUsageSectionTokens.rawValue: "Tokens",
        Key.contextUsageSectionCost.rawValue: "Cost",
        Key.contextUsageTitleLabel.rawValue: "Title",
        Key.contextUsageIdLabel.rawValue: "ID",
        Key.contextUsageProviderLabel.rawValue: "Provider",
        Key.contextUsageModelLabel.rawValue: "Model",
        Key.contextUsageLimitLabel.rawValue: "Context Limit",
        Key.contextUsageTotalLabel.rawValue: "Total",
        Key.contextUsageInputLabel.rawValue: "Input",
        Key.contextUsageOutputLabel.rawValue: "Output",
        Key.contextUsageReasoningLabel.rawValue: "Reasoning",
        Key.contextUsageCachedReadLabel.rawValue: "Cache Read",
        Key.contextUsageCachedWriteLabel.rawValue: "Cache Write",

        Key.contentPreviewUnavailableTitle.rawValue: "No Preview",
        Key.contentPreviewUnavailableDescription.rawValue: "Select a file to preview",
        Key.contentRefreshHelp.rawValue: "Refresh",

        Key.sessionTitle.rawValue: "Session",
        Key.sessionsTitle.rawValue: "Sessions",
        Key.sessionsEmptyTitle.rawValue: "No Sessions",
        Key.sessionsEmptyDescription.rawValue: "Create a new session to get started",
        Key.sessionsClose.rawValue: "Close",
        Key.sessionsUntitled.rawValue: "Untitled",
        Key.sessionsFilesOne.rawValue: "%d file",
        Key.sessionsFilesMany.rawValue: "%d files",
        Key.sessionsStatusBusy.rawValue: "Busy",
        Key.sessionsStatusRetry.rawValue: "Retrying",
        Key.sessionsStatusIdle.rawValue: "Idle",

        Key.errorServerAddressEmpty.rawValue: "Server address is empty",
        Key.errorInvalidBaseURL.rawValue: "Invalid base URL",
        Key.errorWanRequiresHttps.rawValue: "Public addresses require HTTPS",
        Key.errorUsingLanHttp.rawValue: "Using HTTP (LAN only)",
        Key.errorUnauthorized.rawValue: "Unauthorized; check your credentials",
        Key.errorSessionNotFound.rawValue: "Session not found",
        Key.errorFileNotFound.rawValue: "File not found: %@",
        Key.errorOperationFailed.rawValue: "Operation failed: %@",
        Key.errorUnknown.rawValue: "Unknown error: %@",
        Key.errorServerError.rawValue: "Server error: %@",

        Key.activityThinking.rawValue: "Thinking",
        Key.activityRetrying.rawValue: "Retrying",
        Key.activityDelegating.rawValue: "Delegating",
        Key.activityPlanning.rawValue: "Planning",
        Key.activityGatheringContext.rawValue: "Gathering context",
        Key.activitySearchingCodebase.rawValue: "Searching codebase",
        Key.activitySearchingWeb.rawValue: "Searching web",
        Key.activityMakingEdits.rawValue: "Making edits",
        Key.activityRunningCommands.rawValue: "Running commands",
        Key.activityGatheringThoughts.rawValue: "Gathering thoughts",
    ]

    // MARK: - Chinese

    private static let zh: [String: String] = [
        Key.appChat.rawValue: "聊天",
        Key.appClose.rawValue: "关闭",
        Key.appDone.rawValue: "完成",
        Key.appLoading.rawValue: "加载中…",
        Key.appNoContent.rawValue: "暂无内容",
        Key.appError.rawValue: "错误",
        Key.appSearchFiles.rawValue: "搜索文件…",
        Key.appSearchFilesTitle.rawValue: "搜索文件",
        Key.commonOk.rawValue: "确定",
        Key.commonCancel.rawValue: "取消",

        Key.navFiles.rawValue: "文件",
        Key.navSettings.rawValue: "设置",
        Key.navPreview.rawValue: "预览",
        Key.navWorkspace.rawValue: "工作区",

        Key.settingsTitle.rawValue: "设置",
        Key.settingsServerAddress.rawValue: "服务器地址",
        Key.settingsUsername.rawValue: "用户名",
        Key.settingsPassword.rawValue: "密码",
        Key.settingsStatus.rawValue: "状态",
        Key.settingsConnected.rawValue: "已连接",
        Key.settingsDisconnected.rawValue: "未连接",
        Key.settingsTestConnection.rawValue: "测试连接",
        Key.settingsConnectionTip.rawValue: "服务器地址（例如 192.168.1.100:3000）",
        Key.settingsAutoTheme.rawValue: "跟随系统",
        Key.settingsLightTheme.rawValue: "浅色",
        Key.settingsDarkTheme.rawValue: "深色",
        Key.settingsAppearance.rawValue: "外观",
        Key.settingsTheme.rawValue: "主题",
        Key.settingsLanguage.rawValue: "语言",

        Key.chatSelectSessionFirst.rawValue: "请先选择一个会话",
        Key.chatSendPlaceholder.rawValue: "输入消息…",
        Key.chatNoMessages.rawValue: "暂无消息",
        Key.chatSessionBusy.rawValue: "忙碌",
        Key.chatSessionRetrying.rawValue: "重试中…",
        Key.chatSessionIdle.rawValue: "空闲",
        Key.chatTurnCompleted.rawValue: "已完成",
        Key.chatSessionStatusBusy.rawValue: "忙碌",
        Key.chatSessionStatusRetrying.rawValue: "重试中",
        Key.chatSessionStatusIdle.rawValue: "空闲",
        Key.chatPullToLoadMore.rawValue: "下拉加载更多…",
        Key.chatLoadingMoreHistory.rawValue: "加载历史消息…",

        Key.permissionRequired.rawValue: "需要授权",
        Key.permissionAllowOnce.rawValue: "允许一次",
        Key.permissionAllowAlways.rawValue: "始终允许",
        Key.permissionDeny.rawValue: "拒绝",
        Key.permissionReject.rawValue: "拒绝",
        Key.permissionDescription.rawValue: "请求授权",

        Key.filesTitle.rawValue: "文件",
        Key.filesEmpty.rawValue: "暂无文件",
        Key.filesSearch.rawValue: "搜索",
        Key.filesBinaryFile.rawValue: "二进制文件",
        Key.filesDiffBefore.rawValue: "修改前",
        Key.filesDiffAfter.rawValue: "修改后",
        Key.filesDiffChanges.rawValue: "变更",

        Key.toolPath.rawValue: "路径",
        Key.toolOutput.rawValue: "输出",
        Key.toolOpenInFileTree.rawValue: "在文件树中打开「%@」",
        Key.toolOpenFile.rawValue: "打开文件",
        Key.toolSelectFile.rawValue: "选择要打开的文件",
        Key.toolReason.rawValue: "原因",
        Key.toolCommandInput.rawValue: "输入",

        Key.patchFilesChangedOne.rawValue: "%d 个文件已更改",
        Key.patchFilesChangedMany.rawValue: "%d 个文件已更改",

        Key.contextUsageHelp.rawValue: "上下文用量",
        Key.contextUsageTitle.rawValue: "Token 用量",
        Key.contextUsageClose.rawValue: "关闭",
        Key.contextUsageInputTokens.rawValue: "输入",
        Key.contextUsageOutputTokens.rawValue: "输出",
        Key.contextUsageCacheRead.rawValue: "缓存读取",
        Key.contextUsageCacheWrite.rawValue: "缓存写入",
        Key.contextUsageCost.rawValue: "费用",
        Key.contextUsageNoCostData.rawValue: "暂无费用数据",
        Key.contextUsageLoadingConfig.rawValue: "正在加载模型配置…",
        Key.contextUsageNoUsageData.rawValue: "暂无用量数据",
        Key.contextUsageConfigNotLoaded.rawValue: "模型配置未加载",
        Key.contextUsageSectionSession.rawValue: "会话",
        Key.contextUsageSectionModel.rawValue: "模型",
        Key.contextUsageSectionTokens.rawValue: "Token",
        Key.contextUsageSectionCost.rawValue: "费用",
        Key.contextUsageTitleLabel.rawValue: "标题",
        Key.contextUsageIdLabel.rawValue: "ID",
        Key.contextUsageProviderLabel.rawValue: "提供商",
        Key.contextUsageModelLabel.rawValue: "模型",
        Key.contextUsageLimitLabel.rawValue: "上下文限制",
        Key.contextUsageTotalLabel.rawValue: "总计",
        Key.contextUsageInputLabel.rawValue: "输入",
        Key.contextUsageOutputLabel.rawValue: "输出",
        Key.contextUsageReasoningLabel.rawValue: "推理",
        Key.contextUsageCachedReadLabel.rawValue: "缓存读取",
        Key.contextUsageCachedWriteLabel.rawValue: "缓存写入",

        Key.contentPreviewUnavailableTitle.rawValue: "无预览",
        Key.contentPreviewUnavailableDescription.rawValue: "选择一个文件来预览",
        Key.contentRefreshHelp.rawValue: "刷新",

        Key.sessionTitle.rawValue: "会话",
        Key.sessionsTitle.rawValue: "会话列表",
        Key.sessionsEmptyTitle.rawValue: "暂无会话",
        Key.sessionsEmptyDescription.rawValue: "创建一个新会话开始使用",
        Key.sessionsClose.rawValue: "关闭",
        Key.sessionsUntitled.rawValue: "无标题",
        Key.sessionsFilesOne.rawValue: "%d 个文件",
        Key.sessionsFilesMany.rawValue: "%d 个文件",
        Key.sessionsStatusBusy.rawValue: "忙碌",
        Key.sessionsStatusRetry.rawValue: "重试中",
        Key.sessionsStatusIdle.rawValue: "空闲",

        Key.errorServerAddressEmpty.rawValue: "服务器地址为空",
        Key.errorInvalidBaseURL.rawValue: "无效的基础 URL",
        Key.errorWanRequiresHttps.rawValue: "公网地址需要 HTTPS",
        Key.errorUsingLanHttp.rawValue: "使用 HTTP（仅局域网）",
        Key.errorUnauthorized.rawValue: "未授权，请检查凭据",
        Key.errorSessionNotFound.rawValue: "会话未找到",
        Key.errorFileNotFound.rawValue: "文件未找到：%@",
        Key.errorOperationFailed.rawValue: "操作失败：%@",
        Key.errorUnknown.rawValue: "未知错误：%@",
        Key.errorServerError.rawValue: "服务器错误：%@",

        Key.activityThinking.rawValue: "思考中",
        Key.activityRetrying.rawValue: "重试中",
        Key.activityDelegating.rawValue: "委派中",
        Key.activityPlanning.rawValue: "规划中",
        Key.activityGatheringContext.rawValue: "收集上下文",
        Key.activitySearchingCodebase.rawValue: "搜索代码库",
        Key.activitySearchingWeb.rawValue: "搜索网页",
        Key.activityMakingEdits.rawValue: "编辑中",
        Key.activityRunningCommands.rawValue: "执行命令",
        Key.activityGatheringThoughts.rawValue: "整理思路",
    ]

    // MARK: - Public API

    static func t(_ key: Key) -> String {
        currentStrings[key.rawValue] ?? en[key.rawValue] ?? key.rawValue
    }

    static func errorMessage(_ key: Key, _ arg: String) -> String {
        let template = currentStrings[key.rawValue] ?? en[key.rawValue] ?? key.rawValue
        return String(format: template, arg)
    }

    static func toolOpenFileLabel(path: String) -> String {
        let basename = (path as NSString).lastPathComponent
        return String(format: currentStrings[Key.toolOpenInFileTree.rawValue] ?? "%@", basename)
    }

    static func patchFilesChanged(_ count: Int) -> String {
        let key = count == 1 ? Key.patchFilesChangedOne : Key.patchFilesChangedMany
        return String(format: currentStrings[key.rawValue] ?? "%d files changed", count)
    }

    static func helpForURLScheme(_ isLocal: Bool) -> String {
        if isLocal {
            return t(.errorUsingLanHttp)
        }
        return t(.errorWanRequiresHttps)
    }
}
