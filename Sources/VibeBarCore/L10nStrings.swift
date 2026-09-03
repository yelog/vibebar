// MARK: - Localization Keys

public enum L10nKey: String, CaseIterable, Sendable {
    // Tabs
    case tabGeneral
    case tabCLI
    case tabAppearance
    case tabUsage
    case tabAbout
    case aboutVibeBar

    // Language
    case languageTitle
    case languageDesc
    case langFollowSystem

    // Icon style
    case iconStyleTitle
    case iconStyleDesc
    case iconRing
    case iconParticles
    case iconEnergyBar
    case iconIceGrid

    // Color theme
    case colorThemeTitle
    case colorThemeDesc
    case themeDefault
    case themeCyberpunk
    case themeOcean
    case themePastel
    case themeMonochrome
    case themeCustom

    // System settings
    case systemTitle
    case launchAtLogin
    case launchAtLoginDesc
    case notchDisplayTitle
    case notchDisplayDesc
    case notchDisplayFallbackDesc
    case notchAutoExpandTitle
    case notchAutoExpandDesc
    // Notification settings (legacy - kept for compatibility)
    case notifyAwaitingInput
    case notifyAwaitingInputDesc
    case notifyAwaitingInputBodyFmt

    // Notification settings (new)
    case notificationTitle
    case notificationEnable
    case notificationEnableDesc
    case notificationTransitions
    case notifyTransitionRunningToIdle
    case notifyTransitionRunningToAwaiting
    case notificationCustomContent
    case notificationTitleLabel
    case notificationBodyLabel
    case notificationVariablesHint
    case notifyBodyTemplateSuffix

    // Wrapper command
    case wrapperCommandDisplayName
    case wrapperCommandTitle
    case wrapperCommandDesc
    case wrapperCommandChecking
    case wrapperCommandInstalling
    case wrapperCommandUninstalling
    case wrapperCommandUpdating
    case wrapperCommandInstalled
    case wrapperCommandInstalledExternal
    case wrapperCommandNotInstalled
    case wrapperCommandInstallNow
    case wrapperCommandUninstallNow
    case wrapperCommandPathFmt
    case wrapperCommandExternalHint
    case wrapperCommandRetry

    // About / update section
    case versionFmt
    case updateTitle
    case autoCheckUpdates
    case autoCheckUpdatesDesc
    case checkUpdatesBtn
    case updateChannelTitle
    case updateChannelDesc
    case updateChannelStable
    case updateChannelBeta
    case alreadyLatest
    case statsTitle
    case usageTitle
    case usageDataSourcesTitle
    case usageDataSourcesDesc
    case usageRefreshSectionTitle
    case usageRefreshCadenceTitle
    case usageRefreshCadenceDesc
    case usageFullRefreshCadenceTitle
    case usageFullRefreshCadenceDesc
    case usageIncrementalRefresh
    case usageFullRefresh
    case usageClearCacheRebuild
    case usageClearCacheRebuildDesc
    case usageLastRefreshTime
    case usageNextRefresh
    case usageVisualizationTitle
    case usageVisualizationDesc
    case usageMetricTitle
    case usageGranularityTitle
    case usageGroupingTitle
    case usagePreviewTitle
    case usageEstimatedCostHint
    case usageNoData
    case usageMetricTokens
    case usageMetricCost
    case usageGroupingTotal
    case usageGroupingAgent
    case usageGroupingModel
    case usageGroupingProject
    case usageHeaderDescription
    case usageEnabled
    case usageDisabled
    case usageSourcesCount
    case usageRefreshing
    case usageWaitingFirstRefresh
    case usageUpdatedAt
    case usageSourceClaudeDesc
    case usageSourceCodexDesc
    case usageSourceOpenCodeDesc
    case usageSourceGeminiDesc
    case usageStyleGithubDesc
    case usageStyleBarDesc
    case usageStyleLineDesc
    case usageHeatmapHint1
    case usageHeatmapHint2
    case usageUpdating
    case usageRecent39Weeks
    case usageLow
    case usageHigh
    case connectTitle
    case starOnGithub
    case starOnGithubDesc
    case runningAgents
    case activeSessions


    // Activity states
    case stateCompleted
    case stateIdle
    case stateRunning
    case stateAwaitingInput
    case stateUnknown
    case stateStopped
    case stateInferredSuffix
    case stateUnknownDetail

    // Sessions / Menu
    case sessionTitle
    case noSessions
    case unnamedSession
    case sessionRetryInFmt
    case openSessionsDir
    case purgeStale
    case quit
    case quitVibeBar
    case closeWindow
    case refresh
    case settings
    case totalSessionsFmt
    case updatedFmt
    case menuSubtitleFmt
    case tooltipFmt
    case accessibilityFmt
    case legendText
    case dirUnknown

    // Session Grouping
    case groupSessionsByTool
    case groupSessionsByToolDesc
    case sessionGroupingTitle
    case sessionGroupingDesc
    case sessionGroupingNone
    case sessionGroupingTool
    case sessionGroupingProject
    // CLI Settings
    case cliSettingsTitle
    case cliEnabled
    case cliDetectionMethods
    case cliDetectionMethodsDesc
    case cliPluginManagement
    case cliWrapperCommand
    case cliResetToDefaults
    case cliNoDetectionMethods
    case cliManagedMode
    case cliManagedModeDesc

    // Detection Methods
    case detectionMethodHttpAPI
    case detectionMethodHook
    case detectionMethodLogFile
    case detectionMethodSessionFile
    case detectionMethodTranscriptFile
    case detectionMethodProcessScan
    case detectionMethodPlugin

    // Plugin
    case pluginTitle
    case pluginSuffix
    case pluginClaudeDesc
    case pluginOpenCodeDesc
    case pluginGithubCopilotDesc
    case pluginPiDesc
    case pluginOhMyPiDesc
    case pluginPartialInstalledFmt
    case pluginCliNotFoundFmt
    case pluginInstalling
    case pluginUninstalling
    case pluginChecking
    case pluginUpdating
    case pluginNotInstalled
    case pluginInstalled
    case pluginInstall
    case pluginUninstall
    case pluginUpdate
    case pluginFailedFmt
    case pluginRetry
    case pluginRetryUninstall
    case pluginLatestNoUpdatedTime
    case pluginLatestWithUpdatedFmt
    case pluginUpdateNow
    case pluginSkipVersion
    case pluginUpdatePromptTitleFmt
    case pluginUpdatePromptInfoFmt

    // Update checker
    case updateCheckFailed
    case updateConnectErrorFmt
    case updateParseError
    case updateRateLimited
    case updateRateLimitedWithResetFmt
    case updateHTTPStatusFmt
    case updateAlreadyLatest
    case updateAlreadyLatestFmt
    case updateNewVersionFmt
    case updateCurrentInfoFmt
    case updateGoDownload
    case updateRemindLater
    case ok

    // Console messages
    case consoleNotGuiSession
    case consoleRunInTerminal
    case consoleCannotReadSession
    case consoleStatusBarUnavail

    // Hooks
    case tabHooks
    case hooksTitle
    case hooksDesc
    case hooksEnabled
    case hooksNoHooks
    case hooksAddHook
    case hooksEditHook
    case hooksDeleteHook
    case hooksDeleteConfirm
    case hooksName
    case hooksNamePlaceholder
    case hooksTriggers
    case hooksTriggersDesc
    case hooksTools
    case hooksToolsAll
    case hooksActionType
    case hooksShellCommand
    case hooksShellCommandPlaceholder
    case hooksWebhookURL
    case hooksWebhookURLPlaceholder
    case hooksWebhookMethod
    case hooksWebhookHeaders
    case hooksTimeout
    case hookTriggerSessionStarted
    case hookTriggerSessionEnded
    case hookTriggerStateChanged
    case hookTriggerRunningToIdle
    case hookTriggerRunningToAwaiting
    case hookTriggerIdleToRunning
    case hookActionShell
    case hookActionWebhook
}

// MARK: - Translation Table

public enum L10nStrings {
    /// Look up a translation for the given key and language.
    public static func string(_ key: L10nKey, lang: AppLanguage) -> String {
        let effective = lang == .system ? AppLanguage.resolveSystemLanguage() : lang
        return table[key]?[effective] ?? table[key]?[.en] ?? key.rawValue
    }

