return function(ctx)
    local GuiService = ctx.GuiService
    local HttpService = ctx.HttpService
    local Hub = ctx.Hub
    local Players = ctx.Players
    local TeleportService = ctx.TeleportService
    local UserInputService = ctx.UserInputService
    local localPlayer = ctx.localPlayer
    local resolveHttpRequest = ctx.resolveHttpRequest
    local trackConn = ctx.trackConn
    trackConn(Players.PlayerRemoving:Connect(function(player)
        local v9 = Hub.ESPPlayerConnections[player]

        if v9 then
            v9:Disconnect()
            Hub.ESPPlayerConnections[player] = nil
        end

        ctx.fn32(player)
    end))

    Hub.ReexecuteScriptUrl = "https://raw.githubusercontent.com/FoxnameTeam/OSS/main/Murder-Mystery-2/main.luau"
    Hub.AdminReexecuteScriptUrl = Hub.ReexecuteScriptUrl
    Hub.CoinFarmKickRecoveryStarted = false
    Hub.SuppressCoinFarmKickRecovery = false

    do
        local function fn35()
            local flag7 = Hub.CoinFarm.sessionStartedAt > 0

            if flag7 then
                local sessionStartedAt = Hub.CoinFarm.sessionStartedAt
                flag7 = math.max(0, os.clock() - sessionStartedAt)
            end

            flag7 = flag7 or 0
            local eventBox = Hub.EventBox

            local ok, result = pcall(HttpService.JSONEncode, HttpService, {
                version = 2,
                savedAt = os.time(),
                enabled = Hub.CoinFarm.enabled == true,
                total = math.max(0, math.floor(tonumber(Hub.CoinFarm.totalCollected) or 0)),
                totalXP = math.max(0, math.floor(tonumber(Hub.CoinFarm.totalEarnedXP) or 0)),
                sessionElapsed = flag7,
                serverHopCount = math.max(0, math.floor(tonumber(Hub.CoinFarm.serverHopCount) or 0)),
                serverHopTimerEnabled = Hub.CoinFarm.serverHopTimerEnabled == true,
                serverHopTimerMinutes = math.clamp(
                    math.floor(tonumber(Hub.CoinFarm.serverHopTimerMinutes) or 15),
                    10,
                    30
                ),
                mode = Hub.CoinFarm.lobbyFarmEnabled and "Lobby" or Hub.CoinFarm.mode,
                position = Hub.CoinFarm.position,
                movementMode = Hub.CoinFarm.movementMode or "Stop and Go",
                targetingMethod = Hub.CoinFarm.targetingMethod or "Advanced method",
                autoExecute = Hub.AutoExecuteOnTeleport ~= false,
                autoSaveConfig = Hub.AutoSaveConfig == true,
                speed = math.clamp(math.floor(tonumber(Hub.CoinFarm.speed) or 28), 10, 60),
                lobbyFarm = Hub.CoinFarm.lobbyFarmEnabled == true,
                xpFarm = Hub.CoinFarm.xpFarmEnabled == true,
                endRound = Hub.CoinFarm.endRoundEnabled == true,
                endRoundMode = Hub.CoinFarm.endRoundMode or "Normal (shooting)",
                serverHopLowPlayers = Hub.CoinFarm.serverHopLowPlayers == true,
                serverHopThreshold = math.clamp(math.floor(tonumber(Hub.CoinFarm.serverHopPlayerThreshold) or 4), 1, 6),
                antiBot = Hub.CoinFarm.antiBotEnabled == true,
                autoPrestige = Hub.AutoPrestige.enabled == true,
                autoClaimRewards = Hub.AutoClaimReward.enabled == true,
                blackScreen = Hub.CoinFarm.blackScreenEnabled == true,
                disable3D = Hub.CoinFarm.disable3DRendering == true,
                eventBox = type(eventBox) == "table" and eventBox.selectedBox or nil,
                eventCurrency = type(eventBox) == "table" and eventBox.selectedCurrency or nil,
                autoBuyBoxes = type(eventBox) == "table" and eventBox.autoBuy == true or false,
            })

            if ok and type(result) == "string" then
                pcall(function()
                    if
                        type(isfolder) == "function"
                        and type(makefolder) == "function"
                        and not isfolder("Foxname_MM2")
                    then
                        makefolder("Foxname_MM2")
                    end

                    if type(writefile) == "function" then
                        writefile("Foxname_MM2/coin_farm_resume.json", result)
                    end
                end)
            end

            if Hub.AutoExecuteOnTeleport == false then
                return false, "auto-execute on teleport disabled"
            end

            local queueOnTeleport = type(queue_on_teleport) == "function" and queue_on_teleport
                or type(queueonteleport) == "function" and queueonteleport
                or nil
            if type(queueOnTeleport) ~= "function" then
                return false, "queue_on_teleport unavailable"
            end
            local str = tostring(Hub.AdminReexecuteScriptUrl or "")
            if str == "" then
                return false, "re-execute URL unavailable"
            end

            if not ok or type(result) ~= "string" then
                return false, "resume state could not be encoded"
            end
            local str2 = string.format(
                "if not game:IsLoaded() then game.Loaded:Wait() end;%sloadstring(game:HttpGet(%q))()",
                string.format(
                    "local e=(getgenv and getgenv()) or _G;e.__FoxnameCoinFarmResume=game:GetService('HttpService'):JSONDecode(%q);",
                    result
                ),
                str
            )
            local ok2, result2 = pcall(queueOnTeleport, str2)
            return ok2, ok2 and nil or tostring(result2)
        end

        Hub.CoinFarm.FetchServerCandidates = function(arg, arg2, arg3, minPlayers)
            local tbl7 = {}
            local n2 = math.clamp(math.floor(tonumber(arg3) or 2), 1, 3)
            local minCount = math.max(0, math.floor(tonumber(minPlayers) or 0))
            arg2 = type(arg2) == "table" and arg2 or {}
            local nextPageCursor = nil

            for i = 1, n2 do
                local str = string.format(
                    "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Desc&excludeFullGames=true&limit=100%s",
                    tonumber(arg) or game.PlaceId,
                    nextPageCursor and "&cursor=" .. HttpService:UrlEncode(nextPageCursor) or ""
                )
                local request_ = type(resolveHttpRequest) == "function" and resolveHttpRequest()
                    or (type(request) == "function" and request)
                    or (type(http_request) == "function" and http_request)
                    or nil
                local body = nil

                if type(request_) == "function" then
                    local ok, result =
                        pcall(request_, { Url = str, Method = "GET", Headers = { Accept = "application/json" } })
                    ok = ok and type(result) == "table"
                    body = nil

                    if ok then
                        local num = tonumber(result.StatusCode or result.Status)
                        local flag7 = not num or num >= 200 and num < 300
                        body = nil

                        if flag7 then
                            body = result.Body or result.body
                        end
                    end
                end

                if type(body) ~= "string" or body == "" then
                    local ok, result = pcall(game.HttpGet, game, str)

                    if ok and type(result) == "string" then
                        body = result
                    end
                end

                local ok, result = pcall(HttpService.JSONDecode, HttpService, body or "")

                if not (not ok or type(result) ~= "table" or type(result.data) ~= "table") then
                    for _, v9 in ipairs(result.data) do
                        local flag7 = type(v9) == "table"

                        if flag7 then
                            flag7 = tostring(v9.id or "")
                        end

                        flag7 = flag7 or ""
                        local n3 = tonumber(type(v9) == "table" and v9.playing) or 0
                        local n4 = tonumber(type(v9) == "table" and v9.maxPlayers) or 0

                        if
                            flag7 ~= ""
                            and flag7 ~= tostring(game.JobId)
                            and not arg2[flag7]
                            and n4 > n3
                            and n3 >= minCount
                        then
                            table.insert(
                                tbl7,
                                { id = flag7, playing = n3, safe = n4 - n3 >= 2, randomOrder = math.random() }
                            )
                        end
                    end

                    nextPageCursor = type(result.nextPageCursor) == "string"
                            and result.nextPageCursor ~= ""
                            and result.nextPageCursor
                        or nil
                    if nextPageCursor then
                        continue
                    end
                end

                break
            end

            table.sort(tbl7, function(arg4, arg5)
                if arg4.safe ~= arg5.safe then
                    return arg4.safe
                end
                return arg4.randomOrder < arg5.randomOrder
            end)

            return tbl7
        end

        Hub.CoinFarm.TryServerTeleport = function(arg, arg2, arg3)
            local done = false
            local succeeded = false
            local startedConfirmScheduled = false
            local bindableEvent = Instance.new("BindableEvent")

            local function finish(ok)
                if done then
                    return
                end
                done = true
                succeeded = ok == true
                bindableEvent:Fire()
            end

            local conns = {
                localPlayer.OnTeleport:Connect(function(state)
                    if state == Enum.TeleportState.InProgress then
                        finish(true)
                    elseif state == Enum.TeleportState.Started or state == Enum.TeleportState.WaitingForServer then
                        if not startedConfirmScheduled then
                            startedConfirmScheduled = true
                            task.delay(2.5, function()
                                finish(true)
                            end)
                        end
                    elseif state == Enum.TeleportState.Failed then
                        finish(false)
                    end
                end),
                TeleportService.TeleportInitFailed:Connect(function(player)
                    if player == localPlayer then
                        finish(false)
                    end
                end),
            }

            task.delay(math.max(4, tonumber(arg3) or 8), function()
                finish(false)
            end)

            if
                not pcall(function()
                    if type(arg2) == "string" and arg2 ~= "" then
                        TeleportService:TeleportToPlaceInstance(arg, arg2, localPlayer)
                    else
                        TeleportService:Teleport(arg, localPlayer)
                    end
                end)
            then
                finish(false)
            end

            if not done then
                bindableEvent.Event:Wait()
            end

            for _, conn in ipairs(conns) do
                if conn.Connected then
                    conn:Disconnect()
                end
            end

            bindableEvent:Destroy()
            return succeeded
        end

        Hub.CoinFarm.StartLowPlayerServerHop = function()
            if Hub.CoinFarm.serverHopRunning or not Hub.CoinFarm.serverHopLowPlayers then
                return false
            end
            local threshold = math.clamp(math.floor(tonumber(Hub.CoinFarm.serverHopPlayerThreshold) or 4), 1, 6)
            if #Players:GetPlayers() > threshold then
                return false
            end
            Hub.CoinFarm.serverHopRunning = true
            Hub.CoinFarm.serverHopTimerStartedAt = os.clock()
            Hub.CoinFarm.SetPhase("Server hopping")
            Hub.CoinFarm.ReportServerHop("Low player server")

            task.spawn(function()
                fn35()
                Hub.CoinFarm.failedServerJobIds = Hub.CoinFarm.failedServerJobIds or {}
                local failedServerJobIds = Hub.CoinFarm.failedServerJobIds
                local candidates =
                    Hub.CoinFarm.FetchServerCandidates(game.PlaceId, failedServerJobIds, 2, threshold + 1)
                if #candidates == 0 and next(failedServerJobIds) ~= nil then
                    table.clear(failedServerJobIds)
                    candidates = Hub.CoinFarm.FetchServerCandidates(game.PlaceId, failedServerJobIds, 2, threshold + 1)
                end

                for i = 1, math.min(#candidates, 8) do
                    if not Hub.CoinFarm.serverHopLowPlayers then
                        Hub.CoinFarm.serverHopRunning = false
                        return
                    end
                    local id = candidates[i].id
                    failedServerJobIds[id] = true

                    if Hub.CoinFarm.TryServerTeleport(game.PlaceId, id, 7) then
                        local jobId = game.JobId

                        task.delay(15, function()
                            if game.JobId == jobId then
                                Hub.CoinFarm.serverHopRunning = false
                            end
                        end)

                        return
                    end

                    task.wait(1.5)
                end

                if Hub.CoinFarm.serverHopLowPlayers then
                    if Hub.CoinFarm.TryServerTeleport(game.PlaceId, nil, 8) then
                        local jobId = game.JobId

                        task.delay(15, function()
                            if game.JobId == jobId then
                                Hub.CoinFarm.serverHopRunning = false
                            end
                        end)

                        return
                    end
                end

                Hub.CoinFarm.serverHopRunning = false
            end)

            return true
        end

        Hub.CoinFarm.CountLikelyBotPlayers = function()
            Hub.CoinFarm.antiBotSamples = Hub.CoinFarm.antiBotSamples or {}
            local antiBotSamples = Hub.CoinFarm.antiBotSamples
            local now = os.clock()
            local roundActive = Hub.RoundState.active == true
            local antiBotLastCount = 0

            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= localPlayer then
                    local sample = antiBotSamples[player]
                    if type(sample) ~= "table" then
                        sample = { score = 0, observations = 0, lastPosition = nil, lastAt = now }
                        antiBotSamples[player] = sample
                    end

                    local character = player.Character
                    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                    local hrp = character and character:FindFirstChild("HumanoidRootPart")

                    if roundActive and hrp and humanoid and humanoid.Health > 0 then
                        local dt = math.max(0.05, now - (sample.lastAt or now))
                        local pos = hrp.Position
                        local delta = sample.lastPosition and (pos - sample.lastPosition).Magnitude or 0
                        local speed = delta / dt
                        local vel = hrp.AssemblyLinearVelocity and hrp.AssemblyLinearVelocity.Magnitude or 0
                        local nearestCoinDist = math.huge
                        local underCoin = false

                        for coin in pairs(Hub.CoinFarm.coins) do
                            if Hub.CoinFarm.IsCoinAvailable(coin) then
                                local dist = (pos - coin.Position).Magnitude
                                if dist < nearestCoinDist then
                                    underCoin = pos.Y < coin.Position.Y - 3
                                    nearestCoinDist = dist
                                end
                            end
                        end

                        if sample.lastPosition and dt <= 4 then
                            sample.observations += 1
                            local cframeMove = delta >= 6 and vel < 2.5
                            local fastMove = delta >= 12 and speed >= 24
                            local coinSnipe = nearestCoinDist <= 10
                                and (underCoin or speed >= 12 or humanoid.FloorMaterial == Enum.Material.Air)

                            if cframeMove or fastMove or coinSnipe then
                                sample.score = math.min(12, sample.score + 2)
                            elseif delta >= 1 then
                                sample.score = math.max(0, sample.score - 0.25)
                            end
                        end

                        sample.lastPosition = pos
                        sample.lastAt = now
                    else
                        sample.lastPosition = nil
                        sample.lastAt = now
                    end

                    if sample.observations >= 2 and sample.score >= 4 then
                        antiBotLastCount += 1
                    end
                end
            end

            for player in pairs(antiBotSamples) do
                if player.Parent ~= Players then
                    antiBotSamples[player] = nil
                end
            end

            Hub.CoinFarm.antiBotLastCount = antiBotLastCount
            return antiBotLastCount
        end

        Hub.CoinFarm.StartAntiBotServerHop = function()
            if
                Hub.CoinFarm.serverHopRunning
                or not Hub.CoinFarm.enabled
                or not Hub.CoinFarm.antiBotEnabled
                or Hub.CoinFarm.CountLikelyBotPlayers() < 3
            then
                return false
            end
            Hub.CoinFarm.serverHopRunning = true
            Hub.CoinFarm.serverHopTimerStartedAt = os.clock()
            Hub.CoinFarm.SetPhase("Anti Bot: Server hopping")
            Hub.CoinFarm.ReportServerHop("Bot server detected")

            task.spawn(function()
                fn35()
                local tbl7 = {}
                local v9 = Hub.CoinFarm.FetchServerCandidates(game.PlaceId, tbl7, 3)

                for i = 1, math.min(#v9, 12) do
                    if not Hub.CoinFarm.enabled or not Hub.CoinFarm.antiBotEnabled then
                        Hub.CoinFarm.serverHopRunning = false
                        return
                    end
                    local id = v9[i].id
                    tbl7[id] = true

                    if Hub.CoinFarm.TryServerTeleport(game.PlaceId, id, 7) then
                        task.delay(15, function()
                            if ctx.foxnameMM2Runtime.alive and Hub.CoinFarm.enabled then
                                Hub.CoinFarm.serverHopRunning = false
                            end
                        end)

                        return
                    end

                    task.wait(1.5)
                end

                if Hub.CoinFarm.enabled and Hub.CoinFarm.antiBotEnabled then
                    if Hub.CoinFarm.TryServerTeleport(game.PlaceId, nil, 8) then
                        task.delay(15, function()
                            if ctx.foxnameMM2Runtime.alive and Hub.CoinFarm.enabled then
                                Hub.CoinFarm.serverHopRunning = false
                            end
                        end)

                        return
                    end
                end

                Hub.CoinFarm.serverHopRunning = false
            end)

            return true
        end

        Hub.CoinFarm.StartTimerServerHop = function(arg, arg2)
            if Hub.CoinFarm.serverHopRunning or not Hub.CoinFarm.enabled or not Hub.CoinFarm.serverHopTimerEnabled then
                return false
            end
            Hub.CoinFarm.serverHopRunning = true
            Hub.CoinFarm.serverHopTimerStartedAt = os.clock()
            Hub.CoinFarm.SetPhase(arg2 or "Timer: Server hopping")
            Hub.CoinFarm.ReportServerHop(arg or "Server hop timer")

            task.spawn(function()
                fn35()
                local tbl7 = {}
                local v9 = Hub.CoinFarm.FetchServerCandidates(game.PlaceId, tbl7, 3)

                for i = 1, math.min(#v9, 12) do
                    if not Hub.CoinFarm.enabled then
                        Hub.CoinFarm.serverHopRunning = false
                        return
                    end
                    local id = v9[i].id
                    tbl7[id] = true

                    if Hub.CoinFarm.TryServerTeleport(game.PlaceId, id, 7) then
                        task.delay(15, function()
                            if ctx.foxnameMM2Runtime.alive and Hub.CoinFarm.enabled then
                                Hub.CoinFarm.serverHopRunning = false
                                Hub.CoinFarm.serverHopTimerStartedAt = os.clock()
                            end
                        end)

                        return
                    end

                    task.wait(1.5)
                end

                if Hub.CoinFarm.enabled and Hub.CoinFarm.TryServerTeleport(game.PlaceId, nil, 8) then
                    task.delay(15, function()
                        if ctx.foxnameMM2Runtime.alive and Hub.CoinFarm.enabled then
                            Hub.CoinFarm.serverHopRunning = false
                            Hub.CoinFarm.serverHopTimerStartedAt = os.clock()
                        end
                    end)

                    return
                end

                Hub.CoinFarm.serverHopRunning = false
                Hub.CoinFarm.serverHopTimerStartedAt = os.clock()
            end)

            return true
        end

        task.spawn(function()
            while ctx.foxnameMM2Runtime.alive and not ctx.isTerminated do
                if Hub.CoinFarm.enabled and Hub.CoinFarm.antiBotEnabled and not Hub.CoinFarm.serverHopRunning then
                    pcall(Hub.CoinFarm.StartAntiBotServerHop)
                end
                if Hub.CoinFarm.serverHopLowPlayers and not Hub.CoinFarm.serverHopRunning then
                    pcall(Hub.CoinFarm.StartLowPlayerServerHop)
                end

                task.wait(1)
            end
        end)

        task.spawn(function()
            while ctx.foxnameMM2Runtime.alive and not ctx.isTerminated do
                if
                    Hub.CoinFarm.enabled
                    and Hub.CoinFarm.serverHopTimerEnabled
                    and not Hub.CoinFarm.serverHopRunning
                then
                    if Hub.CoinFarm.serverHopTimerStartedAt <= 0 then
                        Hub.CoinFarm.serverHopTimerStartedAt = os.clock()
                    end

                    local n2 = tonumber(Hub.CoinFarm.serverHopTimerMinutes) or 15
                    local serverHopTimerStartedAt = Hub.CoinFarm.serverHopTimerStartedAt

                    if math.clamp(n2, 10, 30) * 60 <= os.clock() - serverHopTimerStartedAt then
                        pcall(Hub.CoinFarm.StartTimerServerHop)
                    end
                end

                task.wait(1)
            end
        end)

        task.spawn(function()
            while ctx.foxnameMM2Runtime.alive and not ctx.isTerminated and not Hub.CoinFarm.resumedFromServerHop do
                task.wait(0.5)
            end

            if
                not ctx.foxnameMM2Runtime.alive
                or UserInputService.TouchEnabled
                or not UserInputService.KeyboardEnabled
            then
                return
            end
            task.wait(8)
            local CoreGui = nil

            pcall(function()
                CoreGui = game:GetService("CoreGui")
            end)

            local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")

            local function fn36(arg, arg2)
                while arg and arg ~= arg2 do
                    if arg:IsA("GuiObject") and not arg.Visible then
                        return false
                    end

                    if arg:IsA("LayerCollector") and not arg.Enabled then
                        return false
                    end
                    arg = arg.Parent
                end

                return arg == arg2
            end

            local function fn37()
                playerGui = localPlayer:FindFirstChildOfClass("PlayerGui") or playerGui
                local joinPhone = playerGui and playerGui:FindFirstChild("JoinPhone")
                if joinPhone and fn36(joinPhone, playerGui) then
                    return true
                end
                local okTouch, touchGui = pcall(function()
                    return CoreGui and CoreGui:FindFirstChild("TouchGui", true)
                end)
                if not okTouch or not touchGui or not fn36(touchGui, CoreGui) then
                    return false
                end
                local touchControlFrame = touchGui:FindFirstChild("TouchControlFrame", true)
                if touchControlFrame and fn36(touchControlFrame, CoreGui) then
                    return true
                end

                for _, descendant in ipairs(touchGui:GetDescendants()) do
                    if descendant:IsA("GuiButton") and fn36(descendant, CoreGui) then
                        return true
                    end
                end

                return false
            end

            local n2 = os.clock() + 40
            local n3 = 0

            while ctx.foxnameMM2Runtime.alive and not ctx.isTerminated and Hub.CoinFarm.enabled and os.clock() < n2 do
                if fn37() then
                    n3 += 1
                    if n3 >= 4 then
                        Hub.CoinFarm.StartTimerServerHop(
                            "Incorrect mobile controls detected",
                            "Device UI mismatch: Server hopping"
                        )
                        return
                    end
                else
                    n3 = 0
                end

                task.wait(0.75)
            end
        end)

        local function isInvalidPositionMessage(msg)
            local lower = string.lower(tostring(msg or ""))
            return lower:find("invalid position", 1, true) ~= nil
                or lower:find("error code: 267", 1, true) ~= nil
                or lower:find("error code 267", 1, true) ~= nil
        end

        local function readKickErrorText(coreGui)
            local parts = {}
            pcall(function()
                if GuiService and type(GuiService.GetErrorMessage) == "function" then
                    local m = tostring(GuiService:GetErrorMessage() or "")
                    if m:match("%S") then
                        table.insert(parts, m)
                    end
                end
                if GuiService and type(GuiService.GetErrorCode) == "function" then
                    local code = GuiService:GetErrorCode()
                    if code == Enum.ConnectionError.DisconnectLuaKick then
                        table.insert(parts, "error code: 267")
                    end
                end
            end)
            if coreGui then
                pcall(function()
                    local promptGui = coreGui:FindFirstChild("RobloxPromptGui")
                    local overlay = promptGui and promptGui:FindFirstChild("promptOverlay")
                    local errorPrompt = overlay and overlay:FindFirstChild("ErrorPrompt")
                    if errorPrompt and errorPrompt.Visible ~= false then
                        for _, desc in ipairs(errorPrompt:GetDescendants()) do
                            if desc:IsA("TextLabel") and type(desc.Text) == "string" and desc.Text:match("%S") then
                                table.insert(parts, desc.Text)
                            end
                        end
                    end
                end)
            end
            return table.concat(parts, " | ")
        end

        local fn36 = nil

        fn36 = function(arg)
            local forceKickReconnect = arg == true
            if Hub.CoinFarmKickRecoveryStarted or Hub.SuppressCoinFarmKickRecovery then
                return
            end
            if not Hub.CoinFarm.enabled and not forceKickReconnect then
                return
            end

            if Hub.CoinFarm.serverHopRunning and not forceKickReconnect then
                return
            end
            Hub.CoinFarm.serverHopRunning = false
            Hub.CoinFarm.serverHopTimerStartedAt = os.clock()
            Hub.CoinFarmKickRecoveryStarted = true
            Hub.CoinFarm.SetPhase("Disconnected: Server hopping")
            Hub.CoinFarm.ReportServerHop("Invalid Position kick")
            local v9, v10 = fn35()

            if not v9 then
                warn("[Foxname] Coin Farm re-execute queue failed: " .. tostring(v10))
            end

            local placeId = game.PlaceId

            task.spawn(function()
                local tbl7 = {}
                local tbl8 = {}
                local n2 = 1

                for i = 1, 30 do
                    if Hub.SuppressCoinFarmKickRecovery or (not Hub.CoinFarm.enabled and not forceKickReconnect) then
                        break
                    end

                    pcall(function()
                        if GuiService and type(GuiService.ClearError) == "function" then
                            GuiService:ClearError()
                        end
                    end)

                    local v11 = nil
                    if i % 2 == 1 then
                        if n2 > math.min(#tbl8, 12) then
                            n2 = 1
                            tbl8 = Hub.CoinFarm.FetchServerCandidates(placeId, tbl7, 2)
                        end

                        if tbl8[n2] then
                            local id = tbl8[n2].id
                            n2 += 1
                            tbl7[id] = true
                            v11 = id
                        end
                    end

                    if Hub.CoinFarm.TryServerTeleport(placeId, v11, 8) then
                        task.delay(8, function()
                            if Hub.CoinFarm.enabled or forceKickReconnect then
                                Hub.CoinFarmKickRecoveryStarted = false
                                task.defer(fn36, forceKickReconnect)
                            end
                        end)

                        return
                    end

                    task.wait(i < 4 and 2 or i < 10 and 5 or 10)
                end

                Hub.CoinFarmKickRecoveryStarted = false
            end)
        end

        if GuiService and GuiService.ErrorMessageChanged then
            trackConn(GuiService.ErrorMessageChanged:Connect(function(arg)
                local raw = tostring(arg or "")
                local isKick = isInvalidPositionMessage(raw)
                if raw:match("%S") and not Hub.SuppressCoinFarmKickRecovery and (Hub.CoinFarm.enabled or isKick) then
                    task.defer(fn36, isKick)
                end
            end))
        end

        task.spawn(function()
            local CoreGui = nil

            pcall(function()
                CoreGui = game:GetService("CoreGui")
            end)

            if CoreGui then
                pcall(function()
                    local promptGui = CoreGui:FindFirstChild("RobloxPromptGui")
                    local overlay = promptGui and promptGui:FindFirstChild("promptOverlay")
                    if overlay then
                        trackConn(overlay.ChildAdded:Connect(function(child)
                            if child and child.Name == "ErrorPrompt" then
                                task.delay(0.15, function()
                                    if Hub.SuppressCoinFarmKickRecovery or Hub.CoinFarmKickRecoveryStarted then
                                        return
                                    end
                                    local errText = readKickErrorText(CoreGui)
                                    local isKick = isInvalidPositionMessage(errText)
                                    if isKick or Hub.CoinFarm.enabled then
                                        task.defer(fn36, isKick or true)
                                    end
                                end)
                            end
                        end))
                    end
                end)
            end

            while ctx.foxnameMM2Runtime.alive and not ctx.isTerminated do
                if not Hub.SuppressCoinFarmKickRecovery and not Hub.CoinFarmKickRecoveryStarted then
                    local errText = readKickErrorText(CoreGui)
                    if errText ~= "" then
                        local isKick = isInvalidPositionMessage(errText)
                        if isKick or Hub.CoinFarm.enabled then
                            task.defer(fn36, isKick)
                        end
                    end
                end

                task.wait(0.25)
            end
        end)

        local function fn37(arg, arg2, arg3)
            Hub.SuppressCoinFarmKickRecovery = true
            local v9, v10 = fn35()

            if not v9 then
                warn("[Foxname] Re-execute queue failed: " .. tostring(v10))
            end

            local placeId = tonumber(arg2) or game.PlaceId
            local str = tostring(arg3 or "")

            if str == "" then
                str = tostring(game.JobId or "")
            end

            local flag7 = false
            local flag8 = false
            local n2 = 0
            local fn38 = nil

            local function fn39(arg4)
                local v11 = flag7
                local v12

                if flag7 then
                    v12 = v11
                else
                    v12 = flag8
                end

                if v12 then
                    return
                end
                flag8 = true

                task.delay(arg4 or 1.5, function()
                    flag8 = false

                    if not flag7 then
                        fn38()
                    end
                end)
            end

            trackConn(localPlayer.OnTeleport:Connect(function(arg4)
                if arg4 == Enum.TeleportState.Started or arg4 == Enum.TeleportState.InProgress then
                    flag7 = true
                elseif arg4 == Enum.TeleportState.Failed then
                    flag7 = false
                    fn39(1)
                end
            end))

            trackConn(TeleportService.TeleportInitFailed:Connect(function(arg4)
                if arg4 == localPlayer then
                    flag7 = false
                    fn39(1)
                end
            end))

            trackConn(GuiService.ErrorMessageChanged:Connect(function(arg4)
                if tostring(arg4 or ""):match("%S") and not flag7 then
                    task.defer(fn38)
                end
            end))

            fn38 = function()
                if flag7 then
                    return
                end
                n2 += 1
                local flag9 = false

                if str ~= "" then
                    flag9 = pcall(function()
                        TeleportService:TeleportToPlaceInstance(placeId, str, localPlayer)
                    end)
                end

                if not flag9 and n2 >= 6 then
                    pcall(function()
                        TeleportService:Teleport(placeId, localPlayer)
                    end)
                end

                if not flag7 then
                    fn39(n2 < 6 and 1.5 or 2.5)
                end
            end

            ctx.WindUI:Notify({
                Title = "Rejoining Server",
                Content = "Rejoining the original server instance...",
                Icon = "refresh-cw",
                Duration = 3,
            })

            task.delay(0.35, function()
                if not flag7 then
                    fn38()
                end
            end)

            FoxnameKickPlayer(localPlayer, arg)
        end

        Hub.RunBombJump = function()
            local bombJump = Hub.BombJump
            local now = os.clock()
            if bombJump.busy then
                return false
            end

            if now < bombJump.nextReadyAt then
                ctx.WindUI:Notify({
                    Title = "Bomb Jump",
                    Content = string.format("Ready in %.1f seconds", bombJump.nextReadyAt - now),
                    Icon = "clock",
                    Duration = 1.5,
                })

                return false
            end

            local character_ = localPlayer.Character
            local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
            local humanoidRootPart = character_ and character_:FindFirstChild("HumanoidRootPart")
            local backpack = localPlayer:FindFirstChildOfClass("Backpack")
            if not character_ or not humanoid or not humanoidRootPart or not backpack or humanoid.Health <= 0 then
                return false
            end

            if humanoid.FloorMaterial ~= Enum.Material.Air then
                ctx.WindUI:Notify({
                    Title = "Bomb Jump",
                    Content = "Jump first, then activate Bomb Jump while in mid-air.",
                    Icon = "info",
                    Duration = 1.8,
                })

                return false
            end

            local fakeBomb = character_:FindFirstChild("FakeBomb") or backpack:FindFirstChild("FakeBomb")
            if not fakeBomb or not fakeBomb:IsA("Tool") then
                ctx.WindUI:Notify({
                    Title = "Bomb Jump",
                    Content = "Fake Bomb is not available",
                    Icon = "x",
                    Duration = 2,
                })
                return false
            end
            local remote = fakeBomb:FindFirstChild("Remote")
            if not remote or not remote:IsA("RemoteEvent") then
                ctx.WindUI:Notify({
                    Title = "Bomb Jump",
                    Content = "Fake Bomb remote was not found",
                    Icon = "x",
                    Duration = 2,
                })
                return false
            end
            bombJump.busy = true
            bombJump.nextReadyAt = now + bombJump.cooldown

            task.spawn(function()
                local tool = character_:FindFirstChildOfClass("Tool")
                local client = fakeBomb:FindFirstChild("Client")
                local disabled = nil

                if client and client:IsA("LocalScript") then
                    disabled = client.Disabled

                    pcall(function()
                        client.Disabled = true
                    end)
                end

                local connection = nil
                local connection2 = nil
                local connection3 = nil
                local v9 = nil
                local flag7 = false

                local function fn38()
                    if connection then
                        connection:Disconnect()
                        connection = nil
                    end

                    if connection2 then
                        connection2:Disconnect()
                        connection2 = nil
                    end

                    if connection3 then
                        connection3:Disconnect()
                        connection3 = nil
                    end
                end

                local function fn39(arg)
                    if not arg or not arg:IsA("BasePart") or arg.Name ~= "Handle" then
                        return false
                    end

                    if
                        not arg:IsDescendantOf(workspace)
                        or (arg.Position - humanoidRootPart.Position).Magnitude > 60
                    then
                        return false
                    end
                    return arg:FindFirstChild("Fuse")
                        or arg:FindFirstChild("Beep")
                        or arg:FindFirstChild("PleaseNo")
                        or arg:FindFirstChild("Smoke")
                end

                local function fn40(arg)
                    if v9 or not fn39(arg) then
                        return
                    end
                    v9 = arg
                end

                local ok, result = pcall(function()
                    humanoid:EquipTool(fakeBomb)
                    task.wait()

                    if fakeBomb.Parent ~= character_ then
                        error("Fake Bomb could not be equipped")
                    end

                    local moveDirection = humanoid.MoveDirection
                    local vector

                    if moveDirection.Magnitude < 0.05 then
                        vector =
                            Vector3.new(humanoidRootPart.CFrame.LookVector.X, 0, humanoidRootPart.CFrame.LookVector.Z)
                    else
                        vector = Vector3.new(moveDirection.X, 0, moveDirection.Z)
                    end

                    if vector.Magnitude < 0.05 then
                        vector = Vector3.new(0, 0, -1)
                    end

                    local unit = vector.Unit
                    local vector2 = Vector3.new(-unit.Z, 0, unit.X)
                    local raycastParams = RaycastParams.new()
                    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
                    raycastParams.FilterDescendantsInstances = { character_ }
                    raycastParams.IgnoreWater = true
                    local hit = workspace:Raycast(humanoidRootPart.Position, Vector3.new(0, -24, 0), raycastParams)
                    local n2 = (hit and humanoidRootPart.Position.Y - hit.Position.Y or math.huge) <= 8 and -0.24
                        or -0.73
                    local unit2 = (unit * math.sqrt(1 - n2 * n2) + Vector3.new(0, n2, 0)).Unit
                    local n3 = humanoidRootPart.Position + vector2 * 1.75 + Vector3.new(0, 0.8, 0) - unit2 * 13.6
                    local raycastParams2 = RaycastParams.new()
                    raycastParams2.FilterType = Enum.RaycastFilterType.Exclude
                    raycastParams2.FilterDescendantsInstances = { character_ }
                    raycastParams2.IgnoreWater = true
                    local hit2 = workspace:Raycast(n3, unit2 * 1000, raycastParams2)
                    local position = hit2 and hit2.Position or n3 + unit2 * 1000
                    local cframe = CFrame.lookAt(position, position + unit2)

                    connection = workspace.ChildAdded:Connect(function(child)
                        if child:IsA("BasePart") and child.Name == "Handle" then
                            task.defer(function()
                                local n4 = os.clock() + 0.25

                                while true do
                                    if fn39(child) then
                                        fn40(child)
                                        return
                                    else
                                        task.wait()
                                        if os.clock() >= n4 or not child.Parent then
                                            break
                                        end
                                    end
                                end
                            end)
                        end
                    end)

                    connection2 = workspace.DescendantAdded:Connect(function(descendant)
                        if
                            descendant.Name == "Fuse"
                            or descendant.Name == "Beep"
                            or descendant.Name == "PleaseNo"
                            or descendant.Name == "Smoke"
                        then
                            fn40(descendant.Parent)
                        end
                    end)

                    remote:FireServer(cframe, 50)
                    local n4 = os.clock() + 0.85

                    while true do
                        task.wait()
                        if not (v9 or os.clock() >= n4) then
                            continue
                        end
                        break
                    end

                    if not v9 then
                        return
                    end

                    connection3 = v9.Touched:Connect(function(hit3)
                        if hit3 and hit3:IsDescendantOf(character_) then
                            flag7 = true
                        end
                    end)

                    local VirtualInputManager = nil

                    if not UserInputService.TouchEnabled then
                        pcall(function()
                            VirtualInputManager = game:GetService("VirtualInputManager")
                        end)
                    end

                    local n5 = os.clock() + 0.48
                    local now2 = nil

                    while not (humanoid.Health <= 0 or not humanoidRootPart.Parent) do
                        humanoid.Jump = true

                        if humanoid.FloorMaterial ~= Enum.Material.Air then
                            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                        end

                        if VirtualInputManager then
                            pcall(function()
                                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
                                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
                            end)
                        end

                        if flag7 and not now2 then
                            now2 = os.clock()
                        end

                        task.wait(0.03)
                        if os.clock() >= n5 or now2 and os.clock() - now2 >= 0.1 then
                            break
                        end
                    end
                end)

                fn38()

                if fakeBomb and fakeBomb.Parent == character_ then
                    pcall(function()
                        humanoid:UnequipTools()
                    end)
                end

                if tool and tool.Parent and tool ~= fakeBomb then
                    pcall(function()
                        humanoid:EquipTool(tool)
                    end)
                end

                if client and client.Parent and disabled ~= nil then
                    pcall(function()
                        client.Disabled = disabled
                    end)
                end

                bombJump.busy = false

                if not ok then
                    bombJump.nextReadyAt = 0
                    ctx.WindUI:Notify({ Title = "Bomb Jump", Content = tostring(result), Icon = "x", Duration = 2 })
                end
            end)

            return true
        end

        local function fn38(arg) end

        local function fn39(arg) end
    end
end
