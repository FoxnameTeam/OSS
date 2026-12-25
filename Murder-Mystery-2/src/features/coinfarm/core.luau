return function(ctx)
    local Hub = ctx.Hub
    local ReplicatedStorage = ctx.ReplicatedStorage
    local RunService = ctx.RunService
    local localPlayer = ctx.localPlayer
    local safeRequire = ctx.safeRequire
    Hub.CoinFarm.RefreshStats = function()
        local statsControl = Hub.CoinFarm.statsControl
        local cache = Hub.RoleState.cache
        local flag7 = type(cache) == "table"
                and (cache[localPlayer.Name] or cache[tostring(localPlayer.UserId)] or cache[localPlayer.UserId])
            or nil
        local role

        if type(Hub.CoinFarm.GetCachedRole) == "function" then
            role = Hub.CoinFarm.GetCachedRole(localPlayer)
        else
            role = type(flag7) == "table" and flag7.Role or nil
        end

        if role ~= "Innocent" and role ~= "Sheriff" and role ~= "Murderer" and role ~= "Zombie" and role ~= "Hero" then
            role = "Unknown"
        end

        local lastStatsText = "Status: "
            .. tostring(Hub.CoinFarm.phase)
            .. "\nTotal Collected Coins: "
            .. tostring(Hub.CoinFarm.totalCollected)
            .. "\nTotal Earned XP: "
            .. tostring(Hub.CoinFarm.totalEarnedXP)
            .. "\nRole: "
            .. role

        if Hub.CoinFarm.lastStatsText ~= lastStatsText then
            Hub.CoinFarm.lastStatsText = lastStatsText

            if statsControl and type(statsControl.SetDesc) == "function" then
                pcall(function()
                    statsControl:SetDesc(lastStatsText)
                end)
            end
        end

        if type(Hub.CoinFarm.RefreshBlackScreen) == "function" then
            Hub.CoinFarm.RefreshBlackScreen(role)
        end
    end

    Hub.CoinFarm.GetCurrentXP = function()
        local profile = Hub.AutoPrestige.profile

        if type(profile) ~= "table" then
            local modules = ReplicatedStorage:FindFirstChild("Modules")
            modules = modules and modules:FindFirstChild("ProfileData")

            if modules then
                local profile2 = safeRequire(modules)

                if type(profile2) == "table" then
                    Hub.AutoPrestige.profile = profile2
                    profile = profile2
                end
            end
        end

        local num = type(profile) == "table" and tonumber(profile.NewXP) or nil
        return num and math.max(0, math.floor(num)) or nil
    end

    Hub.CoinFarm.SyncEarnedXP = function()
        if not Hub.CoinFarm.enabled then
            return false
        end
        local v8 = Hub.CoinFarm.GetCurrentXP()
        if v8 == nil then
            return false
        end
        local num = tonumber(Hub.CoinFarm.lastObservedXP)
        Hub.CoinFarm.lastObservedXP = v8
        if num == nil or v8 <= num then
            return false
        end
        local coinFarm = Hub.CoinFarm
        coinFarm.totalEarnedXP = coinFarm.totalEarnedXP + v8 - num
        Hub.CoinFarm.RefreshStats()
        return true
    end

    Hub.CoinFarm.SetPhase = function(phase)
        if Hub.CoinFarm.phase == phase then
            return
        end
        Hub.CoinFarm.phase = phase
        Hub.CoinFarm.RefreshStats()
    end

    Hub.CoinFarm.GetRoundTimeRemaining = function()
        local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
        playerGui = playerGui and playerGui:FindFirstChild("MainGUI")
        playerGui = playerGui and playerGui:FindFirstChild("Game")
        playerGui = playerGui and playerGui:FindFirstChild("Timer")
        playerGui = playerGui and playerGui:FindFirstChild("XPText")
        local text = playerGui and playerGui:IsA("TextLabel") and playerGui.Text or ""
        local match, v8 = text:match("(%d+)%s*m%s*(%d+)%s*s")
        if match and v8 then
            return match * 60 + tonumber(v8), "GameUI"
        end
        local match2, v9 = text:match("(%d+)%s*:%s*(%d+)")
        if match2 and v9 then
            return match2 * 60 + v9, "GameUI"
        end
        local match3 = text:match("^(%d+)%s*s$")
        if match3 then
            return tonumber(match3), "GameUI"
        end
        local roundTimerPart = workspace:FindFirstChild("RoundTimerPart")

        if roundTimerPart then
            local num = tonumber(roundTimerPart:GetAttribute("Time"))
            if num and num >= 0 then
                return math.max(0, num), "Attribute"
            end
            local surfaceGui = roundTimerPart:FindFirstChildWhichIsA("SurfaceGui")
            surfaceGui = surfaceGui and surfaceGui:FindFirstChild("Timer", true)
            local text2 = surfaceGui and surfaceGui:IsA("TextLabel") and surfaceGui.Text or ""
            local match4, v10 = text2:match("(%d+)%s*m%s*(%d+)%s*s")
            if match4 and v10 then
                return match4 * 60 + v10, "SurfaceGui"
            end
            local match5, v11 = text2:match("(%d+)%s*:%s*(%d+)")
            if match5 and v11 then
                return match5 * 60 + v11, "SurfaceGui"
            end
            local match6 = text2:match("(%d+)%s*s")
            if match6 then
                return tonumber(match6), "SurfaceGui"
            end
            local num2 = tonumber(roundTimerPart:GetAttribute("RoundLength"))
            if num2 and Hub.RoundState.startedAt > 0 then
                local startedAt = Hub.RoundState.startedAt
                return math.max(0, num2 - (os.clock() - startedAt)), "Estimated"
            end
        end

        if Hub.RoundState.startedAt > 0 then
            local startedAt = Hub.RoundState.startedAt
            return math.max(0, 180 - (os.clock() - startedAt)), "Estimated"
        end
        return nil, "Unavailable"
    end

    Hub.CoinFarm.CancelXPFarmWait = function()
        local coinFarm = Hub.CoinFarm
        coinFarm.xpWaitGeneration = coinFarm.xpWaitGeneration + 1
        Hub.CoinFarm.xpWaitRunning = false
        Hub.CoinFarm.xpWaitShotStarted = false
        Hub.CoinFarm.xpWaitFlingAttempted = false
    end

    Hub.CoinFarm.StartXPFarmWait = function()
        local coinFarm = Hub.CoinFarm
        if
            not coinFarm.xpFarmEnabled
            or not coinFarm.endRoundEnabled
            or not coinFarm.enabled
            or not coinFarm.bagFull
            or coinFarm.endRoundRunning
            or coinFarm.endRoundCompleted
            or coinFarm.endRoundDeathRequested
            or not Hub.RoundState.active
        then
            return false
        end

        if type(Hub.RoleState.cache) ~= "table" or next(Hub.RoleState.cache) == nil then
            Hub.RoleState.Sync(false)
        end
        local role = coinFarm.GetCachedRole(localPlayer)
        if role == "Murderer" or role == "Zombie" then
            return false
        end
        local charNow = localPlayer.Character
        local backpack = localPlayer:FindFirstChildOfClass("Backpack")
        if
            (
                charNow
                and (
                    charNow:FindFirstChild("Knife")
                    or charNow:FindFirstChild("ZombieKnife")
                    or charNow:FindFirstChild("Claws")
                )
            )
            or (
                backpack
                and (
                    backpack:FindFirstChild("Knife")
                    or backpack:FindFirstChild("ZombieKnife")
                    or backpack:FindFirstChild("Claws")
                )
            )
        then
            return false
        end

        if coinFarm.xpWaitRunning then
            return true
        end

        coinFarm.xpWaitRunning = true
        coinFarm.xpWaitGeneration = coinFarm.xpWaitGeneration + 1
        coinFarm.xpWaitShotStarted = false
        coinFarm.xpWaitFlingAttempted = false
        local gen = coinFarm.xpWaitGeneration

        coinFarm.CancelTween()
        coinFarm.LeaveUnderSafely(nil, true)
        coinFarm.ReleaseTravelNoclip(false)
        Hub.inLobby = false
        coinFarm.SetPhase("Waiting for XP (Safezone)")
        if type(coinFarm.TeleportToSafezone) == "function" then
            coinFarm.TeleportToSafezone()
        end

        task.spawn(function()
            while
                coinFarm.enabled
                and coinFarm.xpFarmEnabled
                and coinFarm.endRoundEnabled
                and Hub.RoundState.active
                and coinFarm.xpWaitGeneration == gen
            do
                local char = localPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not char or not hum or hum.Health <= 0 then
                    if coinFarm.xpWaitGeneration == gen then
                        coinFarm.xpWaitRunning = false
                    end
                    coinFarm.endRoundDeathRequested = true
                    coinFarm.QueueEndRoundAfterRespawn()
                    return
                end

                if not coinFarm.GetMurdererRoot() then
                    if coinFarm.xpWaitGeneration == gen then
                        coinFarm.xpWaitRunning = false
                    end
                    return
                end

                local remaining = coinFarm.GetRoundTimeRemaining and coinFarm.GetRoundTimeRemaining()
                if remaining and remaining <= 10 then
                    break
                end

                if type(coinFarm.TeleportToSafezone) == "function" then
                    local safePart = Hub.SafezonePart
                    local hrp = char:FindFirstChild("HumanoidRootPart")
                    if
                        not (
                            safePart
                            and safePart.Parent
                            and hrp
                            and (hrp.Position - (safePart.Position + Vector3.new(0, 3, 0))).Magnitude <= 6
                        )
                    then
                        coinFarm.TeleportToSafezone()
                    end
                end

                if remaining then
                    coinFarm.SetPhase(string.format("Waiting for XP (%ds)", math.max(0, math.ceil(remaining))))
                else
                    coinFarm.SetPhase("Waiting for XP (Safezone)")
                end

                task.wait(0.25)
            end

            if
                not (
                    coinFarm.enabled
                    and coinFarm.xpFarmEnabled
                    and coinFarm.endRoundEnabled
                    and Hub.RoundState.active
                    and coinFarm.xpWaitGeneration == gen
                )
            then
                if coinFarm.xpWaitGeneration == gen then
                    coinFarm.xpWaitRunning = false
                end
                return
            end

            local curRole = coinFarm.GetCachedRole(localPlayer)
            local hasGun = type(coinFarm.FindLocalGun) == "function" and coinFarm.FindLocalGun() ~= nil
            local mode = coinFarm.endRoundMode or "Normal (shooting)"
            if
                curRole ~= "Sheriff"
                and curRole ~= "Hero"
                and not hasGun
                and mode ~= "Fling All"
                and mode ~= "Fling Murderer"
            then
                local gunDrop = workspace:FindFirstChild("GunDrop")
                if gunDrop and gunDrop:IsA("BasePart") and type(Hub.TakeDroppedGunOnce) == "function" then
                    coinFarm.SetPhase("Ending round: Grabbing Dropped Gun")
                    Hub.TakeDroppedGunOnce(true)
                    task.wait(0.35)
                    if type(coinFarm.TeleportToSafezone) == "function" then
                        coinFarm.TeleportToSafezone()
                    end
                end
            end

            if coinFarm.xpWaitGeneration ~= gen then
                return
            end
            coinFarm.xpWaitRunning = false
            coinFarm.xpWaitShotStarted = true
            if Hub.RoundState.active and coinFarm.enabled and coinFarm.endRoundEnabled then
                coinFarm.StartEndRoundAction()
            end
        end)

        return true
    end

    Hub.CoinFarm.CancelEndRoundRespawnRetry = function()
        local coinFarm = Hub.CoinFarm
        coinFarm.endRoundRespawnRetryGeneration = coinFarm.endRoundRespawnRetryGeneration + 1
        Hub.CoinFarm.endRoundRespawnRetryRunning = false
    end

    Hub.CoinFarm.DisconnectMap = function()
        if Hub.CoinFarm.mapAddedConnection then
            Hub.CoinFarm.mapAddedConnection:Disconnect()
            Hub.CoinFarm.mapAddedConnection = nil
        end

        if Hub.CoinFarm.mapRemovingConnection then
            Hub.CoinFarm.mapRemovingConnection:Disconnect()
            Hub.CoinFarm.mapRemovingConnection = nil
        end

        table.clear(Hub.CoinFarm.coins)
        table.clear(Hub.CoinFarm.retryUntil)
        table.clear(Hub.CoinFarm.contactAttempts)
        table.clear(Hub.CoinFarm.coinVisualParts)
        Hub.CoinFarm.currentCoin = nil
        Hub.CoinFarm.nextCoin = nil
        Hub.CoinFarm.escapeCoin = nil
        Hub.CoinFarm.escapeUnderActive = false
        Hub.CoinFarm.indexedMap = nil
        Hub.CoinFarm.indexedCoinContainer = nil
    end

    Hub.CoinFarm.CancelTween = function()
        local activeTween = Hub.CoinFarm.activeTween
        Hub.CoinFarm.activeTween = nil
        if not activeTween then
            return
        end

        pcall(function()
            activeTween:Cancel()
        end)

        pcall(function()
            activeTween:Destroy()
        end)
    end

    Hub.CoinFarm._travelParts = Hub.CoinFarm._travelParts or {}

    Hub.CoinFarm.ReleaseTravelNoclip = function(nudgeOutOfWall)
        local conn = Hub.CoinFarm._travelNoclipConn
        if conn then
            conn:Disconnect()
            Hub.CoinFarm._travelNoclipConn = nil
        end
        if Hub.CoinFarm._travelCleanup == Hub.CoinFarm.ReleaseTravelNoclip then
            Hub.CoinFarm._travelCleanup = nil
        end
        Hub.CoinFarm._travelHoldCFrame = nil
        local character = Hub.CoinFarm._travelCharacter or (localPlayer and localPlayer.Character)
        Hub.CoinFarm._travelCharacter = nil
        local hum = character and character:FindFirstChildOfClass("Humanoid")
        local hrp = character and character:FindFirstChild("HumanoidRootPart")
        if hrp and hrp.Parent then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            if
                nudgeOutOfWall ~= false
                and not Hub.NoclipEnabled
                and hum
                and hum.Health > 0
                and typeof(workspace.GetPartsInPart) == "function"
            then
                local op = OverlapParams.new()
                op.FilterType = Enum.RaycastFilterType.Exclude
                op.FilterDescendantsInstances = { character }
                op.RespectCanCollide = true
                local okHits, hits = pcall(workspace.GetPartsInPart, workspace, hrp, op)
                if okHits and type(hits) == "table" and #hits > 0 then
                    local map = Hub.CoinFarm.indexedMap or Hub.RoundState.currentMapInstance
                    if not (map and Hub.CoinFarm.TeleportToMapSurface(map)) then
                        local nudged = false
                        for step = 1, 4 do
                            local probeCF = hrp.CFrame + Vector3.new(0, step * 4, 0)
                            hrp.CFrame = probeCF
                            local okProbe, probeHits = pcall(workspace.GetPartsInPart, workspace, hrp, op)
                            if okProbe and type(probeHits) == "table" and #probeHits == 0 then
                                nudged = true
                                break
                            end
                        end
                        if not nudged and map then
                            Hub.CoinFarm.TeleportToMapSpawn(map)
                        end
                    end
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero
                end
            end
        end
        local inRound = Hub.RoundState.active and Hub.CoinFarm.IsLocalPlayerInRound()
        local isUnder = Hub.CoinFarm.position == "Under"
            or Hub.CoinFarm.mode == "Tween"
            or Hub.CoinFarm.mode == "Stealth"
            or Hub.CoinFarm.escapeUnderActive
        if not Hub.CoinFarm.enabled or not inRound or not isUnder then
            if Hub.CoinFarm.stabilizer then
                pcall(function()
                    Hub.CoinFarm.stabilizer:Destroy()
                end)
                Hub.CoinFarm.stabilizer = nil
            end
            Hub.CoinFarm.stabilizerRoot = nil
            if hum and hum.Parent and not Hub.FlyEnabled then
                hum.PlatformStand = false
            end
            if not Hub.NoclipEnabled then
                for part, prev in pairs(Hub.CoinFarm._travelParts) do
                    if part and part.Parent then
                        part.CanCollide = prev
                    end
                end
            end
        end
        table.clear(Hub.CoinFarm._travelParts)
    end

    Hub.CoinFarm.EnforceTravelNoclip = function(character, holdCF)
        if not character or not character.Parent then
            return
        end
        if typeof(holdCF) == "CFrame" then
            Hub.CoinFarm._travelHoldCFrame = holdCF
        end
        local saved = Hub.CoinFarm._travelParts
        if Hub.CoinFarm._travelCharacter ~= character then
            table.clear(saved)
            Hub.CoinFarm._travelCharacter = character
        end
        local function applyPass(c)
            for _, part in ipairs(c:GetDescendants()) do
                if part:IsA("BasePart") then
                    if saved[part] == nil then
                        saved[part] = part.CanCollide
                    end
                    if part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
            local h = c:FindFirstChildOfClass("Humanoid")
            local hrp = c:FindFirstChild("HumanoidRootPart")
            local underNow = Hub.CoinFarm.position == "Under"
                or Hub.CoinFarm.mode == "Tween"
                or Hub.CoinFarm.mode == "Stealth"
                or Hub.CoinFarm.escapeUnderActive
            if not underNow then
                if h and h.Parent and not h.PlatformStand then
                    h.PlatformStand = true
                end
                if hrp and hrp.Parent then
                    if
                        not Hub.CoinFarm.stabilizer
                        or Hub.CoinFarm.stabilizer.Parent ~= hrp
                        or Hub.CoinFarm.stabilizerRoot ~= hrp
                    then
                        if Hub.CoinFarm.stabilizer then
                            pcall(function()
                                Hub.CoinFarm.stabilizer:Destroy()
                            end)
                        end
                        local bv = Instance.new("BodyVelocity")
                        bv.Name = "FoxnameCoinFarmStabilizer"
                        bv.Velocity = Vector3.zero
                        bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
                        bv.P = 90000
                        bv.Parent = hrp
                        Hub.CoinFarm.stabilizer = bv
                        Hub.CoinFarm.stabilizerRoot = hrp
                    end
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero
                    if
                        Hub.CoinFarm._travelHoldCFrame
                        and not Hub.CoinFarm.activeTween
                        and os.clock() >= (Hub.CoinFarm.manualTeleportPauseUntil or 0)
                    then
                        hrp.CFrame = Hub.CoinFarm._travelHoldCFrame
                    end
                end
            end
        end
        applyPass(character)
        Hub.CoinFarm._travelCleanup = Hub.CoinFarm.ReleaseTravelNoclip
        if Hub.CoinFarm._travelNoclipConn and Hub.CoinFarm._travelNoclipConn.Connected then
            return
        end
        Hub.CoinFarm._travelNoclipConn = RunService.Stepped:Connect(function()
            local c = localPlayer and localPlayer.Character
            if
                not Hub.CoinFarm.enabled
                or not ctx.foxnameMM2Runtime.alive
                or ctx.isTerminated
                or not Hub.RoundState.active
                or not Hub.CoinFarm.IsLocalPlayerInRound()
                or not c
                or not c.Parent
            then
                Hub.CoinFarm.ReleaseTravelNoclip(false)
                return
            end
            if c ~= Hub.CoinFarm._travelCharacter then
                table.clear(saved)
                Hub.CoinFarm._travelCharacter = c
            end
            applyPass(c)
        end)
    end

    Hub.CoinFarm.GetTravelCFrame = function(pos, isUnder)
        if isUnder then
            return CFrame.new(pos) * CFrame.Angles(-math.pi * 0.5, 0, 0)
        end
        return CFrame.new(pos)
    end

    Hub.CoinFarm.DisableUnder = function()
        if Hub.CoinFarm.underAddedConnection then
            Hub.CoinFarm.underAddedConnection:Disconnect()
            Hub.CoinFarm.underAddedConnection = nil
        end

        if Hub.CoinFarm.underPoseConnection then
            Hub.CoinFarm.underPoseConnection:Disconnect()
            Hub.CoinFarm.underPoseConnection = nil
        end

        local travelActive = Hub.CoinFarm._travelNoclipConn and Hub.CoinFarm._travelNoclipConn.Connected
        if not travelActive then
            if Hub.CoinFarm.stabilizer then
                pcall(function()
                    Hub.CoinFarm.stabilizer:Destroy()
                end)

                Hub.CoinFarm.stabilizer = nil
            end

            Hub.CoinFarm.stabilizerRoot = nil
        end
        Hub.CoinFarm.preCoinHoverActive = false

        local prevChar = Hub.CoinFarm.underCharacter or (localPlayer and localPlayer.Character)
        if prevChar and prevChar.Parent then
            local prevHum = prevChar:FindFirstChildOfClass("Humanoid")
            local prevRoot = prevChar:FindFirstChild("HumanoidRootPart")
            if prevHum and not Hub.FlyEnabled and not travelActive then
                prevHum.PlatformStand = false
            end
            if prevRoot and prevRoot.Parent then
                prevRoot.AssemblyLinearVelocity = Vector3.zero
                prevRoot.AssemblyAngularVelocity = Vector3.zero
                prevRoot.CFrame = CFrame.new(prevRoot.Position)
            end
        end

        for k, underPart in pairs(Hub.CoinFarm.underParts) do
            if k and k.Parent then
                if Hub.NoclipEnabled then
                    if Hub.NoclipParts[k] == nil or Hub.NoclipParts[k] == false then
                        Hub.NoclipParts[k] = underPart
                    end
                else
                    k.CanCollide = underPart
                end

                local v8 = Hub.CoinFarm.underToolMassless[k]

                if v8 ~= nil then
                    k.Massless = v8
                end
            end
        end

        table.clear(Hub.CoinFarm.underParts)
        table.clear(Hub.CoinFarm.underToolMassless)
        Hub.CoinFarm.underCharacter = nil
        Hub.CoinFarm.nextUnderEnforceAt = 0
    end

    Hub.CoinFarm.TrackUnderPart = function(arg)
        if not arg:IsA("BasePart") then
            return
        end

        if Hub.CoinFarm.underParts[arg] == nil then
            Hub.CoinFarm.underParts[arg] = arg.CanCollide
        end

        arg.CanCollide = false

        if arg:FindFirstAncestorWhichIsA("Tool") then
            if Hub.CoinFarm.underToolMassless[arg] == nil then
                Hub.CoinFarm.underToolMassless[arg] = arg.Massless
            end

            arg.Massless = true
        end
    end

    Hub.CoinFarm.EnableUnder = function(underCharacter, arg, arg2)
        local forceLay = arg2 == true
        local underPoseWanted = forceLay or Hub.CoinFarm.position == "Under"
        if
            not (underPoseWanted or Hub.CoinFarm.mode == "Tween" or Hub.CoinFarm.mode == "Stealth")
            or not Hub.CoinFarm.enabled
            or not Hub.RoundState.active
        then
            Hub.CoinFarm.DisableUnder()
            return
        end

        if Hub.CoinFarm.underCharacter ~= underCharacter then
            Hub.CoinFarm.DisableUnder()
            Hub.CoinFarm.underCharacter = underCharacter

            for _, descendant in ipairs(underCharacter:GetDescendants()) do
                Hub.CoinFarm.TrackUnderPart(descendant)
            end

            Hub.CoinFarm.underAddedConnection = underCharacter.DescendantAdded:Connect(function(descendant)
                if
                    Hub.CoinFarm.enabled
                    and (
                        Hub.CoinFarm.position == "Under"
                        or Hub.CoinFarm.mode == "Tween"
                        or Hub.CoinFarm.mode == "Stealth"
                        or Hub.CoinFarm.escapeUnderActive
                    )
                then
                    Hub.CoinFarm.TrackUnderPart(descendant)
                end
            end)

            Hub.CoinFarm.nextUnderEnforceAt = os.clock() + 0.5
        elseif Hub.CoinFarm.nextUnderEnforceAt <= os.clock() then
            Hub.CoinFarm.nextUnderEnforceAt = os.clock() + 0.5

            for k in pairs(Hub.CoinFarm.underParts) do
                if k and k.Parent then
                    k.CanCollide = false

                    if Hub.CoinFarm.underToolMassless[k] ~= nil then
                        k.Massless = true
                    end
                else
                    Hub.CoinFarm.underParts[k] = nil
                    Hub.CoinFarm.underToolMassless[k] = nil
                end
            end
        end

        local humanoid = underCharacter:FindFirstChildOfClass("Humanoid")
        local humanoidRootPart = underCharacter:FindFirstChild("HumanoidRootPart")
        if not humanoidRootPart then
            return
        end

        if underPoseWanted and humanoid and humanoid.Health > 0 and not humanoid.PlatformStand then
            humanoid.PlatformStand = true
        end

        if not underPoseWanted or arg == false then
            if Hub.CoinFarm.underPoseConnection then
                Hub.CoinFarm.underPoseConnection:Disconnect()
                Hub.CoinFarm.underPoseConnection = nil
            end
            if Hub.CoinFarm.stabilizer then
                Hub.CoinFarm.stabilizer:Destroy()
                Hub.CoinFarm.stabilizer = nil
            end

            Hub.CoinFarm.stabilizerRoot = nil
            return
        end

        if
            not Hub.CoinFarm.stabilizer
            or Hub.CoinFarm.stabilizer.Parent ~= humanoidRootPart
            or Hub.CoinFarm.stabilizerRoot ~= humanoidRootPart
        then
            if Hub.CoinFarm.stabilizer then
                Hub.CoinFarm.stabilizer:Destroy()
            end

            local bodyVelocity = Instance.new("BodyVelocity")
            bodyVelocity.Name = "FoxnameCoinFarmStabilizer"
            bodyVelocity.Velocity = Vector3.zero
            bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            bodyVelocity.P = 90000
            bodyVelocity.Parent = humanoidRootPart
            Hub.CoinFarm.stabilizer = bodyVelocity
            Hub.CoinFarm.stabilizerRoot = humanoidRootPart
        end

        humanoidRootPart.AssemblyAngularVelocity = Vector3.zero
        humanoidRootPart.CFrame = Hub.CoinFarm.GetTravelCFrame(humanoidRootPart.Position, true)

        if not Hub.CoinFarm.underPoseConnection or not Hub.CoinFarm.underPoseConnection.Connected then
            Hub.CoinFarm.underPoseConnection = RunService.Stepped:Connect(function()
                if
                    not ctx.foxnameMM2Runtime.alive
                    or ctx.isTerminated
                    or not Hub.CoinFarm.enabled
                    or not Hub.RoundState.active
                    or not Hub.CoinFarm.IsLocalPlayerInRound()
                    or Hub.FlingActive
                then
                    Hub.CoinFarm.DisableUnder()
                    return
                end
                if
                    Hub.CoinFarm.position ~= "Under"
                    and not Hub.CoinFarm.escapeUnderActive
                    and not Hub.CoinFarm.preCoinHoverActive
                then
                    return
                end
                local c = localPlayer and localPlayer.Character
                local hrp = c and c:FindFirstChild("HumanoidRootPart")
                local hum = c and c:FindFirstChildOfClass("Humanoid")
                if hrp and hum and hum.Health > 0 then
                    if not hum.PlatformStand then
                        hum.PlatformStand = true
                    end
                    hrp.AssemblyAngularVelocity = Vector3.zero
                    if not Hub.CoinFarm.activeTween then
                        hrp.CFrame = Hub.CoinFarm.GetTravelCFrame(hrp.Position, true)
                    end
                end
            end)
        end
    end

    Hub.CoinFarm.InterruptForManualTeleport = function(duration)
        Hub.CoinFarm.manualTeleportPauseUntil = os.clock() + (tonumber(duration) or 2.5)
        Hub.CoinFarm.preCoinHoverActive = false
        Hub.CoinFarm._travelHoldCFrame = nil
        Hub.CoinFarm.currentCoin = nil
        Hub.CoinFarm.nextCoin = nil
        Hub.CoinFarm.CancelTween()
        Hub.CoinFarm.ReleaseTravelNoclip(false)
        Hub.CoinFarm.DisableUnder()
        local character = localPlayer and localPlayer.Character
        local hum = character and character:FindFirstChildOfClass("Humanoid")
        if hum and hum.Parent and not Hub.FlyEnabled then
            hum.PlatformStand = false
        end
    end

    Hub.CoinFarm.GetPlayableFloorAnchor = function(map)
        local character = localPlayer and localPlayer.Character
        local hrp = character and character:FindFirstChild("HumanoidRootPart")
        local targetMap = map
            or Hub.CoinFarm.indexedMap
            or Hub.RoundState.currentMapInstance
            or Hub.CoinFarm.ResolveMap()

        local spawns = targetMap and targetMap.Parent and Hub.CoinFarm.GetMapSpawns(targetMap) or {}
        local yValues = {}
        local sumX, sumZ, countXZ = 0, 0, 0

        for _, sp in ipairs(spawns) do
            if sp and sp.Parent then
                local p = sp.Position
                table.insert(yValues, p.Y)
                sumX += p.X
                sumZ += p.Z
                countXZ += 1
            end
        end

        if #yValues == 0 then
            for coin in pairs(Hub.CoinFarm.coins) do
                if coin and coin.Parent then
                    local p = coin.Position
                    table.insert(yValues, p.Y - 1.5)
                    sumX += p.X
                    sumZ += p.Z
                    countXZ += 1
                end
            end
        end

        local floorY = hrp and hrp.Position.Y or 0
        if #yValues > 0 then
            table.sort(yValues)
            floorY = yValues[math.ceil(#yValues * 0.5)]
        end

        local xzPos = hrp and hrp.Position or Vector3.zero
        if countXZ > 0 then
            xzPos = Vector3.new(sumX / countXZ, floorY, sumZ / countXZ)
        end

        if targetMap and targetMap.Parent and hrp then
            local murdRoot = Hub.CoinFarm.GetMurdererRoot(hrp.Position)
            local bestSpawn = murdRoot and Hub.CoinFarm.GetFurthestSpawn(targetMap, murdRoot.Position) or spawns[1]
            if bestSpawn and bestSpawn.Parent then
                xzPos = bestSpawn.Position
                if #yValues == 0 then
                    floorY = bestSpawn.Position.Y
                end
            end
        end

        local fallenHeight = tonumber(workspace.FallenPartsDestroyHeight)
        if not fallenHeight or fallenHeight ~= fallenHeight or fallenHeight > -50 then
            fallenHeight = -500
        end

        return xzPos, floorY, fallenHeight
    end

    Hub.CoinFarm.GetSafeHoverCFrame = function(map)
        local character = localPlayer and localPlayer.Character
        local hrp = character and character:FindFirstChild("HumanoidRootPart")
        if not hrp then
            return nil
        end
        local targetMap = map
            or Hub.CoinFarm.indexedMap
            or Hub.RoundState.currentMapInstance
            or Hub.CoinFarm.ResolveMap()
        local isUnder = Hub.CoinFarm.position == "Under"
        local xzPos, floorY, fallenHeight = Hub.CoinFarm.GetPlayableFloorAnchor(targetMap)
        local hoverY = isUnder and math.max(floorY - 12, fallenHeight + 35) or (floorY + 14)
        return Hub.CoinFarm.GetTravelCFrame(Vector3.new(xzPos.X, hoverY, xzPos.Z), isUnder), isUnder
    end

    Hub.CoinFarm.MaintainPreCoinHover = function(phaseText)
        if
            not Hub.CoinFarm.enabled
            or not Hub.RoundState.active
            or Hub.CoinFarm.lobbyFarmEnabled
            or Hub.CoinFarm.mode == "Stealth"
            or Hub.FlingActive
            or Hub.CoinFarm.sheriffFlingRunning
            or Hub.CoinFarm.bagFull
            or os.clock() < (Hub.CoinFarm.manualTeleportPauseUntil or 0)
        then
            return false
        end
        if not Hub.CoinFarm.IsLocalPlayerInRound() then
            return false
        end
        local character = localPlayer and localPlayer.Character
        local hum = character and character:FindFirstChildOfClass("Humanoid")
        local hrp = character and character:FindFirstChild("HumanoidRootPart")
        if not character or not hum or hum.Health <= 0 or not hrp then
            return false
        end
        local map = Hub.CoinFarm.indexedMap or Hub.RoundState.currentMapInstance or Hub.CoinFarm.ResolveMap()
        if not map then
            return false
        end
        local hoverCF, isUnder = Hub.CoinFarm.GetSafeHoverCFrame(map)
        if not hoverCF then
            return false
        end

        Hub.CoinFarm.CancelTween()
        if isUnder then
            Hub.CoinFarm.EnableUnder(character, true, true)
        else
            Hub.CoinFarm.EnforceTravelNoclip(character, hoverCF)
        end

        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        Hub.CoinFarm.preCoinHoverActive = true
        if (hrp.Position - hoverCF.Position).Magnitude > 2.5 or (isUnder and hrp.CFrame.UpVector.Y > 0.5) then
            hrp.CFrame = hoverCF
        end
        if phaseText then
            Hub.CoinFarm.SetPhase(phaseText)
        end
        return true
    end

    Hub.GetLobbyCFrame = function()
        local spawns = workspace:FindFirstChild("Spawns")
        if spawns then
            local lobbySpawn = spawns:FindFirstChild("LobbySpawn")
            if lobbySpawn and lobbySpawn.CFrame then
                return lobbySpawn.CFrame, "LobbySpawn"
            end
            local spawnLoc = spawns:FindFirstChildOfClass("SpawnLocation")
            if spawnLoc and spawnLoc.CFrame then
                return spawnLoc.CFrame, "Spawns"
            end
        end

        local seasonalLobbyNames = {
            "SummerLobby",
            "Lobby",
            "NormalLobby",
            "HalloweenLobby",
            "ChristmasLobby",
            "EasterLobby",
        }

        for _, name in ipairs(seasonalLobbyNames) do
            local lob = workspace:FindFirstChild(name)
            if lob then
                local lSpawns = lob:FindFirstChild("Spawns")
                if lSpawns then
                    local sl = lSpawns:FindFirstChild("LobbySpawn")
                        or lSpawns:FindFirstChildOfClass("SpawnLocation")
                        or lSpawns:FindFirstChildWhichIsA("BasePart")
                    if sl and sl.CFrame then
                        return sl.CFrame + Vector3.new(0, 3.5, 0), "Lobby Spawns"
                    end
                end
                local nikilis = lob:FindFirstChild("Lobby") and lob.Lobby:FindFirstChild("Nikilis")
                if nikilis and (nikilis:IsA("BasePart") or nikilis:IsA("Model")) then
                    local pivot = nikilis:IsA("Model") and (nikilis.GetPivot and nikilis:GetPivot() or nikilis.CFrame)
                        or nikilis.CFrame
                    return pivot + Vector3.new(0, 3.5, 0), "Nikilis Lobby"
                end
                local inner = lob:FindFirstChild("Lobby") or lob
                local bp = inner:IsA("BasePart") and inner or inner:FindFirstChildWhichIsA("BasePart", true)
                if bp and bp.CFrame then
                    return bp.CFrame + Vector3.new(0, 5, 0), "Lobby"
                end
            end
        end

        for _, desc in ipairs(workspace:GetDescendants()) do
            if
                desc:IsA("SpawnLocation")
                and (desc.Parent and string.find(string.lower(desc.Parent.Name), "spawn") or desc.Position.Y < -50)
            then
                return desc.CFrame + Vector3.new(0, 3.5, 0), "Lobby Spawn"
            end
        end

        return CFrame.new(0, 50, 0), "Fallback Origin"
    end
end