    // swiftlint:disable function_body_length
    static let table: [L10nKey: [AppLanguage: String]] = [
        // MARK: Tabs
        .tabGeneral: [
            .zh: "通用", .en: "General", .ja: "一般", .ko: "일반",
        ],
        .tabCLI: [
            .zh: "CLI", .en: "CLI", .ja: "CLI", .ko: "CLI",
        ],
        .tabAppearance: [
            .zh: "外观", .en: "Appearance", .ja: "外観", .ko: "외형",
        ],
        .tabUsage: [
            .zh: "用量", .en: "Usage", .ja: "使用量", .ko: "사용량",
        ],
        .tabAbout: [
            .zh: "关于", .en: "About", .ja: "情報", .ko: "정보",
        ],
        .aboutVibeBar: [
            .zh: "关于 VibeBar", .en: "About VibeBar", .ja: "VibeBar 情報", .ko: "VibeBar 정보",
        ],

        // MARK: Language
        .languageTitle: [
            .zh: "语言", .en: "Language", .ja: "言語", .ko: "언어",
        ],
        .languageDesc: [
            .zh: "选择界面显示语言",
            .en: "Select the display language",
            .ja: "表示言語を選択",
            .ko: "표시 언어 선택",
        ],
        .langFollowSystem: [
            .zh: "跟随系统", .en: "Follow System", .ja: "システムに従う", .ko: "시스템 설정",
        ],

        // MARK: Icon Style
        .iconStyleTitle: [
            .zh: "图标样式", .en: "Icon Style", .ja: "アイコンスタイル", .ko: "아이콘 스타일",
        ],
        .iconStyleDesc: [
            .zh: "选择菜单栏中显示的图标样式",
            .en: "Choose the icon style displayed in the menu bar",
            .ja: "メニューバーに表示するアイコンスタイルを選択",
            .ko: "메뉴 막대에 표시할 아이콘 스타일 선택",
        ],
        .iconRing: [
            .zh: "环形", .en: "Ring", .ja: "リング", .ko: "링",
        ],
        .iconParticles: [
            .zh: "粒子轨道", .en: "Particles", .ja: "パーティクル", .ko: "파티클",
        ],
        .iconEnergyBar: [
            .zh: "能量条", .en: "Energy Bar", .ja: "エナジーバー", .ko: "에너지 바",
        ],
        .iconIceGrid: [
            .zh: "冰格", .en: "Ice Grid", .ja: "アイスグリッド", .ko: "아이스 그리드",
        ],

        // MARK: Color Theme
        .colorThemeTitle: [
            .zh: "颜色方案", .en: "Color Theme", .ja: "カラーテーマ", .ko: "색상 테마",
        ],
        .colorThemeDesc: [
            .zh: "选择会话状态的配色方案",
            .en: "Choose the color theme for session status",
            .ja: "セッション状態の配色を選択",
            .ko: "세션 상태의 색상 테마 선택",
        ],
        .themeDefault: [
            .zh: "默认", .en: "Default", .ja: "デフォルト", .ko: "기본",
        ],
        .themeCyberpunk: [
            .zh: "赛博朋克", .en: "Cyberpunk", .ja: "サイバーパンク", .ko: "사이버펑크",
        ],
        .themeOcean: [
            .zh: "海洋", .en: "Ocean", .ja: "オーシャン", .ko: "오션",
        ],
        .themePastel: [
            .zh: "柔和", .en: "Pastel", .ja: "パステル", .ko: "파스텔",
        ],
        .themeMonochrome: [
            .zh: "单色", .en: "Monochrome", .ja: "モノクロ", .ko: "모노크롬",
        ],
        .themeCustom: [
            .zh: "自定义", .en: "Custom", .ja: "カスタム", .ko: "사용자 지정",
        ],

        // MARK: System Settings
        .systemTitle: [
            .zh: "系统", .en: "System", .ja: "システム", .ko: "시스템",
        ],
        .launchAtLogin: [
            .zh: "开机时自动启动",
            .en: "Launch at Login",
            .ja: "ログイン時に起動",
            .ko: "로그인 시 실행",
        ],
        .launchAtLoginDesc: [
            .zh: "登录 macOS 时自动在后台启动 VibeBar",
            .en: "Automatically launch VibeBar in the background when logging into macOS",
            .ja: "macOS ログイン時に VibeBar をバックグラウンドで自動起動",
            .ko: "macOS 로그인 시 VibeBar를 백그라운드에서 자동 실행",
        ],
        .notchDisplayTitle: [
            .zh: "在刘海区域显示 VibeBar",
            .en: "Show VibeBar in the notch area",
            .ja: "ノッチ領域に VibeBar を表示",
            .ko: "노치 영역에 VibeBar 표시",
        ],
        .notchDisplayDesc: [
            .zh: "开启后，VibeBar 将不再显示在菜单栏，而是在支持刘海的屏幕顶部居中显示；鼠标移入刘海区域时自动展开。",
            .en: "When enabled, VibeBar leaves the menu bar and appears centered below the notch on supported displays; moving the pointer into the notch area expands it automatically.",
            .ja: "有効にすると、VibeBar はメニューバーではなく、ノッチ対応ディスプレイの上部中央に表示されます。ポインタをノッチ領域に移動すると自動で展開します。",
            .ko: "활성화하면 VibeBar는 메뉴 막대 대신 노치 지원 디스플레이 상단 중앙에 표시되며, 포인터가 노치 영역에 들어가면 자동으로 펼쳐집니다.",
        ],
        .notchDisplayFallbackDesc: [
            .zh: "当前主屏不支持刘海展示，已自动使用普通菜单栏模式。",
            .en: "The current primary display does not support notch mode, so VibeBar automatically falls back to the standard menu bar entry.",
            .ja: "現在のメインディスプレイはノッチ表示に対応していないため、通常のメニューバー表示に自動で切り替わります。",
            .ko: "현재 주 디스플레이는 노치 표시를 지원하지 않아 일반 메뉴 막대 모드로 자동 전환됩니다.",
        ],
        .notchAutoExpandTitle: [
            .zh: "状态变更时自动展开刘海",
            .en: "Auto-expand the notch on state changes",
            .ja: "状態変化時にノッチを自動展開",
            .ko: "상태 변경 시 노치 자동 펼치기",
        ],
        .notchAutoExpandDesc: [
            .zh: "当 Session 从运行中变为等待中或空闲时，自动展开刘海，并只显示该 Session，便于直接回到对应终端。",
            .en: "When a session changes from running to waiting or idle, automatically expand the notch and show only that session so you can jump back to its terminal.",
            .ja: "Session が実行中から待機中またはアイドルに変わったとき、ノッチを自動で展開し、その Session のみを表示して対応するターミナルへすぐ戻れるようにします。",
            .ko: "세션이 실행 중에서 대기 또는 유휴 상태로 바뀌면 노치를 자동으로 펼치고 해당 세션만 표시해 바로 해당 터미널로 돌아갈 수 있게 합니다.",
        ],
        .notifyAwaitingInput: [
            .zh: "等待用户时发送通知",
            .en: "Notify on Awaiting Input",
            .ja: "入力待ちで通知",
            .ko: "입력 대기 시 알림",
        ],
        .notifyAwaitingInputDesc: [
            .zh: "当任意会话进入“等待用户操作”状态时发送系统通知，点击通知可直接展开菜单栏",
            .en: "Send a system notification when any session enters awaiting-input; click to open the menu bar dropdown",
            .ja: "いずれかのセッションが入力待ちになったら通知し、クリックでメニューバーを開きます",
            .ko: "세션이 입력 대기 상태가 되면 시스템 알림을 보내고, 클릭하면 메뉴 막대를 엽니다",
        ],
        .notifyAwaitingInputBodyFmt: [
            .zh: "%@ 等待用户操作",
            .en: "%@ is awaiting your input",
            .ja: "%@ がユーザー操作待ちです",
            .ko: "%@에서 사용자 입력을 기다리는 중입니다",
        ],

        // MARK: Notification Settings (New)
        .notificationTitle: [
            .zh: "通知",
            .en: "Notifications",
            .ja: "通知",
            .ko: "알림",
        ],
        .notificationEnable: [
            .zh: "状态变化时发送通知",
            .en: "Notify on State Changes",
            .ja: "状態変化時に通知",
            .ko: "상태 변경 시 알림",
        ],
        .notificationEnableDesc: [
            .zh: "当会话状态发生变化时发送系统通知",
            .en: "Send system notifications when session states change",
            .ja: "セッション状態が変化した際に通知を送信",
            .ko: "세션 상태 변경 시 시스템 알림 전송",
        ],
        .notificationTransitions: [
            .zh: "通知时机",
            .en: "Notify When",
            .ja: "通知タイミング",
            .ko: "알림 조건",
        ],
        .notifyTransitionRunningToIdle: [
            .zh: "任务完成（运行→空闲）",
            .en: "Task Complete (Running → Idle)",
            .ja: "タスク完了（実行中→アイドル）",
            .ko: "작업 완료 (실행 중 → 유휴)",
        ],
        .notifyTransitionRunningToAwaiting: [
            .zh: "等待输入（运行→等待）",
            .en: "Awaiting Input (Running → Waiting)",
            .ja: "入力待ち（実行中→待機）",
            .ko: "입력 대기 (실행 중 → 대기)",
        ],
        .notificationCustomContent: [
            .zh: "自定义通知内容",
            .en: "Customize Notification",
            .ja: "通知内容をカスタマイズ",
            .ko: "알림 내용 사용자 지정",
        ],
        .notificationTitleLabel: [
            .zh: "标题",
            .en: "Title",
            .ja: "タイトル",
            .ko: "제목",
        ],
        .notificationBodyLabel: [
            .zh: "内容",
            .en: "Body",
            .ja: "本文",
            .ko: "내용",
        ],
        .notificationVariablesHint: [
            .zh: "可用变量: {tool} {state} {prevState} {cwd} {pid} {time}",
            .en: "Available: {tool} {state} {prevState} {cwd} {pid} {time}",
            .ja: "使用可能: {tool} {state} {prevState} {cwd} {pid} {time}",
            .ko: "사용 가능: {tool} {state} {prevState} {cwd} {pid} {time}",
        ],
        .notifyBodyTemplateSuffix: [
            .zh: "已从 {prevState} 变为 {state}",
            .en: "changed from {prevState} to {state}",
            .ja: "{prevState} から {state} に変化",
            .ko: "{prevState}에서 {state}로 변경됨",
        ],

        // MARK: Wrapper Command
        .wrapperCommandDisplayName: [
            .zh: "vibebar 命令行",
            .en: "vibebar Command",
            .ja: "vibebar コマンド",
            .ko: "vibebar 명령어",
        ],
        .wrapperCommandTitle: [
            .zh: "命令行", .en: "Command Line", .ja: "コマンドライン", .ko: "명령줄",
        ],
        .wrapperCommandDesc: [
            .zh: "终端 wrapper：`vibebar <claude|codex|opencode|copilot>`。建议主要用于 Codex/GitHub Copilot（暂无插件系统）；Claude/OpenCode 更推荐使用插件方式。",
            .en: "Terminal wrapper: `vibebar <claude|codex|opencode|copilot>`. Recommended mainly for Codex/GitHub Copilot (no plugin system yet); prefer plugins for Claude/OpenCode.",
            .ja: "ターミナル wrapper: `vibebar <claude|codex|opencode|copilot>`。主に Codex/GitHub Copilot 向け（現状プラグインなし）で推奨し、Claude/OpenCode はプラグイン利用を推奨します。",
            .ko: "터미널 wrapper: `vibebar <claude|codex|opencode|copilot>`. 플러그인 시스템이 없는 Codex/GitHub Copilot에 주로 권장하며, Claude/OpenCode는 플러그인 사용을 권장합니다.",
        ],
        .wrapperCommandChecking: [
            .zh: "检测中...",
            .en: "Checking...",
            .ja: "確認中...",
            .ko: "확인 중...",
        ],
        .wrapperCommandInstalling: [
            .zh: "正在安装...",
            .en: "Installing...",
            .ja: "インストール中...",
            .ko: "설치 중...",
        ],
        .wrapperCommandUninstalling: [
            .zh: "正在卸载...",
            .en: "Uninstalling...",
            .ja: "アンインストール中...",
            .ko: "제거 중...",
        ],
        .wrapperCommandUpdating: [
            .zh: "正在更新...",
            .en: "Updating...",
            .ja: "アップデート中...",
            .ko: "업데이트 중...",
        ],
        .wrapperCommandInstalled: [
            .zh: "已安装",
            .en: "Installed",
            .ja: "インストール済み",
            .ko: "설치됨",
        ],
        .wrapperCommandInstalledExternal: [
            .zh: "已安装（外部）",
            .en: "Installed (External)",
            .ja: "インストール済み（外部）",
            .ko: "설치됨(외부)",
        ],
        .wrapperCommandNotInstalled: [
            .zh: "未安装",
            .en: "Not installed",
            .ja: "未インストール",
            .ko: "미설치",
        ],
        .wrapperCommandInstallNow: [
            .zh: "立即安装",
            .en: "Install Now",
            .ja: "今すぐインストール",
            .ko: "지금 설치",
        ],
        .wrapperCommandUninstallNow: [
            .zh: "立即卸载",
            .en: "Uninstall Now",
            .ja: "今すぐアンインストール",
            .ko: "지금 제거",
        ],
        .wrapperCommandPathFmt: [
            .zh: "命令路径: %@",
            .en: "Command path: %@",
            .ja: "コマンドパス: %@",
            .ko: "명령 경로: %@",
        ],
        .wrapperCommandExternalHint: [
            .zh: "检测到外部安装来源，VibeBar 不会自动卸载该命令。",
            .en: "Detected an external installation source. VibeBar will not uninstall it automatically.",
            .ja: "外部インストールを検出したため、VibeBar は自動アンインストールしません。",
            .ko: "외부 설치를 감지했습니다. VibeBar는 이를 자동 제거하지 않습니다.",
        ],
        .wrapperCommandRetry: [
            .zh: "重试",
            .en: "Retry",
            .ja: "再試行",
            .ko: "재시도",
        ],

        // MARK: About / Updates
        .versionFmt: [
            .zh: "版本 %@", .en: "Version %@", .ja: "バージョン %@", .ko: "버전 %@",
        ],
        .updateTitle: [
            .zh: "更新", .en: "Updates", .ja: "アップデート", .ko: "업데이트",
        ],
        .autoCheckUpdates: [
            .zh: "自动检查更新",
            .en: "Automatically Check for Updates",
            .ja: "自動的にアップデートを確認",
            .ko: "자동으로 업데이트 확인",
        ],
        .autoCheckUpdatesDesc: [
            .zh: "启动时检查 GitHub Releases 是否有新版本",
            .en: "Check GitHub Releases for new versions at startup",
            .ja: "起動時に GitHub Releases で新バージョンを確認",
            .ko: "시작 시 GitHub Releases에서 새 버전 확인",
        ],
.checkUpdatesBtn: [
            .zh: "检查更新…", .en: "Check for Updates…", .ja: "アップデートを確認…", .ko: "업데이트 확인…",
        ],
        .updateChannelTitle: [
            .zh: "更新通道", .en: "Update Channel", .ja: "アップデートチャンネル", .ko: "업데이트 채널",
        ],
        .updateChannelDesc: [
            .zh: "Beta 版包含最新功能但可能不够稳定",
            .en: "Beta versions include the latest features but may be less stable",
            .ja: "Beta版は最新機能が含まれていますが、安定性が低い場合があります",
            .ko: "Beta 버전에는 최신 기능이 포함되어 있지만 안정성이 떨어질 수 있습니다",
        ],
        .updateChannelStable: [
            .zh: "稳定版", .en: "Stable", .ja: "安定版", .ko: "안정 버전",
        ],
        .updateChannelBeta: [
            .zh: "Beta 版", .en: "Beta", .ja: "ベータ版", .ko: "베타 버전",
        ],
        .alreadyLatest: [
            .zh: "已是最新", .en: "is up to date", .ja: "最新です", .ko: "최신 버전입니다",
        ],
        .statsTitle: [
            .zh: "实时状态", .en: "Live Stats", .ja: "リアルタイム統計", .ko: "실시간 통계",
        ],
        .usageTitle: [
            .zh: "Token 用量", .en: "Token Usage", .ja: "トークン使用量", .ko: "토큰 사용량",
        ],
        .usageDataSourcesTitle: [
            .zh: "数据来源", .en: "Data Sources", .ja: "データソース", .ko: "데이터 소스",
        ],
        .usageDataSourcesDesc: [
            .zh: "选择要统计的 AI agent 数据来源",
            .en: "Choose which AI agent sources to include",
            .ja: "集計対象の AI エージェントソースを選択",
            .ko: "집계할 AI 에이전트 소스를 선택",
        ],
        .usageRefreshSectionTitle: [
            .zh: "刷新频率",
            .en: "Refresh Cadence",
            .ja: "更新頻度",
            .ko: "새로고침 주기",
        ],
        .usageRefreshCadenceTitle: [
            .zh: "刷新频率", .en: "Refresh Cadence", .ja: "更新頻度", .ko: "새로고침 주기",
        ],
        .usageRefreshCadenceDesc: [
            .zh: "按设定频率后台刷新 usage 数据，日常场景会自动复用未变化文件。",
            .en: "Refresh usage data in the background on a fixed cadence and reuse unchanged files in normal cases.",
            .ja: "設定した頻度で usage データをバックグラウンド更新し、通常時は未変更ファイルを再利用します。",
            .ko: "설정한 주기로 usage 데이터를 백그라운드에서 갱신하며, 일반적인 경우 변경되지 않은 파일을 재사용합니다.",
        ],
        .usageFullRefreshCadenceTitle: [
            .zh: "完整校验频率", .en: "Integrity Check Cadence", .ja: "完全検証頻度", .ko: "완전 검증 주기",
        ],
        .usageFullRefreshCadenceDesc: [
            .zh: "定期执行完整校验，确认当前文件全集与缓存状态一致，用于兜底数据完整性。",
            .en: "Periodically perform a full integrity check to ensure the current file set and cached state stay in sync.",
            .ja: "現在のファイル集合とキャッシュ状態が一致しているかを定期的に完全検証し、データ整合性を担保します。",
            .ko: "현재 파일 집합과 캐시 상태가 일치하는지 주기적으로 완전 검증하여 데이터 무결성을 보장합니다.",
        ],
        .usageIncrementalRefresh: [
            .zh: "刷新", .en: "Refresh", .ja: "更新", .ko: "새로고침",
        ],
        .usageFullRefresh: [
            .zh: "完整校验", .en: "Run Integrity Check", .ja: "完全検証", .ko: "완전 검증",
        ],
        .usageClearCacheRebuild: [
            .zh: "清缓存重建", .en: "Clear Cache and Rebuild", .ja: "キャッシュ削除して再構築", .ko: "캐시 삭제 후 재구성",
        ],
        .usageClearCacheRebuildDesc: [
            .zh: "删除本地 usage 快照与文件缓存后重新构建。仅在怀疑缓存异常或升级解析逻辑后使用。",
            .en: "Delete local usage snapshots and file caches, then rebuild. Use only when cache corruption is suspected or parser logic changes.",
            .ja: "ローカルの usage スナップショットとファイルキャッシュを削除して再構築します。キャッシュ異常や解析ロジック更新時のみ使用してください。",
            .ko: "로컬 usage 스냅샷과 파일 캐시를 삭제한 뒤 다시 구성합니다. 캐시 이상이 의심되거나 파서 로직이 바뀐 경우에만 사용하세요.",
        ],
        .usageLastRefreshTime: [
            .zh: "上次刷新", .en: "Last Refresh", .ja: "前回更新", .ko: "마지막 새로고침",
        ],
        .usageNextRefresh: [
            .zh: "下次刷新", .en: "Next Refresh", .ja: "次回更新", .ko: "다음 새로고침",
        ],
        .usageVisualizationTitle: [
            .zh: "统计样式", .en: "Visualization", .ja: "表示形式", .ko: "시각화",
        ],
        .usageVisualizationDesc: [
            .zh: "选择在设置页和菜单中展示的图表样式",
            .en: "Choose the chart style shown in settings and menu",
            .ja: "設定画面とメニューで表示するグラフを選択",
            .ko: "설정과 메뉴에 표시할 차트 스타일을 선택",
        ],
        .usageMetricTitle: [
            .zh: "统计指标", .en: "Metric", .ja: "指標", .ko: "지표",
        ],
        .usageGranularityTitle: [
            .zh: "时间粒度", .en: "Granularity", .ja: "粒度", .ko: "집계 단위",
        ],
        .usageGroupingTitle: [
            .zh: "分组方式", .en: "Grouping", .ja: "グループ化", .ko: "그룹화",
        ],
        .usagePreviewTitle: [
            .zh: "预览", .en: "Preview", .ja: "プレビュー", .ko: "미리보기",
        ],
        .usageEstimatedCostHint: [
            .zh: "金额为估算值，未知模型按 0 处理",
            .en: "Cost is estimated; unknown models are treated as zero-cost",
            .ja: "金額は推定値で、不明なモデルは 0 として扱います",
            .ko: "금액은 추정치이며 알 수 없는 모델은 0 비용으로 처리합니다",
        ],
        .usageNoData: [
            .zh: "暂无 usage 数据", .en: "No usage data yet", .ja: "使用データがありません", .ko: "사용량 데이터가 없습니다",
        ],
        .usageMetricTokens: [
            .zh: "Token 数量", .en: "Tokens", .ja: "トークン数", .ko: "토큰 수",
        ],
        .usageMetricCost: [
            .zh: "估算金额", .en: "Estimated USD", .ja: "推定金額", .ko: "예상 USD",
        ],
        .usageGroupingTotal: [
            .zh: "总量", .en: "Total", .ja: "合計", .ko: "합계",
        ],
        .usageGroupingAgent: [
            .zh: "按 Agent", .en: "By Agent", .ja: "Agent 別", .ko: "에이전트별",
        ],
        .usageGroupingModel: [
            .zh: "按模型", .en: "By Model", .ja: "モデル別", .ko: "모델별",
        ],
        .usageGroupingProject: [
            .zh: "按项目", .en: "By Project", .ja: "プロジェクト別", .ko: "프로젝트별",
        ],
        .usageHeaderDescription: [
            .zh: "配置 token 用量与估算价值统计，并预览菜单中的展示效果。",
            .en: "Configure token usage and estimated cost analytics, preview display in menu.",
            .ja: "トークン使用量と推定コストの統計を設定し、メニューでの表示をプレビューします。",
            .ko: "토큰 사용량 및 예상 비용 통계를 구성하고 메뉴에서 표시를 미리 봅니다.",
        ],
        .usageEnabled: [
            .zh: "已启用", .en: "Enabled", .ja: "有効", .ko: "활성화됨",
        ],
        .usageDisabled: [
            .zh: "已禁用", .en: "Disabled", .ja: "無効", .ko: "비활성화됨",
        ],
        .usageSourcesCount: [
            .zh: "个数据源", .en: "sources", .ja: "ソース", .ko: "소스",
        ],
        .usageRefreshing: [
            .zh: "刷新中", .en: "Refreshing", .ja: "更新中", .ko: "새로고침 중",
        ],
        .usageWaitingFirstRefresh: [
            .zh: "等待首次刷新", .en: "Waiting for first refresh", .ja: "初回更新待ち", .ko: "첫 새로고침 대기 중",
        ],
        .usageUpdatedAt: [
            .zh: "更新于", .en: "Updated ", .ja: "更新日時: ", .ko: "업데이트됨 ",
        ],
        .usageSourceClaudeDesc: [
            .zh: "读取 JSONL usage 记录",
            .en: "Read JSONL usage records",
            .ja: "JSONL usage レコードを読み取り",
            .ko: "JSONL usage 레코드 읽기",
        ],
        .usageSourceCodexDesc: [
            .zh: "解析 session 日志数据",
            .en: "Parse session log data",
            .ja: "セッションログデータを解析",
            .ko: "세션 로그 데이터 파싱",
        ],
        .usageSourceOpenCodeDesc: [
            .zh: "统计 message 数据",
            .en: "Aggregate message data",
            .ja: "メッセージデータを集計",
            .ko: "메시지 데이터 집계",
        ],
        .usageSourceGeminiDesc: [
            .zh: "解析 transcript 文件",
            .en: "Parse transcript files",
            .ja: "トランスクリプトファイルを解析",
            .ko: "트랜스크립트 파일 파싱",
        ],
        .usageStyleGithubDesc: [
            .zh: "类似 Github contributions 的热力图。",
            .en: "Heatmap like GitHub contributions.",
            .ja: "GitHub コントリビューションのようなヒートマップ。",
            .ko: "GitHub 컨트리뷰션 같은 히트맵.",
        ],
        .usageStyleBarDesc: [
            .zh: "适合看周期内的总量对比和堆叠结构。",
            .en: "Compare totals and stacked structure over periods.",
            .ja: "期間内の合計比較と積み上げ構造に適しています。",
            .ko: "기간 내 총량 비교 및 스택 구조에 적합합니다.",
        ],
        .usageStyleLineDesc: [
            .zh: "适合观察趋势变化和多序列走向。",
            .en: "Observe trend changes and multi-series directions.",
            .ja: "トレンド変化と複数シリーズの方向性を観察するのに適しています。",
            .ko: "추세 변화 및 다중 시리즈 방향 관찰에 적합합니다.",
        ],
        .usageHeatmapHint1: [
            .zh: "Github 样式固定展示最近 52 周的日粒度数据。",
            .en: "GitHub style shows last 52 weeks of daily data.",
            .ja: "GitHub スタイルは過去 52 週間の日次データを表示します。",
            .ko: "GitHub 스타일은 지난 52주간의 일일 데이터를 표시합니다.",
        ],
        .usageHeatmapHint2: [
            .zh: "周/月粒度和按 agent/model 拆分仅在柱状图与折线图中生效。",
            .en: "Week/Month granularity and agent/model grouping only work in bar and line charts.",
            .ja: "週/月粒度と agent/model 別の分割は棒グラフと折れ線グラフでのみ有効です。",
            .ko: "주/월 단위 및 에이전트/모델별 그룹화는 막대 및 꺾은선 차트에서만 작동합니다.",
        ],
        .usageUpdating: [
            .zh: "正在更新...", .en: "Updating...", .ja: "更新中...", .ko: "업데이트 중...",
        ],
        .usageRecent39Weeks: [
            .zh: "最近 39 周", .en: "Recent 39 weeks", .ja: "過去 39 週間", .ko: "최근 39주",
        ],
        .usageLow: [
            .zh: "低", .en: "Low", .ja: "低", .ko: "낮음",
        ],
        .usageHigh: [
            .zh: "高", .en: "High", .ja: "高", .ko: "높음",
        ],
        .connectTitle: [
            .zh: "联系我们", .en: "Connect", .ja: "連絡先", .ko: "연락처",
        ],
        .starOnGithub: [
            .zh: "在 GitHub 上给我们点赞", .en: "Star on GitHub", .ja: "GitHub で星をつける", .ko: "GitHub에서 별을 눌러주세요",
        ],
        .starOnGithubDesc: [
            .zh: "如果 VibeBar 对你有帮助，在 GitHub 上的 ⭐ 对我们意义重大！", .en: "If VibeBar helps you, a ⭐ on GitHub means a lot!", .ja: "VibeBar が役立ったら、GitHub での ⭐ は大きな励みになります！", .ko: "VibeBar가 도움이 되었다면 GitHub에서의 ⭐가 큰 힘이 됩니다!",
        ],
        .runningAgents: [
            .zh: "运行中的代理", .en: "Running Agents", .ja: "実行中エージェント", .ko: "실행 중인 에이전트",
        ],
        .activeSessions: [
            .zh: "活跃会话", .en: "Active Sessions", .ja: "アクティブセッション", .ko: "활성 세션",
        ],

// MARK: Activity States
        .stateCompleted: [
            .zh: "完成", .en: "Completed", .ja: "完了", .ko: "완료",
        ],
        .stateIdle: [
            .zh: "空闲", .en: "Idle", .ja: "アイドル", .ko: "유휴",
        ],
        .stateRunning: [
            .zh: "运行中", .en: "Running", .ja: "実行中", .ko: "실행 중",
        ],
        .stateAwaitingInput: [
            .zh: "等待用户", .en: "Awaiting Input", .ja: "入力待ち", .ko: "입력 대기",
        ],
        .stateUnknown: [
            .zh: "未知", .en: "Unknown", .ja: "不明", .ko: "알 수 없음",
        ],
        .stateStopped: [
            .zh: "未启动", .en: "Stopped", .ja: "停止", .ko: "정지",
        ],
        .cliManagedMode: [
            .zh: "VibeBar 托管模式", .en: "VibeBar Managed Mode", .ja: "VibeBar 管理モード", .ko: "VibeBar 관리 모드",
        ],
        .cliManagedModeDesc: [
            .zh: "仅对由 VibeBar 启动的 Codex app-server 会话生效，不会接管已有终端会话。",
            .en: "Only applies to Codex app-server sessions launched by VibeBar; existing terminal sessions are not taken over.",
            .ja: "VibeBar が起動した Codex app-server セッションのみ対象です。既存のターミナルは制御しません。",
            .ko: "VibeBar가 시작한 Codex app-server 세션에만 적용되며 기존 터미널 세션은 제어하지 않습니다.",
        ],
        .stateInferredSuffix: [
            .zh: "推断", .en: "Inferred", .ja: "推定", .ko: "추정",
        ],
        .stateUnknownDetail: [
            .zh: "状态未知", .en: "Status unknown", .ja: "状態不明", .ko: "상태 알 수 없음",
        ],

        // MARK: Sessions / Menu
        .sessionTitle: [
            .zh: "会话", .en: "Sessions", .ja: "セッション", .ko: "세션",
        ],
        .noSessions: [
            .zh: "当前未检测到支持的 TUI 会话",
            .en: "No supported TUI sessions detected",
            .ja: "サポートされている TUI セッションが検出されません",
            .ko: "지원되는 TUI 세션이 감지되지 않음",
        ],
        .unnamedSession: [
            .zh: "未命名会话",
            .en: "Unnamed Session",
            .ja: "無題のセッション",
            .ko: "이름 없는 세션",
        ],
        .sessionRetryInFmt: [
            .zh: "%@ 后重试 · %d/%d",
            .en: "Retry in %@ · %d/%d",
            .ja: "%@ 後に再試行 · %d/%d",
            .ko: "%@ 후 재시도 · %d/%d",
        ],
        .openSessionsDir: [
            .zh: "打开状态目录",
            .en: "Open Status Directory",
            .ja: "ステータスディレクトリを開く",
            .ko: "상태 디렉토리 열기",
        ],
        .purgeStale: [
            .zh: "清理陈旧项",
            .en: "Purge Stale",
            .ja: "古い項目を削除",
            .ko: "오래된 항목 정리",
        ],
        .quit: [
            .zh: "退出", .en: "Quit", .ja: "終了", .ko: "종료",
        ],
        .quitVibeBar: [
            .zh: "退出", .en: "Quit", .ja: "終了", .ko: "종료",
        ],
        .closeWindow: [
            .zh: "关闭窗口",
            .en: "Close Window",
            .ja: "ウインドウを閉じる",
            .ko: "윈도우 닫기",
        ],
        .refresh: [
            .zh: "刷新", .en: "Refresh", .ja: "更新", .ko: "새로고침",
        ],
        .settings: [
            .zh: "设置...", .en: "Settings...", .ja: "設定...", .ko: "설정...",
        ],
        .totalSessionsFmt: [
            .zh: "总会话: %d",
            .en: "Sessions: %d",
            .ja: "セッション合計: %d",
            .ko: "총 세션: %d",
        ],
        .updatedFmt: [
            .zh: "更新: %@",
            .en: "Updated: %@",
            .ja: "更新: %@",
            .ko: "업데이트: %@",
        ],
        .menuSubtitleFmt: [
            .zh: "总会话: %d · 更新: %@",
            .en: "Sessions: %d · Updated: %@",
            .ja: "セッション合計: %d · 更新: %@",
            .ko: "총 세션: %d · 업데이트: %@",
        ],
        .tooltipFmt: [
            .zh: "VibeBar 会话总数: %d",
            .en: "VibeBar sessions: %d",
            .ja: "VibeBar セッション数: %d",
            .ko: "VibeBar 세션 수: %d",
        ],
        .accessibilityFmt: [
            .zh: "VibeBar 会话总数 %d",
            .en: "VibeBar total sessions %d",
            .ja: "VibeBar セッション合計 %d",
            .ko: "VibeBar 총 세션 %d",
        ],
        .legendText: [
            .zh: "颜色: 亮绿=运行中, 亮黄=等待用户, 亮蓝=空闲",
            .en: "Colors: green=running, yellow=awaiting, blue=idle",
            .ja: "色: 緑=実行中, 黄=入力待ち, 青=アイドル",
            .ko: "색상: 초록=실행 중, 노랑=입력 대기, 파랑=유휴",
        ],
        .dirUnknown: [
            .zh: "目录未知",
            .en: "Unknown directory",
            .ja: "ディレクトリ不明",
            .ko: "디렉토리 알 수 없음",
        ],

        // Session Grouping
        .groupSessionsByTool: [
            .zh: "按工具类型分组", .en: "Group by Tool", .ja: "ツール別にグループ化", .ko: "도구별 그룹화",
        ],
        .groupSessionsByToolDesc: [
            .zh: "在菜单中按工具类型分组显示会话",
            .en: "Group sessions by tool type in the menu",
            .ja: "メニューでツールタイプ別にセッションをグループ化",
            .ko: "메뉴에서 도구 유형별로 세션 그룹화",
        ],
        .sessionGroupingTitle: [
            .zh: "会话分组",
            .en: "Session Grouping",
            .ja: "セッショングループ",
            .ko: "세션 그룹화",
        ],
        .sessionGroupingDesc: [
            .zh: "选择会话列表的分组方式",
            .en: "Choose how sessions are grouped in the list",
            .ja: "セッション一覧のグループ方法を選択",
            .ko: "세션 목록 그룹 방식을 선택",
        ],
        .sessionGroupingNone: [
            .zh: "不分组",
            .en: "No Grouping",
            .ja: "グループなし",
            .ko: "그룹 없음",
        ],
        .sessionGroupingTool: [
            .zh: "按工具",
            .en: "By Tool",
            .ja: "ツール別",
            .ko: "도구별",
        ],
        .sessionGroupingProject: [
            .zh: "按项目",
            .en: "By Project",
            .ja: "プロジェクト別",
            .ko: "프로젝트별",
        ],

        // MARK: CLI Settings
        .cliSettingsTitle: [
            .zh: "CLI 设置",
            .en: "CLI Settings",
            .ja: "CLI 設定",
            .ko: "CLI 설정",
        ],
        .cliEnabled: [
            .zh: "启用检测",
            .en: "Enable Detection",
            .ja: "検出を有効化",
            .ko: "감지 활성화",
        ],
        .cliDetectionMethods: [
            .zh: "检测方式",
            .en: "Detection Methods",
            .ja: "検出方式",
            .ko: "감지 방법",
        ],
        .cliDetectionMethodsDesc: [
            .zh: "选择用于检测此 CLI 会话的方法",
            .en: "Choose methods to detect sessions for this CLI",
            .ja: "この CLI のセッション検出に使用する方式を選択",
            .ko: "이 CLI의 세션 감지에 사용할 방법 선택",
        ],
        .cliPluginManagement: [
            .zh: "插件管理",
            .en: "Plugin Management",
            .ja: "プラグイン管理",
            .ko: "플러그인 관리",
        ],
        .cliWrapperCommand: [
            .zh: "Wrapper 命令",
            .en: "Wrapper Command",
            .ja: "Wrapper コマンド",
            .ko: "Wrapper 명령어",
        ],
        .cliResetToDefaults: [
            .zh: "重置为默认",
            .en: "Reset to Defaults",
            .ja: "デフォルトに戻す",
            .ko: "기본값으로 재설정",
        ],
        .cliNoDetectionMethods: [
            .zh: "未选择检测方式",
            .en: "No detection methods selected",
            .ja: "検出方式が選択されていません",
            .ko: "선택된 감지 방법 없음",
        ],

        // MARK: Detection Methods
        .detectionMethodHttpAPI: [
            .zh: "HTTP API",
            .en: "HTTP API",
            .ja: "HTTP API",
            .ko: "HTTP API",
        ],
        .detectionMethodHook: [
            .zh: "Hook",
            .en: "Hook",
            .ja: "Hook",
            .ko: "Hook",
        ],
        .detectionMethodLogFile: [
            .zh: "日志文件",
            .en: "Log File",
            .ja: "ログファイル",
            .ko: "로그 파일",
        ],
        .detectionMethodSessionFile: [
            .zh: "会话文件",
            .en: "Session File",
            .ja: "セッションファイル",
            .ko: "세션 파일",
        ],
        .detectionMethodTranscriptFile: [
            .zh: "转录文件",
            .en: "Transcript File",
            .ja: "トランスクリプト",
            .ko: "트랜스크립트 파일",
        ],
        .detectionMethodProcessScan: [
            .zh: "进程扫描",
            .en: "Process Scan",
            .ja: "プロセススキャン",
            .ko: "프로세스 스캔",
        ],
        .detectionMethodPlugin: [
            .zh: "插件",
            .en: "Plugin",
            .ja: "プラグイン",
            .ko: "플러그인",
        ],

        // MARK: Plugin
        .pluginTitle: [
            .zh: "插件", .en: "Plugins", .ja: "プラグイン", .ko: "플러그인",
        ],
        .pluginSuffix: [
            .zh: " 插件", .en: " Plugin", .ja: " プラグイン", .ko: " 플러그인",
        ],
        .pluginClaudeDesc: [
            .zh: "推荐接入方式：通过插件把 Claude Code 会话状态回传给 VibeBar（优先于 `vibebar claude` wrapper），并支持安装、卸载和更新。",
            .en: "Recommended integration for Claude Code: use the plugin (preferred over `vibebar claude`) to report session status to VibeBar, with install/uninstall/update support.",
            .ja: "Claude Code の推奨連携方式です。`vibebar claude` wrapper よりプラグイン利用を優先し、セッション状態の送信とインストール/削除/更新を行います。",
            .ko: "Claude Code의 권장 연동 방식입니다. `vibebar claude` wrapper보다 플러그인 사용을 우선하며, 세션 상태 전달과 설치/제거/업데이트를 지원합니다.",
        ],
        .pluginOpenCodeDesc: [
            .zh: "推荐接入方式：通过插件把 OpenCode 会话状态回传给 VibeBar（优先于 `vibebar opencode` wrapper），并支持安装、卸载和更新。",
            .en: "Recommended integration for OpenCode: use the plugin (preferred over `vibebar opencode`) to report session status to VibeBar, with install/uninstall/update support.",
            .ja: "OpenCode の推奨連携方式です。`vibebar opencode` wrapper よりプラグイン利用を優先し、セッション状態の送信とインストール/削除/更新を行います。",
            .ko: "OpenCode의 권장 연동 방식입니다. `vibebar opencode` wrapper보다 플러그인 사용을 우선하며, 세션 상태 전달과 설치/제거/업데이트를 지원합니다.",
        ],
        .pluginPiDesc: [
            .zh: "推荐接入方式：通过扩展把 Pi 会话状态回传给 VibeBar（无需 `vibebar pi` wrapper），并支持安装、卸载和更新。",
            .en: "Recommended integration for Pi: use the extension to report session status to VibeBar (no `vibebar pi` wrapper needed), with install/uninstall/update support.",
            .ja: "Pi の推奨連携方式です。拡張機能でセッション状態を VibeBar に送信し（`vibebar pi` wrapper は不要）、インストール/削除/更新を行います。",
            .ko: "Pi의 권장 연동 방식입니다. 확장 기능으로 세션 상태를 VibeBar에 전달하며(`vibebar pi` wrapper 불필요), 설치/제거/업데이트를 지원합니다.",
        ],
        .pluginOhMyPiDesc: [
            .zh: "推荐接入方式：通过扩展把 Oh My Pi 会话状态回传给 VibeBar（无需 `vibebar omp` wrapper），并支持安装、卸载和更新。安装会同步默认与现有 profile。",
            .en: "Recommended integration for Oh My Pi: use the extension to report session status to VibeBar (no `vibebar omp` wrapper needed), with install/uninstall/update support. Installation covers the default profile and existing named profiles.",
            .ja: "Oh My Pi の推奨連携方式です。拡張機能でセッション状態を VibeBar に送信し（`vibebar omp` wrapper は不要）、インストール/削除/更新を行います。インストールは既定と既存の profile に同期します。",
            .ko: "Oh My Pi의 권장 연동 방식입니다. 확장 기능으로 세션 상태를 VibeBar에 전달하며(`vibebar omp` wrapper 불필요), 설치/제거/업데이트를 지원합니다. 설치 시 기본 및 기존 프로필에 동기화됩니다.",
        ],
        .pluginPartialInstalledFmt: [
            .zh: "部分安装 %ld/%ld，请更新",
            .en: "Partially installed %ld/%ld, update required",
            .ja: "一部のみインストール (%ld/%ld)、更新してください",
            .ko: "일부만 설치됨 %ld/%ld, 업데이트 필요",
        ],
        .pluginCliNotFoundFmt: [
            .zh: "未检测到 %@ 命令行",
            .en: "%@ CLI not found",
            .ja: "%@ CLI が見つかりません",
            .ko: "%@ CLI를 찾을 수 없음",
        ],
        .pluginInstalling: [
            .zh: "正在安装...",
            .en: "Installing...",
            .ja: "インストール中...",
            .ko: "설치 중...",
        ],
        .pluginUninstalling: [
            .zh: "正在卸载...",
            .en: "Uninstalling...",
            .ja: "アンインストール中...",
            .ko: "제거 중...",
        ],
        .pluginChecking: [
            .zh: "检测中...",
            .en: "Checking...",
            .ja: "確認中...",
            .ko: "확인 중...",
        ],
        .pluginUpdating: [
            .zh: "正在更新...",
            .en: "Updating...",
            .ja: "アップデート中...",
            .ko: "업데이트 중...",
        ],
        .pluginNotInstalled: [
            .zh: "未安装",
            .en: "Not installed",
            .ja: "未インストール",
            .ko: "미설치",
        ],
        .pluginInstalled: [
            .zh: "已安装",
            .en: "Installed",
            .ja: "インストール済み",
            .ko: "설치됨",
        ],
        .pluginInstall: [
            .zh: "安装", .en: "Install", .ja: "インストール", .ko: "설치",
        ],
        .pluginUninstall: [
            .zh: "卸载", .en: "Uninstall", .ja: "アンインストール", .ko: "제거",
        ],
        .pluginUpdate: [
            .zh: "更新", .en: "Update", .ja: "アップデート", .ko: "업데이트",
        ],
        .pluginFailedFmt: [
            .zh: "%@失败",
            .en: "%@ Failed",
            .ja: "%@失敗",
            .ko: "%@ 실패",
        ],
        .pluginRetry: [
            .zh: "重试", .en: "Retry", .ja: "再試行", .ko: "재시도",
        ],
        .pluginRetryUninstall: [
            .zh: "重试卸载",
            .en: "Retry Uninstall",
            .ja: "アンインストール再試行",
            .ko: "제거 재시도",
        ],
        .pluginLatestNoUpdatedTime: [
            .zh: "已是最新版本",
            .en: "Already up to date",
            .ja: "最新バージョンです",
            .ko: "최신 버전입니다",
        ],
        .pluginLatestWithUpdatedFmt: [
            .zh: "已是最新版本，上次更新 %@",
            .en: "Already up to date, last updated %@",
            .ja: "最新バージョンです。前回更新 %@",
            .ko: "최신 버전입니다. 마지막 업데이트 %@",
        ],
        .pluginUpdateNow: [
            .zh: "立即更新",
            .en: "Update Now",
            .ja: "今すぐ更新",
            .ko: "지금 업데이트",
        ],
        .pluginSkipVersion: [
            .zh: "跳过此版本",
            .en: "Skip This Version",
            .ja: "このバージョンをスキップ",
            .ko: "이 버전 건너뛰기",
        ],
        .pluginUpdatePromptTitleFmt: [
            .zh: "%@ 插件有可用更新（%@）",
            .en: "%@ plugin update available (%@)",
            .ja: "%@ プラグインの更新が利用可能（%@）",
            .ko: "%@ 플러그인 업데이트 사용 가능 (%@)",
        ],
        .pluginUpdatePromptInfoFmt: [
            .zh: "当前版本：%@\n可用版本：%@",
            .en: "Current version: %@\nAvailable version: %@",
            .ja: "現在のバージョン: %@\n利用可能なバージョン: %@",
            .ko: "현재 버전: %@\n사용 가능한 버전: %@",
        ],

        // MARK: Update Checker
        .updateCheckFailed: [
            .zh: "检查更新失败",
            .en: "Update Check Failed",
            .ja: "アップデート確認に失敗",
            .ko: "업데이트 확인 실패",
        ],
        .updateConnectErrorFmt: [
            .zh: "无法连接到 GitHub：%@",
            .en: "Cannot connect to GitHub: %@",
            .ja: "GitHub に接続できません: %@",
            .ko: "GitHub에 연결할 수 없습니다: %@",
        ],
        .updateParseError: [
            .zh: "无法解析服务器响应。",
            .en: "Cannot parse server response.",
            .ja: "サーバー応答を解析できません。",
            .ko: "서버 응답을 분석할 수 없습니다.",
        ],
        .updateRateLimited: [
            .zh: "GitHub API 请求过于频繁，请稍后重试。",
            .en: "GitHub API rate limit reached. Please try again later.",
            .ja: "GitHub API のレート制限に達しました。しばらくしてから再試行してください。",
            .ko: "GitHub API 요청 한도에 도달했습니다. 잠시 후 다시 시도하세요.",
        ],
        .updateRateLimitedWithResetFmt: [
            .zh: "GitHub API 请求过于频繁，请在 %@ 后重试。",
            .en: "GitHub API rate limit reached. Please retry after %@.",
            .ja: "GitHub API のレート制限に達しました。%@ 以降に再試行してください。",
            .ko: "GitHub API 요청 한도에 도달했습니다. %@ 이후에 다시 시도하세요.",
        ],
        .updateHTTPStatusFmt: [
            .zh: "GitHub 返回错误（HTTP %d）。",
            .en: "GitHub returned an error (HTTP %d).",
            .ja: "GitHub からエラーが返されました（HTTP %d）。",
            .ko: "GitHub에서 오류를 반환했습니다(HTTP %d).",
        ],
        .updateAlreadyLatest: [
            .zh: "已是最新版本",
            .en: "Already Up to Date",
            .ja: "最新バージョンです",
            .ko: "최신 버전입니다",
        ],
        .updateAlreadyLatestFmt: [
            .zh: "当前版本 %@ 已是最新。",
            .en: "Version %@ is already the latest.",
            .ja: "現在のバージョン %@ は最新です。",
            .ko: "현재 버전 %@(은)는 최신입니다.",
        ],
        .updateNewVersionFmt: [
            .zh: "发现新版本 v%@",
            .en: "New Version v%@ Available",
            .ja: "新バージョン v%@ が利用可能",
            .ko: "새 버전 v%@ 사용 가능",
        ],
        .updateCurrentInfoFmt: [
            .zh: "当前版本: %@\n\n%@",
            .en: "Current version: %@\n\n%@",
            .ja: "現在のバージョン: %@\n\n%@",
            .ko: "현재 버전: %@\n\n%@",
        ],
        .updateGoDownload: [
            .zh: "前往下载", .en: "Download", .ja: "ダウンロード", .ko: "다운로드",
        ],
        .updateRemindLater: [
            .zh: "稍后提醒",
            .en: "Remind Me Later",
            .ja: "後で通知",
            .ko: "나중에 알림",
        ],
        .ok: [
            .zh: "好", .en: "OK", .ja: "OK", .ko: "확인",
        ],

        // MARK: Console Messages
        .consoleNotGuiSession: [
            .zh: "VibeBar error: 当前不是 macOS 图形控制台会话，无法显示右上角菜单栏图标。\n",
            .en: "VibeBar error: Not a macOS graphical console session. Cannot display menu bar icon.\n",
            .ja: "VibeBar error: macOS のグラフィカルコンソールセッションではないため、メニューバーアイコンを表示できません。\n",
            .ko: "VibeBar error: macOS 그래픽 콘솔 세션이 아니므로 메뉴 막대 아이콘을 표시할 수 없습니다.\n",
        ],
        .consoleRunInTerminal: [
            .zh: "请在本机 Terminal.app / iTerm 中直接运行，或打包为 .app 后从 Finder 启动。\n",
            .en: "Please run directly in Terminal.app / iTerm, or launch as a .app bundle from Finder.\n",
            .ja: "Terminal.app / iTerm で直接実行するか、.app バンドルとして Finder から起動してください。\n",
            .ko: "Terminal.app / iTerm에서 직접 실행하거나 .app 번들로 Finder에서 실행하세요.\n",
        ],
        .consoleCannotReadSession: [
            .zh: "VibeBar warning: 无法读取会话信息，继续尝试启动。\n",
            .en: "VibeBar warning: Cannot read session info, continuing startup.\n",
            .ja: "VibeBar warning: セッション情報を読み取れません。起動を続行します。\n",
            .ko: "VibeBar warning: 세션 정보를 읽을 수 없습니다. 시작을 계속합니다.\n",
        ],
        .consoleStatusBarUnavail: [
            .zh: "VibeBar warning: status bar button unavailable. 可能当前会话不是 GUI/Aqua 会话。\n",
            .en: "VibeBar warning: Status bar button unavailable. The current session may not be a GUI/Aqua session.\n",
            .ja: "VibeBar warning: ステータスバーボタンが利用できません。現在のセッションが GUI/Aqua セッションではない可能性があります。\n",
            .ko: "VibeBar warning: 상태 막대 버튼을 사용할 수 없습니다. 현재 세션이 GUI/Aqua 세션이 아닐 수 있습니다.\n",
        ],

        // MARK: Hooks
        .tabHooks: [
            .zh: "Hooks", .en: "Hooks", .ja: "Hooks", .ko: "Hooks",
        ],
        .hooksTitle: [
            .zh: "自动化 Hooks", .en: "Automation Hooks", .ja: "自動化 Hooks", .ko: "자동화 Hooks",
        ],
        .hooksDesc: [
            .zh: "配置事件触发器，在会话状态变化时执行自定义命令或发送 Webhook。",
            .en: "Configure event triggers to execute custom commands or send webhooks when session states change.",
            .ja: "イベントトリガーを設定し、セッション状態が変化した際にカスタムコマンドを実行したり Webhook を送信したりします。",
            .ko: "이벤트 트리거를 구성하여 세션 상태 변경 시 사용자 지정 명령을 실행하거나 Webhook을 전송합니다.",
        ],
        .hooksEnabled: [
            .zh: "启用", .en: "Enabled", .ja: "有効", .ko: "활성화",
        ],
        .hooksNoHooks: [
            .zh: "暂无配置的 Hook", .en: "No hooks configured", .ja: "設定された Hook がありません", .ko: "구성된 Hook 없음",
        ],
        .hooksAddHook: [
            .zh: "添加 Hook", .en: "Add Hook", .ja: "Hook を追加", .ko: "Hook 추가",
        ],
        .hooksEditHook: [
            .zh: "编辑 Hook", .en: "Edit Hook", .ja: "Hook を編集", .ko: "Hook 편집",
        ],
        .hooksDeleteHook: [
            .zh: "删除 Hook", .en: "Delete Hook", .ja: "Hook を削除", .ko: "Hook 삭제",
        ],
        .hooksDeleteConfirm: [
            .zh: "确定要删除此 Hook 吗？", .en: "Are you sure you want to delete this hook?", .ja: "この Hook を削除してもよろしいですか？", .ko: "이 Hook을 삭제하시겠습니까?",
        ],
        .hooksName: [
            .zh: "名称", .en: "Name", .ja: "名前", .ko: "이름",
        ],
        .hooksNamePlaceholder: [
            .zh: "例如：通知脚本", .en: "e.g., Notification Script", .ja: "例：通知スクリプト", .ko: "예: 알림 스크립트",
        ],
        .hooksTriggers: [
            .zh: "触发条件", .en: "Triggers", .ja: "トリガー", .ko: "트리거",
        ],
        .hooksTriggersDesc: [
            .zh: "选择哪些事件会触发此 Hook",
            .en: "Select which events will trigger this hook",
            .ja: "この Hook をトリガーするイベントを選択",
            .ko: "이 Hook을 트리거할 이벤트 선택",
        ],
        .hooksTools: [
            .zh: "工具过滤", .en: "Tool Filter", .ja: "ツールフィルター", .ko: "도구 필터",
        ],
        .hooksToolsAll: [
            .zh: "所有工具", .en: "All Tools", .ja: "すべてのツール", .ko: "모든 도구",
        ],
        .hooksActionType: [
            .zh: "动作类型", .en: "Action Type", .ja: "アクションタイプ", .ko: "동작 유형",
        ],
        .hooksShellCommand: [
            .zh: "Shell 命令", .en: "Shell Command", .ja: "シェルコマンド", .ko: "셸 명령",
        ],
        .hooksShellCommandPlaceholder: [
            .zh: "例如：notify-send \"$VIBEBAR_TOOL 完成\"", .en: "e.g., notify-send \"$VIBEBAR_TOOL completed\"", .ja: "例：notify-send \"$VIBEBAR_TOOL 完了\"", .ko: "예: notify-send \"$VIBEBAR_TOOL 완료\"",
        ],
        .hooksWebhookURL: [
            .zh: "Webhook URL", .en: "Webhook URL", .ja: "Webhook URL", .ko: "Webhook URL",
        ],
        .hooksWebhookURLPlaceholder: [
            .zh: "例如：https://example.com/webhook", .en: "e.g., https://example.com/webhook", .ja: "例：https://example.com/webhook", .ko: "예: https://example.com/webhook",
        ],
        .hooksWebhookMethod: [
            .zh: "HTTP 方法", .en: "HTTP Method", .ja: "HTTP メソッド", .ko: "HTTP 메서드",
        ],
        .hooksWebhookHeaders: [
            .zh: "请求头", .en: "Headers", .ja: "ヘッダー", .ko: "헤더",
        ],
        .hooksTimeout: [
            .zh: "超时时间（秒）", .en: "Timeout (seconds)", .ja: "タイムアウト（秒）", .ko: "시간 초과 (초)",
        ],
        .hookTriggerSessionStarted: [
            .zh: "会话开始", .en: "Session Started", .ja: "セッション開始", .ko: "세션 시작",
        ],
        .hookTriggerSessionEnded: [
            .zh: "会话结束", .en: "Session Ended", .ja: "セッション終了", .ko: "세션 종료",
        ],
        .hookTriggerStateChanged: [
            .zh: "状态变化", .en: "State Changed", .ja: "状態変化", .ko: "상태 변경",
        ],
        .hookTriggerRunningToIdle: [
            .zh: "任务完成（运行→空闲）", .en: "Task Completed (Running → Idle)", .ja: "タスク完了（実行中→アイドル）", .ko: "작업 완료 (실행 중 → 유휴)",
        ],
        .hookTriggerRunningToAwaiting: [
            .zh: "等待输入（运行→等待）", .en: "Awaiting Input (Running → Awaiting)", .ja: "入力待ち（実行中→待機）", .ko: "입력 대기 (실행 중 → 대기)",
        ],
        .hookTriggerIdleToRunning: [
            .zh: "恢复运行（空闲→运行）", .en: "Resumed (Idle → Running)", .ja: "再開（アイドル→実行中）", .ko: "재개 (유휴 → 실행 중)",
        ],
        .hookActionShell: [
            .zh: "执行 Shell 命令", .en: "Execute Shell Command", .ja: "シェルコマンド実行", .ko: "셸 명령 실행",
        ],
        .hookActionWebhook: [
            .zh: "发送 HTTP Webhook", .en: "Send HTTP Webhook", .ja: "HTTP Webhook 送信", .ko: "HTTP Webhook 전송",
        ],
    ]
    // swiftlint:enable function_body_length
}
