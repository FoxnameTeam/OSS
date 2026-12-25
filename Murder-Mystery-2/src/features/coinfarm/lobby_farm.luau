return function(ctx)
    local Hub = ctx.Hub
    local RunService = ctx.RunService
    local TweenService = ctx.TweenService
    local localPlayer = ctx.localPlayer
    Hub.CoinFarm.Teleport = function(self, targetCF)
        if typeof(self) ~= "table" then
            targetCF = self
            self = Hub.CoinFarm
        end
        if not targetCF then
            return
        end

        self.currentCFrame = targetCF
        if self._travelHoldCFrame ~= nil then
            self._travelHoldCFrame = targetCF
        end
        if self.teleportHistory then
            table.insert(self.teleportHistory, targetCF)
        end

        local character = localPlayer and localPlayer.Character
        local rootPart = character and character:FindFirstChild("HumanoidRootPart")
        if character and rootPart then
            pcall(function()
                rootPart.AssemblyLinearVelocity = Vector3.zero
                rootPart.AssemblyAngularVelocity = Vector3.zero
                character:PivotTo(targetCF)
                rootPart.CFrame = targetCF
            end)
        end
    end

    Hub.CoinFarm.TouchCoin = function(arg, arg2, arg3, inFlight)
        local coinPart = arg3
        local character = arg
        local rootPart = arg2

        if not coinPart then
            if typeof(arg2) == "Instance" and arg2:IsA("BasePart") then
                coinPart = arg2
            elseif typeof(arg) == "Instance" and arg:IsA("BasePart") then
                coinPart = arg
            end
            character = localPlayer and localPlayer.Character
            rootPart = character and character:FindFirstChild("HumanoidRootPart")
        end

        if not coinPart then
            return false
        end

        if Hub.CoinFarm.touchedCoins then
            table.insert(Hub.CoinFarm.touchedCoins, coinPart)
        end

        if not Hub.CoinFarm.IsCoinAvailable(coinPart) then
            return false
        end

        if not inFlight and Hub.CoinFarm.movementMode ~= "Continuous" and rootPart and character then
            local isUnder = Hub.CoinFarm.position == "Under" or Hub.CoinFarm.escapeCoin == coinPart
            local targetCF = Hub.CoinFarm.GetTravelCFrame(
                Hub.CoinFarm.GetTargetPosition(
                    character,
                    rootPart,
                    coinPart,
                    Hub.CoinFarm.escapeCoin == coinPart and "Under" or nil
                ),
                isUnder
            )
            rootPart.AssemblyLinearVelocity = Vector3.zero
            rootPart.AssemblyAngularVelocity = Vector3.zero
            rootPart.CFrame = targetCF
            if not isUnder and Hub.CoinFarm.mode == "CFrame" then
                Hub.CoinFarm.EnforceTravelNoclip(character, targetCF)
            end
        end

        local head = character and character:FindFirstChild("Head") or rootPart

        if type(firetouchinterest) == "function" then
            pcall(function()
                if head and head.Parent then
                    firetouchinterest(head, coinPart, 0)
                    firetouchinterest(head, coinPart, 1)
                end
                if rootPart and rootPart.Parent and rootPart ~= head then
                    firetouchinterest(rootPart, coinPart, 0)
                    firetouchinterest(rootPart, coinPart, 1)
                end
            end)
        end

        local touchTransmitter = coinPart:FindFirstChildOfClass("TouchTransmitter")
            or coinPart:FindFirstChild("TouchInterest")
        if touchTransmitter and type(firetouchtransmitter) == "function" then
            pcall(firetouchtransmitter, touchTransmitter)
        end

        return true
    end

    Hub.CoinFarm.GetTargetPosition = function(arg, arg2, arg3, arg4)
        if (arg4 or Hub.CoinFarm.position) ~= "Under" then
            return arg3.Position
        end
        local n5 = arg3.Position.Y - arg3.Size.Y * 0.5
        local raycastParams = RaycastParams.new()
        raycastParams.FilterType = Enum.RaycastFilterType.Exclude
        raycastParams.FilterDescendantsInstances = { arg, arg3 }
        local hit = workspace:Raycast(
            arg3.Position - Vector3.new(0, arg3.Size.Y * 0.5 + 0.05, 0),
            Vector3.new(0, -16, 0),
            raycastParams
        )

        if hit and hit.Position then
            n5 = hit.Position.Y
        end

        return Vector3.new(arg3.Position.X, n5 - 3.2, arg3.Position.Z)
    end

    Hub.CoinFarm.IsTravelValid = function(arg, arg2, arg3, arg4)
        return ctx.foxnameMM2Runtime.alive
            and not ctx.isTerminated
            and Hub.CoinFarm.enabled
            and not Hub.CoinFarm.sheriffFlingRunning
            and not Hub.CoinFarm.sheriffFlingBlocking
            and not Hub.FlingActive
            and Hub.RoundState.active
            and Hub.RoundState.coinsReady
            and Hub.CoinFarm.currentCoin == arg2
            and Hub.CoinFarm.mode == arg3
            and Hub.CoinFarm.position == arg4
            and arg2.Parent ~= nil
            and Hub.CoinFarm.IsCoinAvailable(arg2)
            and arg.Parent ~= nil
            and Hub.CoinFarm.IsLocalPlayerInRound()
    end

    Hub.CoinFarm.PrecalculateNextCoin = function(fromPartOrPos, excludeCoin)
        if not fromPartOrPos then
            return nil
        end
        local pos = typeof(fromPartOrPos) == "Vector3" and fromPartOrPos or (fromPartOrPos.Position or nil)
        if not pos then
            return nil
        end
        local now = os.clock()
        local candidates = {}

        for k in pairs(Hub.CoinFarm.coins) do
            if k.Parent and k ~= excludeCoin and Hub.CoinFarm.IsCoinAvailable(k) then
                if (Hub.CoinFarm.retryUntil[k] or 0) <= now then
                    local dist = (k.Position - pos).Magnitude
                    table.insert(candidates, { coin = k, dist = dist })
                end
            end
        end

        if #candidates == 0 then
            return nil
        end

        if Hub.AvoidMurderer and Hub.AvoidMurderer.enabled then
            local murdRoot = Hub.CoinFarm.GetMurdererRoot(pos)
            if murdRoot then
                local safeFloor = math.max(tonumber(Hub.AvoidMurderer.distance) or 35, 16) + 4
                local safeCandidates = {}
                for _, cand in ipairs(candidates) do
                    if (cand.coin.Position - murdRoot.Position).Magnitude > safeFloor then
                        table.insert(safeCandidates, cand)
                    end
                end
                if #safeCandidates > 0 then
                    candidates = safeCandidates
                elseif os.clock() < (Hub.CoinFarm.evasionGraceUntil or 0) then
                    return nil
                end
            end
        end

        if #candidates == 1 then
            return candidates[1].coin
        end

        table.sort(candidates, function(a, b)
            if a.dist == b.dist then
                local aPos = a.coin.Position
                local bPos = b.coin.Position
                if aPos.X ~= bPos.X then
                    return aPos.X < bPos.X
                elseif aPos.Z ~= bPos.Z then
                    return aPos.Z < bPos.Z
                else
                    return tostring(a.coin) < tostring(b.coin)
                end
            end
            return a.dist < b.dist
        end)

        if Hub.CoinFarm.targetingMethod == "Simple method" then
            local poolSize = math.min(#candidates, Hub.CoinFarm.candidatePoolSize or 3)
            local topCoins = table.create(poolSize)
            for i = 1, poolSize do
                topCoins[i] = candidates[i].coin
            end
            return Hub.CoinFarm.selectCoinCandidate(topCoins, localPlayer and localPlayer.UserId, poolSize)
        end

        local competitors = Hub.CoinFarm.GetCompetitorPlayers()
        local murdererPositions = Hub.CoinFarm.GetMurdererPositions()
        local mySpeed = Hub.CoinFarm.speed or 28

        local char = localPlayer and localPlayer.Character
        local myRoot = char and char:FindFirstChild("HumanoidRootPart")
        local distToCurrent = (myRoot and (myRoot.Position - pos).Magnitude) or 0

        for _, cand in ipairs(candidates) do
            local totalDist = cand.dist + distToCurrent
            if
                not Hub.CoinFarm.IsCoinContested(cand.coin.Position, totalDist, competitors, murdererPositions, mySpeed)
            then
                return cand.coin
            end
        end

        return candidates[1].coin
    end

    Hub.CoinFarm.MoveToCoin = function(arg, arg2, arg3)
        local mode = Hub.CoinFarm.mode
        local position = Hub.CoinFarm.position
        local movementMode = Hub.CoinFarm.movementMode or "Stop and Go"
        local isContinuous = movementMode == "Continuous"
        local escapeUnderActive = Hub.CoinFarm.escapeCoin == arg3
        local str = escapeUnderActive and "Under" or position
        Hub.CoinFarm.escapeUnderActive = escapeUnderActive
        local position2 = arg2.Position
        local v8 = Hub.CoinFarm.GetTargetPosition(arg, arg2, arg3, str)
        local magnitude = (v8 - position2).Magnitude
        local speed = Hub.CoinFarm.speed or 28
        local n2 = math.max(magnitude / math.max(1, speed), 0.01)

        if isContinuous and not Hub.CoinFarm.nextCoin then
            Hub.CoinFarm.nextCoin = Hub.CoinFarm.PrecalculateNextCoin(arg3, arg3)
        end

        local hum = arg and arg:FindFirstChildOfClass("Humanoid")

        local function finishTravel(ok, timedOut)
            if arg2 and arg2.Parent then
                arg2.AssemblyLinearVelocity = Vector3.zero
                arg2.AssemblyAngularVelocity = Vector3.zero
            end
            if str == "Under" then
                Hub.CoinFarm.ReleaseTravelNoclip(false)
                Hub.CoinFarm.EnableUnder(arg, ok, escapeUnderActive)
            elseif ok then
                Hub.CoinFarm.EnforceTravelNoclip(arg, Hub.CoinFarm.GetTravelCFrame(v8, false))
            else
                Hub.CoinFarm._travelHoldCFrame = nil
                if timedOut and arg3 then
                    Hub.CoinFarm.retryUntil[arg3] = os.clock() + 3.0
                end
                if
                    not Hub.CoinFarm.enabled
                    or not Hub.RoundState.active
                    or not arg
                    or not arg.Parent
                    or (hum and hum.Health <= 0)
                then
                    Hub.CoinFarm.ReleaseTravelNoclip(true)
                end
                if mode ~= "Tween" then
                    Hub.CoinFarm.DisableUnder()
                end
            end
            return ok
        end

        if str == "Under" or mode == "Tween" then
            Hub.CoinFarm.EnableUnder(arg, false, escapeUnderActive)
        else
            Hub.CoinFarm.EnforceTravelNoclip(arg, arg2 and arg2.CFrame)
        end

        if mode == "Tween" then
            Hub.CoinFarm.CancelTween()
            local targetCF = Hub.CoinFarm.GetTravelCFrame(v8, str == "Under")
            local tween = TweenService:Create(
                arg2,
                TweenInfo.new(n2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
                { CFrame = targetCF }
            )
            Hub.CoinFarm.activeTween = tween
            tween:Play()

            while tween.PlaybackState == Enum.PlaybackState.Playing do
                if not Hub.CoinFarm.IsTravelValid(arg2, arg3, mode, position) or Hub.CoinFarm.bagFull then
                    tween:Cancel()
                    break
                else
                    local v9 = Hub.CoinFarm.GetNearbyMurderer(arg2)

                    if v9 and Hub.CoinFarm.EscapeMurderer(arg2, v9) then
                        tween:Cancel()
                        Hub.CoinFarm.nextCoin = nil
                        break
                    else
                        if str == "Under" or mode == "Tween" then
                            Hub.CoinFarm.EnableUnder(arg, false, escapeUnderActive)
                        end

                        if Hub.CoinFarm.movementMode == "Continuous" then
                            local dist = (v8 - arg2.Position).Magnitude
                            if dist <= 4.0 then
                                Hub.CoinFarm.TouchCoin(arg, arg2, arg3, true)
                                Hub.CoinFarm.retryUntil[arg3] = os.clock() + 2.0
                                tween:Cancel()
                                if str == "Under" then
                                    Hub.CoinFarm.EnableUnder(arg, true, escapeUnderActive)
                                end
                                return true
                            end
                        end

                        RunService.Heartbeat:Wait()
                    end
                end
            end

            local flag7 = tween.PlaybackState == Enum.PlaybackState.Completed

            if Hub.CoinFarm.activeTween == tween then
                Hub.CoinFarm.activeTween = nil
            end

            pcall(function()
                tween:Destroy()
            end)

            if flag7 and str == "Under" then
                Hub.CoinFarm.EnableUnder(arg, true, escapeUnderActive)
            end

            return flag7
        end

        local now = os.clock()
        local v9 = now

        local curPos = arg2.Position
        local maxDeadline = now + math.max(n2, 0.25) + 3.0
        while Hub.CoinFarm.IsTravelValid(arg2, arg3, mode, position) and not Hub.CoinFarm.bagFull do
            local now2 = os.clock()
            if now2 > maxDeadline then
                return finishTravel(false, true)
            end

            if str == "Under" then
                Hub.CoinFarm.EnableUnder(arg, false, escapeUnderActive)
            else
                Hub.CoinFarm.EnforceTravelNoclip(arg)
            end

            local v10 = Hub.CoinFarm.GetNearbyMurderer(arg2)
            if v10 and Hub.CoinFarm.EscapeMurderer(arg2, v10) then
                Hub.CoinFarm.nextCoin = nil
                return finishTravel(false)
            end
            if (arg2.Position - curPos).Magnitude > 4 then
                curPos = arg2.Position
            end
            arg2.AssemblyLinearVelocity = Vector3.zero
            arg2.AssemblyAngularVelocity = Vector3.zero
            local dt = math.clamp(now2 - v9, 1 / 240, 1 / 30)
            local maxStep = speed * dt
            local toTarget = v8 - curPos
            local rem = toTarget.Magnitude
            local arrived = rem <= maxStep
            curPos = arrived and v8 or (curPos + toTarget.Unit * maxStep)

            local stepCF = Hub.CoinFarm.GetTravelCFrame(curPos, str == "Under")
            if str ~= "Under" then
                Hub.CoinFarm._travelHoldCFrame = stepCF
            end
            arg2.CFrame = stepCF
            arg2.AssemblyLinearVelocity = Vector3.zero
            arg2.AssemblyAngularVelocity = Vector3.zero

            if Hub.CoinFarm.movementMode == "Continuous" and (v8 - arg2.Position).Magnitude <= 4.0 then
                Hub.CoinFarm.TouchCoin(arg, arg2, arg3, true)
                Hub.CoinFarm.retryUntil[arg3] = os.clock() + 2.0
                return finishTravel(true)
            end

            if arrived then
                return finishTravel(true)
            end

            RunService.Heartbeat:Wait()
            v9 = now2
        end
        return finishTravel(false)
    end

    Hub.CoinFarm.LobbyFarmCycle = function(self)
        local coinFarm = Hub.CoinFarm
        if coinFarm.endRoundRunning or coinFarm.xpWaitRunning then
            return false
        end
        local character = localPlayer and localPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local rootPart = character and character:FindFirstChild("HumanoidRootPart")

        if not character or not humanoid or humanoid.Health <= 0 or not rootPart then
            coinFarm.CancelTween()
            coinFarm.ReleaseTravelNoclip(false)
            coinFarm.DisableUnder()
            coinFarm.currentCoin = nil
            coinFarm.SetPhase("Waiting for respawn")
            return false
        end

        coinFarm.UnequipWeapons()

        local lobbyCF = Hub.GetLobbyCFrame()

        local function setCharCanTouch(state)
            if not character or not character.Parent then
                return
            end
            for _, part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanTouch = state
                end
            end
        end

        local function returnToLobby()
            setCharCanTouch(false)
            coinFarm.DisableUnder()
            coinFarm.ReleaseTravelNoclip(true)
            if humanoid and humanoid.Parent then
                humanoid.PlatformStand = false
            end
            local cf = Hub.GetLobbyCFrame() or lobbyCF
            if cf and rootPart and rootPart.Parent then
                coinFarm:Teleport(cf)
                rootPart.AssemblyLinearVelocity = Vector3.zero
                rootPart.AssemblyAngularVelocity = Vector3.zero
            end
            setCharCanTouch(true)
            Hub.inLobby = true
        end

        if not coinFarm.bagFull then
            coinFarm.CheckBagFullGui()
        end
        if coinFarm.bagFull then
            coinFarm.CancelTween()
            returnToLobby()
            coinFarm.currentCoin = nil
            local xpHandled = type(coinFarm.StartXPFarmWait) == "function" and coinFarm.StartXPFarmWait()
            if not xpHandled then
                if coinFarm.endRoundEnabled then
                    coinFarm.SetPhase("Coin bag full")
                    coinFarm.StartEndRoundAction()
                else
                    coinFarm.ResetAfterBagFull()
                end
            end
            return false
        end

        if not coinFarm.IsLocalPlayerInRound() then
            coinFarm.ReleaseTravelNoclip(false)
            coinFarm.DisableUnder()
            if humanoid.PlatformStand then
                humanoid.PlatformStand = false
            end
            Hub.inLobby = true
            coinFarm.SetPhase("Waiting for round")
            return false
        end

        if not lobbyCF then
            coinFarm.SetPhase("Waiting for lobby")
            return false
        end

        if not Hub.inLobby or (rootPart.Position - lobbyCF.Position).Magnitude > 35 then
            coinFarm.SetPhase("ToLobby")
            returnToLobby()
            coinFarm.lastLobbyReturnAt = os.clock()
        end

        if not coinFarm.IndexMap() then
            coinFarm.SetPhase("Waiting for map")
            return false
        end

        local role = coinFarm.GetCachedRole(localPlayer)
        if not coinFarm.sheriffFlingCompleted and (role == "Murderer" or role == "Innocent") then
            coinFarm.StartRoundSheriffFling()
            if coinFarm.sheriffFlingRunning or coinFarm.sheriffFlingBlocking then
                return false
            end
        end

        local function canKeepRunning()
            return coinFarm.enabled
                and coinFarm.lobbyFarmEnabled
                and Hub.RoundState.active
                and not coinFarm.bagFull
                and not coinFarm.endRoundRunning
                and not coinFarm.xpWaitRunning
                and character.Parent ~= nil
                and rootPart.Parent ~= nil
                and humanoid.Health > 0
                and coinFarm.IsLocalPlayerInRound()
        end

        local lobbyDelay = 1.35
        local waitUntil = (coinFarm.lastLobbyReturnAt or 0) + lobbyDelay
        if os.clock() < waitUntil then
            coinFarm.SetPhase("ToLobby")
            while canKeepRunning() and os.clock() < waitUntil do
                if not coinFarm.bagFull then
                    coinFarm.CheckBagFullGui()
                end
                if coinFarm.bagFull then
                    break
                end
                task.wait(0.05)
            end
            if not canKeepRunning() or coinFarm.bagFull then
                return false
            end
        end

        local function isCoinNearMurderer(cPos)
            if typeof(coinFarm.GetMurdererPositions) == "function" then
                for _, mPos in ipairs(coinFarm.GetMurdererPositions()) do
                    if (mPos - cPos).Magnitude < 24 then
                        return true
                    end
                end
            end
            local mRoot = (typeof(coinFarm.GetMurdererRoot) == "function" and coinFarm.GetMurdererRoot(cPos))
                or (typeof(coinFarm.GetNearbyMurderer) == "function" and coinFarm.GetNearbyMurderer(rootPart))
            if mRoot and (mRoot.Position - cPos).Magnitude < 24 then
                return true
            end
            return false
        end

        local refPos = coinFarm.lastLobbyCoinPos or rootPart
        local targetCoin = coinFarm.currentCoin
        if
            not targetCoin
            or not targetCoin.Parent
            or not coinFarm.coins[targetCoin]
            or not coinFarm.IsCoinAvailable(targetCoin)
        then
            targetCoin = coinFarm.GetNearestCoin(refPos)
            coinFarm.currentCoin = targetCoin
        end

        local pickAttempts = 0
        while targetCoin and targetCoin.Parent and isCoinNearMurderer(targetCoin.Position) and pickAttempts < 6 do
            pickAttempts += 1
            coinFarm.retryUntil[targetCoin] = os.clock() + 2.0
            coinFarm.currentCoin = nil
            targetCoin = coinFarm.GetNearestCoin(refPos)
            coinFarm.currentCoin = targetCoin
        end

        if not targetCoin or not targetCoin.Parent or not coinFarm.IsCoinAvailable(targetCoin) then
            coinFarm.currentCoin = nil
            coinFarm.SetPhase("Waiting for coin")
            return false
        end

        coinFarm.ranThisRound = true
        local coinPos = targetCoin.Position
        local coinCF = CFrame.new(coinPos)

        setCharCanTouch(false)
        pcall(function()
            targetCoin.CanTouch = false
        end)
        coinFarm.EnforceTravelNoclip(character)
        humanoid.PlatformStand = true
        coinFarm.SetPhase("ToCoin")
        Hub.inLobby = false
        coinFarm:Teleport(coinCF)

        local settleEnd = os.clock() + 0.48
        local settleFrames = 0
        while
            canKeepRunning()
            and os.clock() < settleEnd
            and settleFrames < 32
            and targetCoin.Parent
            and coinFarm.IsCoinAvailable(targetCoin)
        do
            settleFrames += 1
            coinFarm.CheckBagFullGui()
            if coinFarm.bagFull or isCoinNearMurderer(coinPos) then
                break
            end
            humanoid.PlatformStand = true
            rootPart.AssemblyLinearVelocity = Vector3.zero
            rootPart.AssemblyAngularVelocity = Vector3.zero
            rootPart.CFrame = coinCF
            RunService.Heartbeat:Wait()
        end

        if
            canKeepRunning()
            and not coinFarm.bagFull
            and targetCoin.Parent
            and coinFarm.IsCoinAvailable(targetCoin)
            and not isCoinNearMurderer(coinPos)
        then
            coinFarm.SetPhase("TouchCoin")
            pcall(function()
                rootPart.CanTouch = true
                targetCoin.CanTouch = true
            end)
            coinFarm.TouchCoin(character, rootPart, targetCoin, true)
            local waitEnd = os.clock() + 0.45
            local waitFrames = 0
            local retouched = false
            local touchStart = os.clock()
            while
                canKeepRunning()
                and os.clock() < waitEnd
                and waitFrames < 30
                and targetCoin.Parent
                and coinFarm.IsCoinAvailable(targetCoin)
            do
                waitFrames += 1
                coinFarm.CheckBagFullGui()
                if coinFarm.bagFull or isCoinNearMurderer(rootPart.Position) then
                    break
                end
                humanoid.PlatformStand = true
                rootPart.AssemblyLinearVelocity = Vector3.zero
                rootPart.AssemblyAngularVelocity = Vector3.zero
                rootPart.CFrame = coinCF
                if not retouched and (os.clock() - touchStart >= 0.2 or waitFrames >= 12) then
                    retouched = true
                    coinFarm.TouchCoin(character, rootPart, targetCoin, true)
                end
                RunService.Heartbeat:Wait()
            end
        end

        setCharCanTouch(false)
        if targetCoin and targetCoin.Parent then
            pcall(function()
                targetCoin.CanTouch = false
            end)
        end
        if rootPart.Parent then
            for _ = 1, 2 do
                rootPart.AssemblyLinearVelocity = Vector3.zero
                rootPart.AssemblyAngularVelocity = Vector3.zero
                rootPart.CFrame = coinCF
                RunService.Heartbeat:Wait()
            end
        end

        if not targetCoin.Parent or not coinFarm.IsCoinAvailable(targetCoin) then
            coinFarm.lastLobbyCoinPos = coinPos
            coinFarm.MarkCurrentCollected()
        else
            if targetCoin.Parent then
                pcall(function()
                    targetCoin.CanTouch = true
                end)
            end
            coinFarm.retryUntil[targetCoin] = os.clock() + 2.0
            coinFarm.currentCoin = nil
        end

        coinFarm.SetPhase("ToLobby")
        returnToLobby()
        coinFarm.lastLobbyReturnAt = os.clock()
        coinFarm.RefreshStats()

        return true
    end

    Hub.CoinFarm.StealthFarmCycle = function(self)
        local coinFarm = Hub.CoinFarm
        if coinFarm.endRoundRunning or coinFarm.xpWaitRunning then
            return false
        end
        if os.clock() < (coinFarm.manualTeleportPauseUntil or 0) then
            return false
        end

        local character = localPlayer and localPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local rootPart = character and character:FindFirstChild("HumanoidRootPart")

        if not character or not humanoid or humanoid.Health <= 0 or not rootPart then
            coinFarm.CancelTween()
            coinFarm.ReleaseTravelNoclip(false)
            coinFarm.DisableUnder()
            coinFarm.currentCoin = nil
            coinFarm.SetPhase("Waiting for respawn")
            return false
        end

        coinFarm.UnequipWeapons()

        if not coinFarm.bagFull then
            coinFarm.CheckBagFullGui()
        end
        if coinFarm.bagFull then
            coinFarm.CancelTween()
            coinFarm.LeaveUnderSafely(nil, true)
            coinFarm.ReleaseTravelNoclip(true)
            coinFarm.currentCoin = nil
            local xpHandled = type(coinFarm.StartXPFarmWait) == "function" and coinFarm.StartXPFarmWait()
            if not xpHandled then
                if coinFarm.endRoundEnabled then
                    coinFarm.SetPhase("Coin bag full")
                    coinFarm.StartEndRoundAction()
                else
                    coinFarm.ResetAfterBagFull()
                end
            end
            return false
        end

        if not coinFarm.IsLocalPlayerInRound() then
            coinFarm.CancelTween()
            coinFarm.ReleaseTravelNoclip(false)
            coinFarm.DisableUnder()
            if humanoid.PlatformStand then
                humanoid.PlatformStand = false
            end
            coinFarm.SetPhase("Waiting for round")
            return false
        end

        if not coinFarm.IndexMap() then
            coinFarm.SetPhase("Waiting for map")
            return false
        end

        local role = coinFarm.GetCachedRole(localPlayer)
        if not coinFarm.sheriffFlingCompleted and (role == "Murderer" or role == "Innocent") then
            coinFarm.StartRoundSheriffFling()
            if coinFarm.sheriffFlingRunning or coinFarm.sheriffFlingBlocking then
                return false
            end
        end

        local map = coinFarm.indexedMap or Hub.RoundState.currentMapInstance or coinFarm.ResolveMap()
        if not coinFarm.stealthAnchorPos or coinFarm.stealthAnchorMap ~= map then
            local xzPos, floorY, fallenHeight = coinFarm.GetPlayableFloorAnchor(map)
            local anchorY = math.max(floorY - 11.5, fallenHeight + 35)
            coinFarm.stealthAnchorPos = Vector3.new(xzPos.X, anchorY, xzPos.Z)
            coinFarm.stealthAnchorMap = map
        end

        local anchorPos = coinFarm.stealthAnchorPos
        local anchorCF = CFrame.new(anchorPos) * CFrame.Angles(math.rad(90), 0, 0)

        local function canKeepRunning()
            return ctx.foxnameMM2Runtime.alive
                and not ctx.isTerminated
                and coinFarm.enabled
                and coinFarm.mode == "Stealth"
                and Hub.RoundState.active
                and not coinFarm.bagFull
                and not coinFarm.endRoundRunning
                and not coinFarm.xpWaitRunning
                and not coinFarm.sheriffFlingRunning
                and not coinFarm.sheriffFlingBlocking
                and not Hub.FlingActive
                and os.clock() >= (coinFarm.manualTeleportPauseUntil or 0)
                and character.Parent ~= nil
                and rootPart.Parent ~= nil
                and humanoid.Health > 0
                and coinFarm.IsLocalPlayerInRound()
        end

        local function isCoinNearMurderer(cPos)
            if typeof(coinFarm.GetMurdererPositions) == "function" then
                for _, mPos in ipairs(coinFarm.GetMurdererPositions()) do
                    if (mPos - cPos).Magnitude < 24 then
                        return true
                    end
                end
            end
            local mRoot = (typeof(coinFarm.GetMurdererRoot) == "function" and coinFarm.GetMurdererRoot(cPos))
                or (typeof(coinFarm.GetNearbyMurderer) == "function" and coinFarm.GetNearbyMurderer(rootPart))
            if mRoot and (mRoot.Position - cPos).Magnitude < 24 then
                return true
            end
            return false
        end

        local function applyStealthPhysics()
            for _, part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    part.CanCollide = false
                end
            end
            if humanoid.Parent and not humanoid.PlatformStand then
                humanoid.PlatformStand = true
            end
            rootPart.AssemblyLinearVelocity = Vector3.zero
            rootPart.AssemblyAngularVelocity = Vector3.zero
        end

        local function tweenToCFrame(goalCF, duration, checkCoin)
            coinFarm.CancelTween()
            local tween = TweenService:Create(
                rootPart,
                TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                { CFrame = goalCF }
            )
            coinFarm.activeTween = tween
            tween:Play()
            while tween.PlaybackState == Enum.PlaybackState.Playing do
                if not canKeepRunning() then
                    tween:Cancel()
                    break
                end
                if
                    checkCoin
                    and (
                        not checkCoin.Parent
                        or not coinFarm.IsCoinAvailable(checkCoin)
                        or isCoinNearMurderer(checkCoin.Position)
                    )
                then
                    tween:Cancel()
                    break
                end
                applyStealthPhysics()
                RunService.Heartbeat:Wait()
            end
            local completed = tween.PlaybackState == Enum.PlaybackState.Completed
            if coinFarm.activeTween == tween then
                coinFarm.activeTween = nil
            end
            pcall(function()
                tween:Destroy()
            end)
            if rootPart.Parent then
                rootPart.AssemblyLinearVelocity = Vector3.zero
                rootPart.AssemblyAngularVelocity = Vector3.zero
            end
            return completed
        end

        coinFarm.EnableUnder(character, false, false)
        applyStealthPhysics()

        if (rootPart.Position - anchorPos).Magnitude > 3 then
            coinFarm.SetPhase("Hiding under map")
            tweenToCFrame(anchorCF, 0.3, nil)
            if canKeepRunning() and rootPart.Parent then
                rootPart.CFrame = anchorCF
            end
            coinFarm.lastStealthReturnAt = os.clock()
        end

        local anchorDelay = 1.15
        local waitUntil = (coinFarm.lastStealthReturnAt or 0) + anchorDelay
        if os.clock() < waitUntil then
            coinFarm.SetPhase("Waiting under map")
            while canKeepRunning() and os.clock() < waitUntil do
                if not coinFarm.bagFull then
                    coinFarm.CheckBagFullGui()
                end
                if coinFarm.bagFull then
                    break
                end
                applyStealthPhysics()
                rootPart.CFrame = anchorCF
                RunService.Heartbeat:Wait()
            end
            if not canKeepRunning() or coinFarm.bagFull then
                return false
            end
        end

        local targetCoin = coinFarm.currentCoin
        if
            not targetCoin
            or not targetCoin.Parent
            or not coinFarm.coins[targetCoin]
            or not coinFarm.IsCoinAvailable(targetCoin)
        then
            targetCoin = coinFarm.GetNearestCoin(anchorPos)
            coinFarm.currentCoin = targetCoin
        end

        local pickAttempts = 0
        while targetCoin and targetCoin.Parent and isCoinNearMurderer(targetCoin.Position) and pickAttempts < 6 do
            pickAttempts += 1
            coinFarm.retryUntil[targetCoin] = os.clock() + 2.0
            coinFarm.currentCoin = nil
            targetCoin = coinFarm.GetNearestCoin(anchorPos)
            coinFarm.currentCoin = targetCoin
        end

        if not targetCoin or not targetCoin.Parent or not coinFarm.IsCoinAvailable(targetCoin) then
            coinFarm.currentCoin = nil
            coinFarm.SetPhase("Waiting for coin")
            applyStealthPhysics()
            rootPart.CFrame = anchorCF
            return false
        end

        coinFarm.ranThisRound = true
        local coinPos = targetCoin.Position
        local peekCF = CFrame.new(coinPos.X, coinPos.Y - 5.4, coinPos.Z)

        coinFarm.SetPhase("Farming")
        local reached = tweenToCFrame(peekCF, 0.38, targetCoin)

        if
            reached
            and canKeepRunning()
            and not coinFarm.bagFull
            and targetCoin.Parent
            and coinFarm.IsCoinAvailable(targetCoin)
            and not isCoinNearMurderer(coinPos)
        then
            rootPart.CFrame = peekCF
            coinFarm.TouchCoin(character, rootPart, targetCoin, true)
            local dwellEnd = os.clock() + 0.35
            local retouched = false
            local dwellStart = os.clock()
            while
                canKeepRunning()
                and os.clock() < dwellEnd
                and targetCoin.Parent
                and coinFarm.IsCoinAvailable(targetCoin)
            do
                coinFarm.CheckBagFullGui()
                if coinFarm.bagFull or isCoinNearMurderer(coinPos) then
                    break
                end
                applyStealthPhysics()
                rootPart.CFrame = peekCF
                if not retouched and os.clock() - dwellStart >= 0.16 then
                    retouched = true
                    coinFarm.TouchCoin(character, rootPart, targetCoin, true)
                end
                RunService.Heartbeat:Wait()
            end
        end

        if not targetCoin.Parent or not coinFarm.IsCoinAvailable(targetCoin) then
            coinFarm.MarkCurrentCollected()
        else
            coinFarm.retryUntil[targetCoin] = os.clock() + 2.0
            coinFarm.currentCoin = nil
        end

        if canKeepRunning() then
            coinFarm.SetPhase("Hiding under map")
            tweenToCFrame(anchorCF, 0.3, nil)
            if canKeepRunning() and rootPart.Parent then
                applyStealthPhysics()
                rootPart.CFrame = anchorCF
            end
            coinFarm.lastStealthReturnAt = os.clock()
        end

        coinFarm.RefreshStats()
        return true
    end
end
