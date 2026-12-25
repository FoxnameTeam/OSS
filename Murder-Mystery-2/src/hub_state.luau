return function(ctx)
    ctx.VirtualUser = nil
    local tbl2
    tbl2 = { General = ctx.Tabs.Misc, Murderer = ctx.Tabs.Combat, Sheriff = ctx.Tabs.Combat, Farm = ctx.Tabs.Farm }

    pcall(function()
        ctx.Tabs.ESP:Select()
    end)

    local Players
    Players = game:GetService("Players")
    local RunService
    RunService = game:GetService("RunService")
    local TweenService
    TweenService = game:GetService("TweenService")
    local ReplicatedStorage
    ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Lighting
    Lighting = game:GetService("Lighting")
    local StarterGui
    StarterGui = game:GetService("StarterGui")
    ctx.currentCamera = workspace.CurrentCamera
    local UserInputService
    UserInputService = game:GetService("UserInputService")
    local TeleportService
    TeleportService = game:GetService("TeleportService")
    local GuiService
    GuiService = game:GetService("GuiService")
    local HttpService
    HttpService = game:GetService("HttpService")
    local localPlayer
    localPlayer = Players.LocalPlayer
    local flag6
    flag6 = false

    ctx.fn6 = function(arg)
        return false
    end

    ctx.fn7 = function(arg) end

    ctx.fn8 = function(arg) end

    ctx.fn9 = function(arg)
        return false
    end

    local localChar
    localChar = { character = localPlayer.Character }
    localChar.humanoid = localChar.character and localChar.character:FindFirstChildOfClass("Humanoid")
    localChar.rootPart = localChar.character and localChar.character:FindFirstChild("HumanoidRootPart")
    local cleanupDeadConns, trackConn
    local trackedConnections = {}

    cleanupDeadConns = function()
        for i = #trackedConnections, 1, -1 do
            local v8 = trackedConnections[i]

            if not v8 or v8.Connected == false then
                table.remove(trackedConnections, i)
            end
        end
    end

    trackConn = function(arg)
        if arg then
            if #trackedConnections >= 64 then
                cleanupDeadConns()
            end

            table.insert(trackedConnections, arg)
        end

        return arg
    end

    local Hub

    Hub = {
        PlayerESP = false,
        PlayerESPStyle = "Filled",
        LineESP = false,
        NametagESP = false,
        GunESP = false,
        CoinESP = false,
        BulletTracer = {
            enabled = false,
            color = Color3.fromRGB(255, 55, 75),
            thickness = 0.35,
            duration = 1,
            folder = nil,
            shotCooldown = 3,
            lastDrawAt = 0,
        },
        ESP360 = false,
        DroppedGunNotify = false,
        ESPTable = {},
        ESPPlayerConnections = {},
        GunESPTable = {},
        CoinESPTable = {},
        CoinESPAddedConnection = nil,
        CoinESPRemovingConnection = nil,
        CoinESPMap = nil,
        CoinESPContainer = nil,
        CoinESPGeneration = 0,
        AimEnabled = false,
        AimlockPart = "Head",
        AimPrediction = true,
        AimPredictionStrength = 5,
        PredictionStrength = 5,
        AimStyle = "Aimlock",
        AimSticky = true,
        OnlyAimWhileSheriff = false,
        IgnoreWalls = false,
        HideFOV = false,
        FOV = 150,
        FlyEnabled = false,
        FlySpeed = 50,
        WalkSpeed = 16,
        inLobby = false,
    }

    local cameraFov = workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView
    Hub.PlayerFOV = math.clamp(type(cameraFov) == "number" and cameraFov or 70, 40, 120)
    Hub.NoclipEnabled = false
    Hub.JumpPower = 50
    Hub.InfiniteJumpEnabled = false
    Hub.SpeedGlitchEnabled = false
    Hub.SpeedGlitchPower = 2
    Hub.JumpConnection = nil
    Hub.StartFly = nil
    Hub.StopFly = nil
    Hub.ToggleInfiniteJump = nil
    Hub.SetupInfiniteJump = nil
    Hub.CleanupSelector = nil
    Hub.CleanupRadio = nil
    Hub.ToggleAutoShoot = nil
    Hub.ToggleThrowKnifeButton = nil
    Hub.UpdateAutoShoot = nil
    Hub.TriggerAutoShootInput = nil
    Hub.TriggerThrowKnifeInput = nil
    Hub.UpdateAimBinding = nil
    Hub.AutoShootTouchGui = nil
    Hub.AutoShootTouchButton = nil

    Hub.AutoShootState = {
        enabled = false,
        mode = "Normal",
        part = "Head",
        cooldown = 0.5,
        tapWindow = 2.25,
        retryInterval = 0.1,
        inputCooldown = 0.18,
        inputBusy = false,
        inputGeneration = 0,
        nextInputAt = 0,
        offset = 2.8,
        lastShotAt = 0,
    }

    Hub.AutoShootDragState = {
        enabled = false,
        size = "Medium",
        shape = "Square",
        backgroundColor = Color3.fromRGB(18, 18, 18),
        outlineColor = Color3.fromRGB(174, 92, 255),
        textColor = Color3.fromRGB(240, 236, 247),
        position = UDim2.new(0.84, 0, 0.62, 0),
        draggable = false,
        gui = nil,
        button = nil,
        beginConn = nil,
        inputConn = nil,
        globalConn = nil,
        endConn = nil,
        input = nil,
        start = nil,
        startPos = nil,
        dragging = false,
    }

    Hub.AutoGunTouchEnabled = false
    Hub.AutoGunTouchSources = { misc = false }
    Hub.AutoGunTouchPending = {}
    Hub.SetAutoGunTouchSource = nil
    Hub.AutoGunTouchControl = nil
    Hub.AutoGunTouchBeforeCoinFarm = false
    Hub.AutoGunTouchForcedByCoinFarm = false
    Hub.SetCoinFarmAutoGunTouch = nil
    Hub.TakeDroppedGunOnce = nil

    Hub.GetGunButtonState = {
        enabled = false,
        size = "Medium",
        shape = "Square",
        position = UDim2.new(0.84, 0, 0.71, 0),
        draggable = false,
        gui = nil,
        button = nil,
        beginConn = nil,
        inputConn = nil,
        globalConn = nil,
        endConn = nil,
        input = nil,
        start = nil,
        startPos = nil,
        dragging = false,
    }

    Hub.BombJump = { busy = false, nextReadyAt = 0, cooldown = 22 }

    Hub.BombJumpButtonState = {
        enabled = false,
        size = "Medium",
        shape = "Square",
        position = UDim2.new(0.84, 0, 0.8, 0),
        draggable = false,
        gui = nil,
        button = nil,
        beginConn = nil,
        inputConn = nil,
        globalConn = nil,
        endConn = nil,
        input = nil,
        start = nil,
        startPos = nil,
        dragging = false,
    }

    Hub.QuickMenuState = {
        enabled = false,
        open = false,
        position = UDim2.new(0.91, 0, 0.5, 0),
        gui = nil,
        button = nil,
        actions = {},
        connections = {},
        dragging = false,
        dragInput = nil,
        dragStart = nil,
        dragStartPosition = nil,
        dragMoved = false,
    }

    Hub.RunBombJump = nil
    Hub.AntiFlingEnabled = false
    Hub.AntiFlingSources = { manual = false }
    Hub.SetAntiFlingSource = nil
    Hub.SetCoinFarmAntiFling = nil

    Hub.ThrowKnifeButtonState = {
        enabled = false,
        mode = "Normal",
        size = "Medium",
        shape = "Square",
        backgroundColor = Color3.fromRGB(112, 35, 185),
        outlineColor = Color3.fromRGB(195, 130, 255),
        textColor = Color3.fromRGB(255, 255, 255),
        position = UDim2.new(0.84, 0, 0.53, 0),
        draggable = false,
        gui = nil,
        button = nil,
        beginConn = nil,
        inputConn = nil,
        globalConn = nil,
        endConn = nil,
        inputCooldown = 0.4,
        inputBusy = false,
        nextInputAt = 0,
        input = nil,
        start = nil,
        startPos = nil,
        dragging = false,
    }

    Hub.RoleState = { cache = {}, lastGunDropPicker = nil, lastGunDropAt = 0, gunDropPickerTtl = 2.5 }
    Hub.AutoExecuteOnTeleport = true

    Hub.ShowLockedDialog = function(title, content)
        local win = (ctx.foxnameMM2Runtime and ctx.foxnameMM2Runtime.window) or ctx.Window
        if win and type(win.Dialog) == "function" then
            pcall(function()
                win:Dialog({
                    Title = title or "Feature Locked",
                    Content = content or "This option cannot be changed while Coin Farm is active.",
                    Icon = "alert-triangle",
                    Buttons = {
                        {
                            Title = "OK",
                            Variant = "Primary",
                            Callback = function() end,
                        },
                    },
                })
            end)
        elseif ctx.WindUI and type(ctx.WindUI.Popup) == "function" then
            pcall(function()
                ctx.WindUI:Popup({
                    Title = title or "Feature Locked",
                    Content = content or "This option cannot be changed while Coin Farm is active.",
                    Icon = "alert-triangle",
                    Buttons = {
                        {
                            Title = "OK",
                            Variant = "Primary",
                            Callback = function() end,
                        },
                    },
                })
            end)
        elseif ctx.WindUI and type(ctx.WindUI.Notify) == "function" then
            pcall(function()
                ctx.WindUI:Notify({
                    Title = title or "Feature Locked",
                    Content = content or "This option cannot be changed while Coin Farm is active.",
                    Duration = 3,
                })
            end)
        end
    end

    Hub.RoundState = {
        active = false,
        coinsReady = false,
        initialized = false,
        startedAt = 0,
        currentMapName = nil,
        currentMapInstance = nil,
        mapReceivedAt = 0,
    }

    Hub.Crosshair = {
        enabled = false,
        style = "star",
        mode = "Shiftlock / First Person",
        size = 30,
        speed = 360,
        frameInterval = UserInputService.TouchEnabled and 0.033333333333333333 or 0.016666666666666666,
        rgb = false,
        color = Color3.fromRGB(255, 255, 255),
        root = nil,
        parts = {},
        connection = nil,
        angle = 0,
        lastUpdate = 0,
        cursorHidden = false,
        suppressCursor = false,
        cursorConnection = nil,
        originalMouseIconEnabled = nil,
        userGameSettings = (function()
            if typeof(UserSettings) ~= "function" then
                return nil
            end
            local ok, svc = pcall(function()
                return UserSettings():GetService("UserGameSettings")
            end)
            return ok and svc or nil
        end)(),
        iconModule = nil,
        iconLoading = false,
        icons = {
            star = "rbxassetid://136141469398409",
            heart = "rbxassetid://116559368303288",
            ["circle-plus"] = "rbxassetid://113157136350384",
            crosshair = "rbxassetid://134242818164054",
        },
    }

    Hub.Spinbot = { enabled = false, speed = 1, connection = nil, humanoid = nil, originalAutoRotate = nil }

    Hub.HitboxExpander = {
        enabled = false,
        size = 6,
        visible = false,
        originals = {},
        playerConnections = {},
        partConnections = {},
        localPlayerConnection = nil,
        localCharacterConnection = nil,
        localToolConnections = {},
        stabGeneration = 0,
        stabActive = false,
    }

    Hub.NoclipParts = {}
    Hub.NoclipConn = nil
    Hub.NoclipStepConn = nil
    Hub.NoclipNextRefresh = 0
    Hub.FlingActive = false
    Hub.FlingAllRunning = false
    Hub.SelectedFlingName = nil
    Hub.FlingOldPos = nil
    Hub.SafezonePart = nil
    Hub.XRayEnabled = false
    Hub.XRayOriginal = {}
    Hub.XRayConn = nil
    Hub.XRayRemoveConn = nil
    Hub.XRayRefreshConn = nil
    Hub.XRayScanGeneration = 0
    Hub.XRayMap = nil

    Hub.XRayButtonState = {
        enabled = false,
        size = "Medium",
        shape = "Square",
        position = UDim2.new(0.84, 0, 0.35, 0),
        draggable = false,
        gui = nil,
        button = nil,
        beginConn = nil,
        inputConn = nil,
        globalConn = nil,
        endConn = nil,
        input = nil,
        start = nil,
        startPos = nil,
        dragging = false,
    }

    Hub.WallPhaseButtonState = {
        enabled = false,
        size = "Medium",
        shape = "Square",
        backgroundColor = Color3.fromRGB(27, 24, 34),
        outlineColor = Color3.fromRGB(174, 92, 255),
        textColor = Color3.fromRGB(255, 255, 255),
        position = UDim2.new(0.84, 0, 0.26, 0),
        draggable = false,
        gui = nil,
        button = nil,
        beginConn = nil,
        inputConn = nil,
        globalConn = nil,
        endConn = nil,
        input = nil,
        start = nil,
        startPos = nil,
        dragging = false,
    }

    Hub.FlyButtonState = {
        enabled = false,
        size = "Medium",
        shape = "Square",
        position = UDim2.new(0.66, 0, 0.71, 0),
        draggable = false,
        gui = nil,
        button = nil,
        beginConn = nil,
        inputConn = nil,
        globalConn = nil,
        endConn = nil,
        input = nil,
        start = nil,
        startPos = nil,
        dragging = false,
    }

    Hub.NoclipButtonState = {
        enabled = false,
        size = "Medium",
        shape = "Square",
        position = UDim2.new(0.66, 0, 0.8, 0),
        draggable = false,
        gui = nil,
        button = nil,
        beginConn = nil,
        inputConn = nil,
        globalConn = nil,
        endConn = nil,
        input = nil,
        start = nil,
        startPos = nil,
        dragging = false,
    }

    Hub.AimlockButtonState = {
        enabled = false,
        size = "Medium",
        shape = "Square",
        position = UDim2.new(0.84, 0, 0.44, 0),
        draggable = false,
        gui = nil,
        button = nil,
        beginConn = nil,
        inputConn = nil,
        globalConn = nil,
        endConn = nil,
        input = nil,
        start = nil,
        startPos = nil,
        dragging = false,
    }

    Hub.InvisibilityEnabled = false
    Hub.InvisibilityTransparency = 0.75
    Hub.InvisibilitySeatName = "invischair"
    Hub.InvisibilitySeatTeleportPosition = Vector3.new(-25.95, 400, 3537.55)
    Hub.InvisibilityDescAddedConn = nil
    Hub.InvisibilityRefreshConn = nil
    Hub.WalkSpeedConn = nil

    Hub.TouchButtons = {
        XRayToggleControl = nil,
        XRayKeybindControl = nil,
        AimToggleControl = nil,
        FlyToggleControl = nil,
        NoclipToggleControl = nil,
        AutoShootToggleControl = nil,
        ThrowKnifeToggleControl = nil,
        Theme = {
            backgroundColor = Color3.fromRGB(27, 24, 34),
            accentColor = Color3.fromRGB(174, 92, 255),
            textColor = Color3.fromRGB(240, 236, 247),
        },
        iconModule = nil,
        iconLoading = false,
        iconCache = {},
        remoteIconCache = {},
        remoteIconLoading = {},
        remoteIconFailed = {},
        iconFallback = {
            default = "rbxassetid://130359823580534",
            eye = "rbxassetid://100033680381365",
            target = "rbxassetid://87563802520297",
            hand = "rbxassetid://130703864968637",
            bomb = "rbxassetid://139223800924636",
            ["brick-wall"] = "rbxassetid://112878522258821",
            slice = "rbxassetid://95810504278179",
            crosshair = "rbxassetid://134242818164054",
            send = "rbxassetid://97136202386756",
            circle = "rbxassetid://130359823580534",
        },
        Icons = {
            XRay = "eye",
            Aimlock = "target",
            ["Get Gun"] = "hand",
            ["Bomb Jump"] = "bomb",
            ["Wall Glitch"] = "brick-wall",
            ["Throw Knife"] = "slice",
            Shoot = "crosshair",
            ["Auto Shoot"] = "crosshair",
            AutoShoot = "crosshair",
            Fly = "rocket",
            Noclip = "grid-3x3",
        },
        RemoteIcons = {
            XRay = "xray.png",
            Aimlock = "aimlock.png",
            ["Get Gun"] = "get-gun.png",
            ["Bomb Jump"] = "bomb-jump.png",
            ["Wall Glitch"] = "wall-glitch.png",
            ["Throw Knife"] = "throw-knife.png",
            Shoot = "shoot.png",
            ["Auto Shoot"] = "shoot.png",
            AutoShoot = "shoot.png",
            Fly = "fly.png",
            Noclip = "noclip.png",
        },
        Sizes = {
            Small = { size = UDim2.fromOffset(135, 52), textSize = 21 },
            Medium = { size = UDim2.fromOffset(170, 70), textSize = 28 },
            Large = { size = UDim2.fromOffset(210, 86), textSize = 32 },
        },
    }

    Hub.AutoPrestige = {
        enabled = false,
        waitingForServer = false,
        requestedPrestige = nil,
        lastRequestAt = 0,
        connection = nil,
        control = nil,
        profile = nil,
        profileRefreshedAt = 0,
        lastKnownPrestige = nil,
        blackScreenPrestige = nil,
        blackScreenPrestigeResetPending = false,
        levelModule = nil,
    }

    Hub.AutoClaimReward = {
        enabled = true,
        connection = nil,
        control = nil,
    }

    Hub.CoinFarm = {
        enabled = false,
        mode = "CFrame",
        position = "Normal",
        movementMode = "Stop and Go",
        movementModeControl = nil,
        nextCoin = nil,
        speed = 28,
        speedControl = nil,
        lobbyFarmEnabled = false,
        lobbyFarmControl = nil,
        currentCFrame = nil,
        touchedCoins = {},
        teleportHistory = {},
        blackScreenEnabled = false,
        disable3DRendering = false,
        blackScreenGui = nil,
        blackScreenStartedAt = 0,
        sessionStartedAt = 0,
        resumedSessionElapsed = 0,
        antiAfkLastAt = 0,
        blackScreenUpdateGeneration = 0,
        blackScreenLabels = {},
        blackScreenControl = nil,
        renderingControl = nil,
        reduceCoinVisuals = UserInputService.TouchEnabled,
        optimizedCoinVisuals = setmetatable({}, { __mode = "k" }),
        phase = "Disabled",
        generation = 0,
        workerRunning = false,
        coins = {},
        retryUntil = {},
        contactAttempts = {},
        coinVisualParts = setmetatable({}, { __mode = "k" }),
        currentCoin = nil,
        candidatePoolSize = 3,
        candidateMaxDistanceDelta = nil,
        useRandomCoinSelection = false,
        selectCoinCandidate = nil,
        targetingMethod = "Advanced method",
        targetingMethodControl = nil,
        indexedMap = nil,
        indexedCoinContainer = nil,
        mapAddedConnection = nil,
        mapRemovingConnection = nil,
        lastIndexAttemptAt = 0,
        lastBagCount = nil,
        bagMaximum = nil,
        bagFull = false,
        resetRequestedForBag = false,
        xpFarmEnabled = false,
        serverHopLowPlayers = false,
        serverHopPlayerThreshold = 4,
        serverHopRunning = false,
        serverHopCount = 0,
        serverHopTimerEnabled = false,
        serverHopTimerMinutes = 15,
        serverHopTimerStartedAt = 0,
        resumedFromServerHop = false,
        webhookUrl = "",
        webhookDraft = "",
        webhookInput = nil,
        webhookGeneration = 0,
        bagWebhookSent = false,
        serverHopControl = nil,
        serverHopThresholdControl = nil,
        serverHopTimerToggle = nil,
        serverHopTimerControl = nil,
        antiBotEnabled = false,
        antiBotControl = nil,
        antiBotLastCount = 0,
        StartLowPlayerServerHop = nil,
        StartAntiBotServerHop = nil,
        xpWaitRunning = false,
        xpWaitGeneration = 0,
        xpWaitShotStarted = false,
        xpWaitFlingAttempted = false,
        endRoundEnabled = false,
        endRoundRunning = false,
        endRoundCompleted = false,
        endRoundGeneration = 0,
        endRoundDeathRequested = false,
        endRoundRespawnRetryRunning = false,
        endRoundRespawnRetryGeneration = 0,
        lastLocalDead = false,
        endRoundMode = "Normal (shooting)",
        endRoundModeControl = nil,
        flingMurderer = nil,
        flingSheriff = nil,
        flingAll = nil,
        getSheriffFlingTarget = nil,
        sheriffFlingRunning = false,
        sheriffFlingBlocking = false,
        sheriffFlingCompleted = false,
        shootMurderer = nil,
        runKnifeAura = nil,
        totalCollected = 0,
        totalEarnedXP = 0,
        lastObservedXP = nil,
        ownedCoinAmountLabel = nil,
        bagCurrentValue = nil,
        bagCountLabel = nil,
        ranThisRound = false,
        endTeleportDone = false,
        safetyChecked = false,
        safetyStartedAt = 0,
        murdererNearRange = 30,
        nextMurdererCheckAt = 0,
        nextMurdererEscapeAt = 0,
        evasionGraceUntil = 0,
        escapeCoin = nil,
        escapeUnderActive = false,
        activeTween = nil,
        underCharacter = nil,
        underParts = {},
        underToolMassless = {},
        underAddedConnection = nil,
        stabilizer = nil,
        stabilizerRoot = nil,
        nextUnderEnforceAt = 0,
        statsControl = nil,
        toggleControl = nil,
        xpFarmControl = nil,
        UpdateXPFarmLock = nil,
        endRoundControl = nil,
        modeControl = nil,
        positionControl = nil,
        lastStatsText = nil,
    }

    Hub.ShowRoundTimer = false
    Hub.ShowTimerControl = nil
    Hub.ShowTimerBeforeXPFarm = false
    Hub.ShowTimerForcedByXPFarm = false
    Hub.SetXPFarmTimerForced = nil
    Hub.UpdateRoundTimer = nil
    Hub.MobileRoundTimerGui = nil
    Hub.AvoidMurderer = { enabled = false, distance = 35, nextTeleportAt = 0, accumulator = 0, connection = nil }
    Hub.AutoMapVote = { enabled = false, board = "Board 1", thread = nil, control = nil, boardControl = nil }

    pcall(function()
        ctx.VirtualUser = game:GetService("VirtualUser")
    end)

    trackConn(localPlayer.Idled:Connect(function()
        if not Hub.CoinFarm.enabled or not ctx.VirtualUser then
            return
        end
        local now = os.clock()
        if now - Hub.CoinFarm.antiAfkLastAt < 30 then
            return
        end
        Hub.CoinFarm.antiAfkLastAt = now
        local currentCamera2 = workspace.CurrentCamera
        local cFrame = currentCamera2 and currentCamera2.CFrame or CFrame.new()

        pcall(function()
            ctx.VirtualUser:CaptureController()
            ctx.VirtualUser:Button2Down(Vector2.new(0, 0), cFrame)
        end)

        task.delay(0.1, function()
            pcall(function()
                ctx.VirtualUser:Button2Up(Vector2.new(0, 0), cFrame)
            end)
        end)
    end))
    ctx.GuiService = GuiService
    ctx.HttpService = HttpService
    ctx.Hub = Hub
    ctx.Lighting = Lighting
    ctx.Players = Players
    ctx.ReplicatedStorage = ReplicatedStorage
    ctx.RunService = RunService
    ctx.StarterGui = StarterGui
    ctx.TeleportService = TeleportService
    ctx.TweenService = TweenService
    ctx.UserInputService = UserInputService
    ctx.cleanupDeadConns = cleanupDeadConns
    ctx.localChar = localChar
    ctx.localPlayer = localPlayer
    ctx.tbl2 = tbl2
    ctx.disconnectAllConns = function()
        for i = #trackedConnections, 1, -1 do
            local conn = trackedConnections[i]
            if conn and conn.Connected then
                pcall(function()
                    conn:Disconnect()
                end)
            end
            trackedConnections[i] = nil
        end
    end
    ctx.trackConn = trackConn
end
