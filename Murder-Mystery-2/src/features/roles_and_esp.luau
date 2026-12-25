return function(ctx)
    local Hub = ctx.Hub
    local Players = ctx.Players
    local ReplicatedStorage = ctx.ReplicatedStorage
    local RunService = ctx.RunService
    local localPlayer = ctx.localPlayer
    local safeRequire = ctx.safeRequire
    local trackConn = ctx.trackConn
    ctx.fn23 = function()
        return Hub.CoinFarm.TeleportToSafezone(true, true)
    end

    ctx.fn24 = function(arg)
        return arg and arg:IsA("BasePart") and arg.Name == "GunDrop"
    end

    local function fn43()
        local gunDrop = workspace:FindFirstChild("GunDrop")
        return gunDrop ~= nil and gunDrop:IsA("BasePart")
    end

    local function fn44(lastGunDropPicker)
        if not lastGunDropPicker then
            return
        end
        Hub.RoleState.lastGunDropPicker = lastGunDropPicker
        Hub.RoleState.lastGunDropAt = tick()
    end

    local function fn45()
        if not Hub.RoleState.lastGunDropPicker or not Hub.RoleState.lastGunDropPicker.Parent then
            return nil
        end
        local lastGunDropAt = Hub.RoleState.lastGunDropAt
        if Hub.RoleState.gunDropPickerTtl < tick() - lastGunDropAt then
            return nil
        end
        return Hub.RoleState.lastGunDropPicker
    end

    Hub.LobbyCache = workspace:FindFirstChild("Lobby")

    local function fn46()
        if Hub.LobbyCache and Hub.LobbyCache.Parent then
            return Hub.LobbyCache
        end
        Hub.LobbyCache = workspace:FindFirstChild("Lobby")
        return Hub.LobbyCache
    end

    ctx.fn25 = function(arg)
        local v9 = fn46()
        arg = arg and arg.Character
        return v9 and arg and arg:IsDescendantOf(v9)
    end

    ctx.fn26 = function(arg)
        local character_ = arg and arg.Character
        character_ = character_ and character_:FindFirstChildOfClass("Humanoid")
        return character_ and character_.Health > 0
    end

    ctx.fn27 = function(arg)
        if not arg or type(Hub.RoleState.cache) ~= "table" then
            return nil
        end
        local v9 = Hub.RoleState.cache[arg.Name]
            or Hub.RoleState.cache[tostring(arg.UserId)]
            or Hub.RoleState.cache[arg.UserId]
        if type(v9) ~= "table" then
            return nil
        end
        local role = v9.Role
        if role == "Murderer" or role == "Sheriff" or role == "Innocent" or role == "Zombie" then
            return role
        end
        return nil
    end

    ctx.fn28 = nil

    ctx.fn29 = function(arg)
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= localPlayer and player.Character then
                if ctx.fn28(player) == arg then
                    return player
                end
            end
        end

        return nil
    end

    ctx.fn30 = function()
        if type(Hub.RoleState.cache) ~= "table" or next(Hub.RoleState.cache) == nil then
            Hub.RoleState.Sync(false)
        end
        for _, player in ipairs(Players:GetPlayers()) do
            if not ctx.fn26(player) then
                continue
            end
            local backpack = player:FindFirstChildOfClass("Backpack")
            if
                backpack
                and (
                    backpack:FindFirstChild("Knife")
                    or backpack:FindFirstChild("ZombieKnife")
                    or backpack:FindFirstChild("Claws")
                )
            then
                return player
            end
        end

        for _, player in ipairs(Players:GetPlayers()) do
            if not ctx.fn26(player) then
                continue
            end
            local character_ = player.Character
            if
                character_
                and (
                    character_:FindFirstChild("Knife")
                    or character_:FindFirstChild("ZombieKnife")
                    or character_:FindFirstChild("Claws")
                )
            then
                return player
            end
        end

        for _, player in ipairs(Players:GetPlayers()) do
            if ctx.fn26(player) and (ctx.fn27(player) == "Murderer" or ctx.fn27(player) == "Zombie") then
                return player
            end
        end

        return nil
    end

    ctx.fn31 = function()
        if type(Hub.RoleState.cache) ~= "table" or next(Hub.RoleState.cache) == nil then
            Hub.RoleState.Sync(false)
        end
        for _, player in ipairs(Players:GetPlayers()) do
            if not ctx.fn26(player) then
                continue
            end
            local backpack = player:FindFirstChildOfClass("Backpack")
            if backpack and backpack:FindFirstChild("Gun") then
                return player
            end
        end

        for _, player in ipairs(Players:GetPlayers()) do
            if not ctx.fn26(player) then
                continue
            end
            local character_ = player.Character
            if character_ and character_:FindFirstChild("Gun") then
                return player
            end
        end

        local v9 = fn45()
        if v9 and ctx.fn26(v9) then
            return v9
        end

        if not fn43() then
            for _, player in ipairs(Players:GetPlayers()) do
                if ctx.fn26(player) and ctx.fn27(player) == "Sheriff" then
                    return player
                end
            end
        end

        return nil
    end

    ctx.fn28 = function(arg)
        if not arg or not ctx.fn26(arg) then
            return "Innocent"
        end

        if ctx.fn27(arg) == "Zombie" then
            return "Zombie"
        end

        local backpack = arg:FindFirstChildOfClass("Backpack")
        local character = arg.Character
        if
            (backpack and (backpack:FindFirstChild("ZombieKnife") or backpack:FindFirstChild("Claws")))
            or (character and (character:FindFirstChild("ZombieKnife") or character:FindFirstChild("Claws")))
        then
            return "Zombie"
        end

        if arg == ctx.fn30() then
            return ctx.fn27(arg) == "Zombie" and "Zombie" or "Murderer"
        end

        if arg == ctx.fn31() then
            return "Sheriff"
        end
        return "Innocent"
    end

    Hub.CoinFarm.flingMurderer = function()
        local v9 = ctx.fn30()
        if not v9 or v9 == localPlayer then
            return false
        end
        return ctx.fn20(v9.Name) == true
    end

    Hub.CoinFarm.flingAll = function()
        if Hub.FlingActive or Hub.FlingAllRunning then
            return false
        end
        Hub.FlingAllRunning = true
        local anyFlung = false
        local murderer = ctx.fn30()
        if murderer and murderer ~= localPlayer and murderer.Parent and ctx.fn26(murderer) then
            if ctx.fn20(murderer.Name, nil, 1, true) == true then
                anyFlung = true
            end
            task.wait(0.1)
        end
        local players = Players:GetPlayers()
        for _, player in ipairs(players) do
            if not ctx.foxnameMM2Runtime.alive or ctx.isTerminated then
                break
            end
            if player ~= localPlayer and player ~= murderer and player.Parent and ctx.fn26(player) then
                if ctx.fn20(player.Name, nil, 1, true) == true then
                    anyFlung = true
                end
                task.wait(0.1)
            end
        end
        Hub.FlingAllRunning = false
        return anyFlung
    end

    Hub.CoinFarm.getSheriffFlingTarget = function()
        if type(Hub.RoleState.cache) ~= "table" or next(Hub.RoleState.cache) == nil then
            Hub.RoleState.Sync(false)
        end
        for _, player in ipairs(Players:GetPlayers()) do
            local v9 = Hub.RoleState.cache[player.Name]
                or Hub.RoleState.cache[tostring(player.UserId)]
                or Hub.RoleState.cache[player.UserId]
            if type(v9) == "table" and v9.Dead ~= true and v9.Role == "Sheriff" then
                return player
            end
        end

        local v9 = ctx.fn31()
        return v9 ~= localPlayer and v9 or nil
    end

    Hub.CoinFarm.flingSheriff = function(arg, arg2)
        if not arg2 or arg2 == localPlayer then
            return false
        end

        local function fn47()
            if
                not Hub.CoinFarm.enabled
                or not Hub.RoundState.active
                or not Hub.CoinFarm.IsLocalPlayerInRound()
                or (arg and Hub.CoinFarm.endRoundGeneration ~= arg)
            then
                return false
            end
            local character_ = arg2.Character
            if not character_ then
                return false
            end
            local humanoid = character_:FindFirstChildOfClass("Humanoid")
            local v9 = Hub.RoleState.cache[arg2.Name]
                or Hub.RoleState.cache[tostring(arg2.UserId)]
                or Hub.RoleState.cache[arg2.UserId]
            local flag7 = type(v9) == "table" and v9.Dead ~= true and v9.Role == "Sheriff"
            local backpack = arg2:FindFirstChildOfClass("Backpack")
            local hasGun = character_:FindFirstChild("Gun") ~= nil
                or (backpack ~= nil and backpack:FindFirstChild("Gun") ~= nil)
            return humanoid ~= nil
                and humanoid.Health > 0
                and character_:IsDescendantOf(workspace)
                and character_:FindFirstChild("HumanoidRootPart") ~= nil
                and (flag7 or hasGun)
        end

        if not fn47() then
            return false
        end
        return ctx.fn20(arg2.Name, fn47, 3) == true
    end

    task.spawn(function()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes") or ReplicatedStorage:WaitForChild("Remotes", 8)

        if remotes then
            remotes = remotes:FindFirstChild("Gameplay") or remotes:WaitForChild("Gameplay", 8)
        end

        local playerDataChanged = remotes
            and (remotes:FindFirstChild("PlayerDataChanged") or remotes:WaitForChild("PlayerDataChanged", 8))
        local modules = ReplicatedStorage:FindFirstChild("Modules")
        local currentRoundClient = modules
            and (modules:FindFirstChild("CurrentRoundClient") or modules:WaitForChild("CurrentRoundClient", 8))

        if Hub.RoleState.Sync(true) then
            Hub.RoundState.coinsReady = Hub.RoundState.active
            Hub.CoinFarm.OnPlayerDataChanged()
        elseif currentRoundClient then
            local result = safeRequire(currentRoundClient)
            local ok = type(result) == "table" and result.PlayerData or nil

            if type(ok) == "table" then
                Hub.RoleState.cache = ok
                Hub.RoundState.active = next(ok) ~= nil
                Hub.RoundState.coinsReady = Hub.RoundState.active
                Hub.CoinFarm.OnPlayerDataChanged()
            end
        end

        Hub.RoundState.initialized = true
        local v9 = nil
        local v10 = nil

        local function fn47()
            if Hub.MobileRoundTimerGui then
                Hub.MobileRoundTimerGui:Destroy()
                Hub.MobileRoundTimerGui = nil
            end
        end

        local function fn48()
            if Hub.MobileRoundTimerGui and Hub.MobileRoundTimerGui.Parent then
                return Hub.MobileRoundTimerGui:FindFirstChild("Timer")
            end
            local safeParent = ctx.getSafeGuiParent()
            local oldGui = safeParent and safeParent:FindFirstChild("FoxnameMobileRoundTimer")
            if oldGui then
                oldGui:Destroy()
            end
            local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
            if playerGui then
                local oldGui2 = playerGui:FindFirstChild("FoxnameMobileRoundTimer")
                if oldGui2 then
                    oldGui2:Destroy()
                end
            end
            if not playerGui then
                return nil
            end

            local screenGui = Instance.new("ScreenGui")
            screenGui.Name = "FoxnameMobileRoundTimer"
            screenGui.ResetOnSpawn = false
            screenGui.IgnoreGuiInset = false
            screenGui.DisplayOrder = 20
            screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
            local mainGUI = playerGui:FindFirstChild("MainGUI")
            mainGUI = mainGUI and mainGUI:FindFirstChild("Game")
            mainGUI = mainGUI and mainGUI:FindFirstChild("Timer")
            local clone

            if mainGUI and mainGUI:IsA("Frame") then
                clone = mainGUI:Clone()
            else
                clone = Instance.new("Frame")
                clone.BackgroundTransparency = 1
                clone.Size = UDim2.fromOffset(150, 75)
                local textLabel = Instance.new("TextLabel")
                textLabel.Name = "XPText"
                textLabel.BackgroundTransparency = 1
                textLabel.Position = UDim2.fromOffset(0, 15)
                textLabel.Size = UDim2.new(1, 0, 0, 40)
                textLabel.Font = Enum.Font.SourceSansBold
                textLabel.TextColor3 = Color3.new(1, 1, 1)
                textLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
                textLabel.TextStrokeTransparency = 0
                textLabel.TextSize = 48
                textLabel.Parent = clone
            end

            clone.Name = "Timer"
            clone.Position = UDim2.new(0.5, -75, 0, 0)
            clone.Size = UDim2.fromOffset(150, 75)
            clone.Visible = false
            clone.Parent = screenGui
            if
                not pcall(function()
                    screenGui.Parent = ctx.getSafeGuiParent()
                end) or not screenGui.Parent
            then
                screenGui.Parent = localPlayer:FindFirstChildOfClass("PlayerGui")
                    or localPlayer:WaitForChild("PlayerGui")
            end
            Hub.MobileRoundTimerGui = screenGui
            return clone
        end

        local function updateRoundTimer()
            local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
            if not playerGui then
                return
            end

            if not Hub.ShowRoundTimer then
                fn47()
                return
            end
            local v11 = fn48()
            local xpText = v11 and v11:FindFirstChild("XPText")
            if not v11 or not v11:IsA("GuiObject") then
                return
            end
            local mainGUI = playerGui:FindFirstChild("MainGUI")
            mainGUI = mainGUI and mainGUI:FindFirstChild("Game")
            mainGUI = mainGUI and mainGUI:FindFirstChild("Timer")
            mainGUI = mainGUI and mainGUI:FindFirstChild("XPText")
            local text = mainGUI and mainGUI:IsA("TextLabel") and mainGUI.Text or ""
            local roundTimerPart = workspace:FindFirstChild("RoundTimerPart")
            local n2 = roundTimerPart and tonumber(roundTimerPart:GetAttribute("Time")) or -1
            local visible = Hub.RoundState.active and (text ~= "" or n2 > 0)
            v11.Visible = visible

            if visible and xpText and xpText:IsA("TextLabel") then
                if text ~= "" then
                    xpText.Text = text
                else
                    local n3 = math.max(0, math.floor(n2))
                    local n4 = math.floor(n3 / 60)
                    xpText.Text = (n4 > 0 and tostring(n4) .. "m " or "") .. tostring(n3 - n4 * 60) .. "s"
                end
            end
        end

        Hub.UpdateRoundTimer = updateRoundTimer

        local function fn49()
            if v9 then
                v9:Disconnect()
                v9 = nil
            end

            if v10 then
                v10:Disconnect()
                v10 = nil
            end

            local roundTimerPart = workspace:FindFirstChild("RoundTimerPart")

            if roundTimerPart then
                v9 = trackConn(roundTimerPart:GetAttributeChangedSignal("Time"):Connect(function()
                    task.defer(updateRoundTimer)
                end))
            end

            local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
            playerGui = playerGui and playerGui:FindFirstChild("MainGUI")
            playerGui = playerGui and playerGui:FindFirstChild("Game")
            local timer = playerGui and playerGui:FindFirstChild("Timer")
            timer = timer and timer:FindFirstChild("XPText")

            if timer and timer:IsA("TextLabel") then
                v10 = trackConn(timer:GetPropertyChangedSignal("Text"):Connect(function()
                    task.defer(updateRoundTimer)
                end))
            end

            task.defer(updateRoundTimer)
        end

        fn49()

        trackConn(workspace.ChildAdded:Connect(function(child)
            if child.Name == "RoundTimerPart" then
                task.defer(fn49)
            end
        end))

        local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")

        if playerGui then
            trackConn(playerGui.DescendantAdded:Connect(function(descendant)
                if
                    descendant.Name == "XPText"
                    and descendant.Parent
                    and descendant.Parent.Name == "Timer"
                    and descendant:IsA("TextLabel")
                    and playerGui:FindFirstChild("MainGUI")
                    and descendant:IsDescendantOf(playerGui:FindFirstChild("MainGUI"))
                then
                    task.defer(fn49)
                end
            end))
        end

        if playerDataChanged and playerDataChanged:IsA("RemoteEvent") then
            trackConn(playerDataChanged.OnClientEvent:Connect(function(cache)
                if type(cache) ~= "table" then
                    return
                end
                Hub.RoleState.cache = cache
                local hasPlayers = next(cache) ~= nil
                if hasPlayers then
                    Hub.RoundState.active = true
                else
                    Hub.RoundState.active = false
                    Hub.RoundState.coinsReady = false
                end
                Hub.CoinFarm.OnPlayerDataChanged()
                Hub.CoinFarm.RefreshStats()

                if not hasPlayers then
                    Hub.CoinFarm.OnRoundEnded()
                    task.defer(updateRoundTimer)
                end
            end))
        end

        local roundStart = remotes and remotes:FindFirstChild("RoundStart")

        if roundStart and roundStart:IsA("RemoteEvent") then
            trackConn(roundStart.OnClientEvent:Connect(function(arg, cache)
                if type(cache) == "table" and next(cache) ~= nil then
                    Hub.RoleState.cache = cache
                else
                    Hub.RoleState.Sync(false)
                end

                Hub.RoundState.active = true
                Hub.RoundState.coinsReady = false
                Hub.RoundState.startedAt = os.clock()
                Hub.CoinFarm.OnRoundStarted()
                task.defer(updateRoundTimer)
            end))
        end

        local coinsStarted = remotes and remotes:FindFirstChild("CoinsStarted")

        if coinsStarted and coinsStarted:IsA("RemoteEvent") then
            trackConn(coinsStarted.OnClientEvent:Connect(function(arg)
                Hub.RoundState.coinsReady = Hub.RoundState.active
                    and type(arg) == "table"
                    and (arg.Coin ~= nil or arg.Candy ~= nil)
                Hub.CoinFarm.OnCoinsStarted(arg)
            end))
        end

        local coinCollected = remotes and remotes:FindFirstChild("CoinCollected")

        if coinCollected and coinCollected:IsA("RemoteEvent") then
            trackConn(coinCollected.OnClientEvent:Connect(function(arg, arg2, arg3)
                local currency = tostring(arg)
                if currency ~= "Coin" and currency ~= "Candy" then
                    return
                end
                local num = tonumber(arg2)
                local num2 = tonumber(arg3)

                if not (num and num2 and num > num2) then
                    local v11 = num2
                    num2 = num
                    num = v11
                end

                if not num2 then
                    num2 = (
                        Hub.CoinFarm.bagCurrentValue
                        or Hub.CoinFarm.lastBagCount
                        or Hub.CoinFarm.GetBagCount()
                        or 0
                    ) + 1
                end

                Hub.CoinFarm.MarkCurrentCollected()
                Hub.CoinFarm.ApplyBagCount(num2, num)
            end))
        end

        local function fn50()
            Hub.RoundState.active = false
            Hub.RoundState.coinsReady = false
            Hub.CoinFarm.OnRoundEnded()
            task.defer(updateRoundTimer)
        end

        local fn51 = nil

        fn51 = function(arg)
            if typeof(arg) == "Instance" then
                if arg:IsA("Model") or arg:IsA("Folder") then
                    return arg.Name, arg
                end
                return nil, nil
            end

            if type(arg) == "string" then
                local match = arg:match("^%s*(.-)%s*$")
                if match ~= "" then
                    return match, nil
                end
                return nil, nil
            end

            if type(arg) ~= "table" then
                return nil, nil
            end

            for _, v11 in ipairs({ "MapName", "mapName", "Name", "name", "Map", "map", "MapModel", "mapModel" }) do
                local v12, v13 = fn51(arg[v11])
                if v12 then
                    return v12, v13
                end
            end

            return nil, nil
        end

        local loadingMap = remotes and remotes:FindFirstChild("LoadingMap")

        if loadingMap and loadingMap:IsA("RemoteEvent") then
            trackConn(loadingMap.OnClientEvent:Connect(function(...)
                fn50()
                Hub.RoundState.currentMapName = nil
                Hub.RoundState.currentMapInstance = nil
                Hub.RoundState.mapReceivedAt = os.clock()
                local v11 = table.pack(...)

                for i = 1, v11.n do
                    local v12, v13 = fn51(v11[i])

                    if v12 then
                        Hub.RoundState.currentMapName = v12
                        Hub.RoundState.currentMapInstance = v13
                        break
                    end
                end
            end))
        end

        for _, v11 in ipairs({ "VictoryScreen", "GameOver", "RoundEndFade" }) do
            local v12 = remotes and remotes:FindFirstChild(v11)

            if v12 and v12:IsA("RemoteEvent") then
                trackConn(v12.OnClientEvent:Connect(fn50))
            end
        end
    end)

    ctx.fn32 = function(arg)
        local v9 = Hub.ESPTable[arg]
        if not v9 then
            return
        end
        ctx.fn15(v9.Line)

        if v9.BoxLines then
            for _, boxLine in pairs(v9.BoxLines) do
                boxLine:Remove()
            end
        end

        for _, v10 in pairs(v9) do
            if typeof(v10) == "Instance" then
                v10:Destroy()
            end
        end

        Hub.ESPTable[arg] = nil
    end

    local function fn47(arg, adornee)
        ctx.fn32(arg)
        local head = adornee:FindFirstChild("Head") or adornee:WaitForChild("Head", 5)
        local humanoidRootPart = adornee:FindFirstChild("HumanoidRootPart")
            or adornee:WaitForChild("HumanoidRootPart", 5)
        if not head or not humanoidRootPart then
            return
        end
        local highlight = Instance.new("Highlight")
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Adornee = adornee
        highlight.Enabled = false
        highlight.Parent = adornee
        local billboardGui = Instance.new("BillboardGui")
        billboardGui.Size = UDim2.fromOffset(220, 32)
        billboardGui.StudsOffset = Vector3.new(0, 2.75, 0)
        billboardGui.AlwaysOnTop = true
        billboardGui.Enabled = false
        billboardGui.Parent = head
        local textLabel = Instance.new("TextLabel", billboardGui)
        textLabel.Size = UDim2.fromScale(1, 1)
        textLabel.BackgroundTransparency = 1
        textLabel.TextScaled = false
        textLabel.TextSize = 14
        textLabel.Font = Enum.Font.GothamBold
        local uiGradient = Instance.new("UIGradient")
        uiGradient.Color = Hub.OwnerESPGradient
        uiGradient.Enabled = false
        uiGradient.Parent = textLabel
        local uiStroke = Instance.new("UIStroke", textLabel)
        uiStroke.Thickness = 1.25
        uiStroke.Color = Color3.new(0, 0, 0)
        local v9 = ctx.espCreateFrame(2)
        local v10, v11 = ctx.espEnsure360Arrow()

        Hub.ESPTable[arg] = {
            Highlight = highlight,
            Billboard = billboardGui,
            Text = textLabel,
            OwnerGradient = uiGradient,
            Line = v9,
            Arrow = v10,
            ArrowDistance = v11,
            BoxLines = {},
            HRP = humanoidRootPart,
            Head = head,
        }
    end

    local function fn48(arg)
        if arg == localPlayer then
            return
        end

        if arg.Character then
            fn47(arg, arg.Character)
        end

        if not Hub.ESPPlayerConnections[arg] then
            Hub.ESPPlayerConnections[arg] = arg.CharacterAdded:Connect(function(character_)
                fn47(arg, character_)
            end)
        end
    end

    ctx.fn33 = function(arg)
        local v9 = arg and Hub.GunESPTable[arg]
        if not Hub.DroppedGunNotify or not v9 or v9.Notified then
            return
        end
        v9.Notified = true
        local character_ = localPlayer.Character
        character_ = character_ and character_:FindFirstChild("HumanoidRootPart")
        character_ = character_ and math.floor((arg.Position - character_.Position).Magnitude + 0.5)

        ctx.WindUI:Notify({
            Title = "Dropped Gun",
            Content = character_ and "A dropped gun was detected " .. tostring(character_) .. " studs away."
                or "A dropped gun was detected.",
            Icon = "locate-fixed",
            Duration = 4,
        })
    end

    local function fn49(parent)
        if Hub.GunESPTable[parent] then
            return
        end
        local billboardGui = Instance.new("BillboardGui")
        billboardGui.Size = UDim2.fromOffset(120, 40)
        billboardGui.AlwaysOnTop = true
        billboardGui.StudsOffset = Vector3.new(0, 3, 0)
        billboardGui.Enabled = Hub.GunESP
        local textLabel = Instance.new("TextLabel", billboardGui)
        textLabel.Size = UDim2.fromScale(1, 1)
        textLabel.BackgroundTransparency = 1
        textLabel.Font = Enum.Font.GothamBold
        textLabel.TextSize = 32
        textLabel.Text = "GUN"
        textLabel.TextStrokeTransparency = 0.5
        textLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
        billboardGui.Parent = parent
        local v9 = ctx.espCreateFrame(2)
        v9.Visible = Hub.GunESP
        local v10, v11 = ctx.espEnsure360Arrow()

        Hub.GunESPTable[parent] = {
            Billboard = billboardGui,
            TextLabel = textLabel,
            Line = v9,
            Arrow = v10,
            ArrowDistance = v11,
            Notified = false,
            TouchedConnection = parent.Touched:Connect(function(hit)
                local model = hit and hit:FindFirstAncestorOfClass("Model")
                local playerFromCharacter = model and Players:GetPlayerFromCharacter(model)

                if playerFromCharacter then
                    fn44(playerFromCharacter)
                end
            end),
        }

        ctx.fn33(parent)
    end

    local color = Color3.fromRGB(255, 190, 35)

    local function fn50(arg)
        return arg and arg:IsA("BasePart") and (arg.Name == "Coin_Server" or arg.Name == "Candy_Server")
    end

    local function fn51(arg)
        local v9 = Hub.CoinESPTable[arg]

        if v9 then
            pcall(function()
                v9:Destroy()
            end)

            Hub.CoinESPTable[arg] = nil
        end
    end

    local function fn52(arg)
        local coinVisual = arg and arg:FindFirstChild("CoinVisual")
        if not coinVisual then
            return arg
        end

        if coinVisual:IsA("Model") then
            return coinVisual
        end
        local mainCoin = coinVisual:FindFirstChild("MainCoin", true)
        if
            mainCoin
            and mainCoin:IsA("BasePart")
            and mainCoin.Transparency < 0.99
            and mainCoin.LocalTransparencyModifier < 0.99
        then
            return mainCoin
        end

        for _, descendant in ipairs(coinVisual:GetDescendants()) do
            if
                descendant:IsA("BasePart")
                and descendant.Transparency < 0.99
                and descendant.LocalTransparencyModifier < 0.99
            then
                return descendant
            end
        end

        return coinVisual
    end

    local function fn53(parent)
        if not Hub.CoinESP or not fn50(parent) or Hub.CoinESPTable[parent] then
            return
        end
        local folder = Instance.new("Folder")
        folder.Name = "FoxnameCoinESP"
        folder.Parent = parent
        local highlight = Instance.new("Highlight")
        highlight.Name = "Highlight"
        highlight.Adornee = fn52(parent)
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.FillColor = color
        highlight.FillTransparency = 0.3
        highlight.OutlineColor = Color3.fromRGB(255, 226, 110)
        highlight.OutlineTransparency = 0
        highlight.Parent = folder
        Hub.CoinESPTable[parent] = folder

        task.defer(function()
            if Hub.CoinESP and parent.Parent and folder.Parent and highlight.Parent then
                highlight.Adornee = fn52(parent)
            end
        end)
    end

    local function disconnectCoinESPMap(arg)
        Hub.CoinESPGeneration = Hub.CoinESPGeneration + 1

        if Hub.CoinESPAddedConnection then
            Hub.CoinESPAddedConnection:Disconnect()
            Hub.CoinESPAddedConnection = nil
        end

        if Hub.CoinESPRemovingConnection then
            Hub.CoinESPRemovingConnection:Disconnect()
            Hub.CoinESPRemovingConnection = nil
        end

        Hub.CoinESPMap = nil
        Hub.CoinESPContainer = nil

        if arg then
            for k in pairs(Hub.CoinESPTable) do
                fn51(k)
            end
        end
    end

    Hub.DisconnectCoinESPMap = disconnectCoinESPMap

    local function fn54(arg)
        if not arg or not arg.Parent then
            return nil
        end
        local coinContainer = arg:FindFirstChild("CoinContainer")
            or arg:FindFirstChild("CandyContainer")
            or arg:FindFirstChild("CoinContainer", true)
            or arg:FindFirstChild("CandyContainer", true)
        if coinContainer and (coinContainer:IsA("Model") or coinContainer:IsA("Folder")) then
            return coinContainer
        end
        return nil
    end

    local function refreshCoinESP()
        disconnectCoinESPMap(true)
        if not Hub.CoinESP then
            return false
        end
        local coinESPGeneration = Hub.CoinESPGeneration
        local v9 = Hub.CoinFarm.ResolveMap()
        if not v9 then
            return false
        end
        local v10 = fn54(v9)
        local v11 = v10 or v9
        Hub.CoinESPMap = v9
        Hub.CoinESPContainer = v10
        local descendants = v11:GetDescendants()

        for i, descendant in ipairs(descendants) do
            if not Hub.CoinESP or Hub.CoinESPMap ~= v9 or Hub.CoinESPGeneration ~= coinESPGeneration then
                return false
            end

            if fn50(descendant) then
                fn53(descendant)
            end

            if i % 100 == 0 then
                RunService.Heartbeat:Wait()
            end
        end

        if not Hub.CoinESP or not v11.Parent or Hub.CoinESPGeneration ~= coinESPGeneration then
            return false
        end

        Hub.CoinESPAddedConnection = v11.DescendantAdded:Connect(function(descendant)
            if Hub.CoinESP and fn50(descendant) then
                fn53(descendant)
            end
        end)

        Hub.CoinESPRemovingConnection = v11.DescendantRemoving:Connect(function(descendant)
            if Hub.CoinESPTable[descendant] then
                fn51(descendant)
            end
        end)

        return true
    end

    Hub.RefreshCoinESP = refreshCoinESP

    local function fn55()
        task.spawn(function()
            for i = 1, 40 do
                if not Hub.CoinESP then
                    return
                end

                if refreshCoinESP() then
                    return
                end
                task.wait(0.2)
            end
        end)
    end

    ctx.fn34 = function(arg)
        Hub.CoinESP = arg and true or false
        if not Hub.CoinESP then
            disconnectCoinESPMap(true)
            return
        end
        fn55()
    end

    local function fn56(arg, arg2)
        local flag7 = not arg2
        if flag7 and not Hub.AutoGunTouchEnabled then
            return
        end

        if flag7 and Hub.CoinFarm.enabled and Hub.CoinFarm.GetCachedRole(localPlayer) == "Murderer" then
            return
        end

        if Hub.AutoGunTouchPending[arg] then
            return
        end
        Hub.AutoGunTouchPending[arg] = true

        task.spawn(function()
            if not arg or not arg.Parent then
                Hub.AutoGunTouchPending[arg] = nil
                return
            end
            local character_ = localPlayer.Character
            local humanoidRootPart

            if character_ then
                humanoidRootPart = character_:FindFirstChild("HumanoidRootPart") or character_:FindFirstChild("Torso")
            else
                humanoidRootPart = character_
            end

            local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")

            if humanoidRootPart and typeof(firetouchinterest) == "function" then
                for i = 1, 4 do
                    if not (not arg or not arg.Parent) then
                        pcall(function()
                            firetouchinterest(humanoidRootPart, arg, 0)
                            firetouchinterest(humanoidRootPart, arg, 1)
                        end)

                        continue
                    end

                    break
                end
            end

            local touchTransmitter = arg:FindFirstChildOfClass("TouchTransmitter")
                or arg:FindFirstChild("TouchInterest")

            if touchTransmitter and typeof(firetouchtransmitter) == "function" then
                pcall(function()
                    firetouchtransmitter(touchTransmitter)
                end)
            end

            task.spawn(function()
                local backpack = localPlayer:FindFirstChildOfClass("Backpack")

                for i = 1, 10 do
                    local gun = backpack and backpack:FindFirstChild("Gun")

                    if gun and gun:IsA("Tool") and humanoid and humanoid.Health > 0 then
                        pcall(function()
                            humanoid:EquipTool(gun)
                        end)

                        break
                    else
                        task.wait(0.03)
                    end
                end
            end)

            task.wait(0.1)
            Hub.AutoGunTouchPending[arg] = nil
        end)
    end

    Hub.TakeDroppedGunOnce = function(allowTeleport)
        local humanoidRootPart = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
        local huge = math.huge
        local v9 = nil

        for k in pairs(Hub.GunESPTable) do
            if ctx.fn24(k) and k.Parent then
                local magnitude = humanoidRootPart and (k.Position - humanoidRootPart.Position).Magnitude or 0

                if magnitude < huge then
                    huge = magnitude
                    v9 = k
                end
            end
        end

        if not v9 then
            local gunDrop = workspace:FindFirstChild("GunDrop")

            if ctx.fn24(gunDrop) then
                v9 = gunDrop
            end
        end

        if not v9 then
            ctx.WindUI:Notify({ Title = "Get Gun", Content = "No dropped gun was found.", Icon = "x", Duration = 2 })
            return false
        end
        fn56(v9, true)
        local hasFireTouch = typeof(firetouchinterest) == "function" or typeof(firetouchtransmitter) == "function"
        if
            (allowTeleport or not hasFireTouch)
            and humanoidRootPart
            and humanoidRootPart.Parent
            and v9.Parent
            and not Hub.CoinFarm.FindLocalGun()
        then
            local prevCF = humanoidRootPart.CFrame
            local waitEnd = os.clock() + 0.18
            while os.clock() < waitEnd and v9.Parent and humanoidRootPart.Parent and not Hub.CoinFarm.FindLocalGun() do
                humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
                humanoidRootPart.CFrame = v9.CFrame + Vector3.new(0, 1.2, 0)
                RunService.Heartbeat:Wait()
            end
            if humanoidRootPart.Parent then
                humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
                humanoidRootPart.CFrame = prevCF
            end
        end
        return true
    end

    Hub.SetAutoGunTouchSource = function(arg, arg2)
        if arg ~= "misc" then
            return false
        end
        local autoGunTouchEnabled = Hub.AutoGunTouchEnabled
        Hub.AutoGunTouchSources[arg] = arg2 and true or false
        Hub.AutoGunTouchEnabled = Hub.AutoGunTouchSources.misc

        if Hub.AutoGunTouchEnabled and not autoGunTouchEnabled then
            task.spawn(function()
                local descendants = workspace:GetDescendants()

                for i, descendant in ipairs(descendants) do
                    if Hub.AutoGunTouchEnabled then
                        if ctx.fn24(descendant) then
                            fn56(descendant)
                        end

                        if i % 250 == 0 then
                            RunService.Heartbeat:Wait()
                        end

                        continue
                    end

                    break
                end
            end)
        end

        return Hub.AutoGunTouchEnabled
    end

    trackConn(workspace.DescendantAdded:Connect(function(descendant)
        if ctx.fn24(descendant) then
            fn49(descendant)
            fn56(descendant)
        end
    end))

    trackConn(workspace.DescendantRemoving:Connect(function(descendant)
        Hub.AutoGunTouchPending[descendant] = nil

        if Hub.GunESPTable[descendant] then
            local v9 = Hub.GunESPTable[descendant]

            if v9.TouchedConnection then
                v9.TouchedConnection:Disconnect()
            end

            ctx.fn15(v9.Line)

            if v9.Arrow then
                v9.Arrow:Destroy()
            end

            if v9.ArrowDistance then
                v9.ArrowDistance:Destroy()
            end

            v9.Billboard:Destroy()
            Hub.GunESPTable[descendant] = nil
        end
    end))

    task.spawn(function()
        local descendants = workspace:GetDescendants()

        for i, descendant in ipairs(descendants) do
            if ctx.fn24(descendant) then
                fn49(descendant)
                fn56(descendant)
            end

            if i % 250 == 0 then
                RunService.Heartbeat:Wait()
            end
        end
    end)

    for _, player in ipairs(Players:GetPlayers()) do
        fn48(player)
        ctx.fn8(player)
    end

    trackConn(Players.PlayerAdded:Connect(function(player)
        fn48(player)
        ctx.fn8(player)
    end))
end
