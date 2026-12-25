return function(ctx)
    local Hub = ctx.Hub
    local RunService = ctx.RunService
    local localPlayer = ctx.localPlayer
    local END_ROUND_CLEAR_OFFSETS = {
        Vector3.new(0, 1.5, 8.5),
        Vector3.new(8.5, 1.5, 0),
        Vector3.new(-8.5, 1.5, 0),
        Vector3.new(0, 1.5, -8.5),
        Vector3.new(6, 1.5, 6),
        Vector3.new(-6, 1.5, 6),
        Vector3.new(6, 1.5, -6),
        Vector3.new(-6, 1.5, -6),
        Vector3.new(0, 6.5, 4.5),
        Vector3.new(0, 1.5, 6),
    }

    local function raycastClear(origin, dir, extraIgnore)
        if dir.Magnitude < 1e-3 then
            return true
        end
        if type(Hub.CoinFarm.RaycastWeapon) == "function" then
            return Hub.CoinFarm.RaycastWeapon(origin, dir, extraIgnore) == nil
        end
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        rp.FilterDescendantsInstances = extraIgnore
        local hit = workspace:Raycast(origin, dir, rp)
        return not hit or (hit.Instance and hit.Instance.Transparency >= 0.99)
    end

    local function findClearShotCF(char, murdRoot)
        local extraIgnore = { char, murdRoot.Parent }
        for _, off in ipairs(END_ROUND_CLEAR_OFFSETS) do
            local candPos = murdRoot.Position + off
            local candCF = CFrame.lookAt(candPos, murdRoot.Position)
            local candHead = candCF:PointToWorldSpace(Vector3.new(0, 1.5, 0))
            local candMuzzle = candCF:PointToWorldSpace(Vector3.new(1.4, 1.25, -3.45))
            if
                raycastClear(murdRoot.Position, candPos - murdRoot.Position, extraIgnore)
                and raycastClear(candHead, candMuzzle - candHead, extraIgnore)
                and raycastClear(candMuzzle, murdRoot.Position - candMuzzle, extraIgnore)
            then
                return candCF
            end
        end
        return nil
    end

    local function toSafezone(fallbackCF)
        if type(Hub.CoinFarm.TeleportToSafezone) == "function" and Hub.CoinFarm.TeleportToSafezone() then
            return
        end
        local char = localPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if fallbackCF and hrp and hrp.Parent then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            char:PivotTo(fallbackCF)
            hrp.CFrame = fallbackCF
        end
    end

    local function handleDeadEndRoundPlayer(endRoundGeneration)
        local char = localPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if char and hum and hum.Health > 0 then
            return false
        end
        if Hub.CoinFarm.endRoundGeneration == endRoundGeneration then
            Hub.CoinFarm.endRoundRunning = false
        end
        Hub.CoinFarm.endRoundDeathRequested = true
        Hub.CoinFarm.QueueEndRoundAfterRespawn()
        return true
    end

    local function waitEndRound(endRoundGeneration, shootState, duration)
        local waitUntil = os.clock() + duration
        while
            os.clock() < waitUntil
            and Hub.RoundState.active
            and Hub.CoinFarm.enabled
            and Hub.CoinFarm.endRoundGeneration == endRoundGeneration
        do
            if not Hub.CoinFarm.GetMurdererRoot() then
                shootState.completed = true
                return true
            end
            task.wait(0.1)
        end
        return shootState.completed
    end

    local function equipGunInSafezone()
        local gun = type(Hub.CoinFarm.FindLocalGun) == "function" and Hub.CoinFarm.FindLocalGun()
        local char = localPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if gun and char and hum and gun.Parent ~= char then
            hum:EquipTool(gun)
            RunService.Heartbeat:Wait()
            task.wait(0.05)
        end
    end

    local function tryEndRoundShoot(endRoundGeneration, shootState, attemptIdx)
        if type(Hub.CoinFarm.shootMurderer) ~= "function" then
            return false
        end
        toSafezone()
        if attemptIdx > 1 and shootState.lastShotAt > 0 then
            local reloadWindow = math.max((Hub.AutoShootState and Hub.AutoShootState.tapWindow) or 2.25, 2.25)
            local remaining = reloadWindow - (os.clock() - shootState.lastShotAt)
            if remaining > 0 and waitEndRound(endRoundGeneration, shootState, remaining) then
                return true
            end
        end
        if
            not Hub.RoundState.active
            or not Hub.CoinFarm.enabled
            or Hub.CoinFarm.endRoundGeneration ~= endRoundGeneration
        then
            return false
        end
        if not Hub.CoinFarm.GetMurdererRoot() then
            shootState.completed = true
            return true
        end

        local useNormal = attemptIdx >= 3
        local shootOpts = {
            ignoreCooldown = true,
            targetPart = attemptIdx % 2 == 1 and "HumanoidRootPart" or "Head",
            mode = useNormal and "Normal" or "Behind Walls",
        }
        local prevCF = nil
        local char = localPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if useNormal and char and hrp then
            equipGunInSafezone()
            char = localPlayer.Character
            hrp = char and char:FindFirstChild("HumanoidRootPart")
            local murdRoot = hrp and Hub.CoinFarm.GetMurdererRoot(hrp.Position)
            local clearCF = murdRoot and findClearShotCF(char, murdRoot)
            if clearCF and hrp then
                prevCF = hrp.CFrame
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                char:PivotTo(clearCF)
                hrp.CFrame = clearCF
                RunService.Heartbeat:Wait()
                RunService.Heartbeat:Wait()
                if
                    not Hub.RoundState.active
                    or not Hub.CoinFarm.enabled
                    or Hub.CoinFarm.endRoundGeneration ~= endRoundGeneration
                then
                    toSafezone(prevCF)
                    return false
                end
                local freshMurd = Hub.CoinFarm.GetMurdererRoot(hrp.Position)
                if freshMurd and (freshMurd.Position - hrp.Position).Magnitude > 0.5 then
                    hrp.CFrame = CFrame.lookAt(hrp.Position, freshMurd.Position)
                end
            else
                shootOpts.mode = "Behind Walls"
            end
        end

        local fired = Hub.CoinFarm.shootMurderer(endRoundGeneration, shootOpts) == true
        if prevCF then
            RunService.Heartbeat:Wait()
            toSafezone(prevCF)
        end
        if not fired then
            return false
        end
        shootState.lastShotAt = os.clock()
        return waitEndRound(endRoundGeneration, shootState, 0.9)
    end

    Hub.CoinFarm.StartEndRoundAction = function()
        if
            not Hub.CoinFarm.endRoundEnabled
            or not Hub.CoinFarm.enabled
            or not Hub.CoinFarm.bagFull and not Hub.CoinFarm.endRoundDeathRequested
            or Hub.CoinFarm.endRoundRunning
            or Hub.CoinFarm.endRoundCompleted
            or Hub.CoinFarm.xpWaitRunning
            or not Hub.RoundState.active
        then
            return false
        end
        if type(Hub.RoleState.cache) ~= "table" or next(Hub.RoleState.cache) == nil then
            Hub.RoleState.Sync(false)
        end
        local str = Hub.CoinFarm.GetCachedRole(localPlayer)

        if str == nil then
            local character_ = localPlayer.Character
            local backpack = localPlayer:FindFirstChildOfClass("Backpack")

            if
                character_
                    and (character_:FindFirstChild("Knife") or character_:FindFirstChild("ZombieKnife") or character_:FindFirstChild(
                        "Claws"
                    ))
                or backpack
                    and (backpack:FindFirstChild("Knife") or backpack:FindFirstChild("ZombieKnife") or backpack:FindFirstChild(
                        "Claws"
                    ))
            then
                str = "Murderer"
            elseif type(Hub.CoinFarm.FindLocalGun) == "function" and Hub.CoinFarm.FindLocalGun() then
                str = "Hero"
            else
                str = "Innocent"
            end
        end

        local mode = Hub.CoinFarm.endRoundMode or "Normal (shooting)"
        local flag7 = not Hub.CoinFarm.endRoundDeathRequested and (str == "Sheriff" or str == "Hero")
        Hub.CoinFarm.endRoundRunning = true
        local coinFarm = Hub.CoinFarm
        coinFarm.endRoundGeneration = coinFarm.endRoundGeneration + 1
        local endRoundGeneration = Hub.CoinFarm.endRoundGeneration

        if mode == "Fling All" then
            Hub.CoinFarm.SetPhase("Ending round: Fling All")
        elseif mode == "Fling Murderer" then
            Hub.CoinFarm.SetPhase("Ending round: Fling Murderer")
        elseif mode == "Shoot only if Gun Dropped" then
            Hub.CoinFarm.SetPhase("Ending round: Shoot Dropped Gun")
        elseif (str == "Murderer" or str == "Zombie") and not Hub.CoinFarm.endRoundDeathRequested then
            Hub.CoinFarm.SetPhase("Ending round: Knife Aura")
        elseif flag7 then
            Hub.CoinFarm.SetPhase("Ending round: Auto Shoot")
        else
            Hub.CoinFarm.SetPhase("Ending round: Normal")
        end

        task.spawn(function()
            local shootState = { completed = false, lastShotAt = 0 }

            if
                (str == "Murderer" or str == "Zombie")
                and not Hub.CoinFarm.endRoundDeathRequested
                and mode ~= "Fling All"
            then
                local runKnifeAura = Hub.CoinFarm.runKnifeAura
                local n2 = 0

                while true do
                    local flag8 = n2 < 8
                        and Hub.CoinFarm.enabled
                        and Hub.CoinFarm.endRoundEnabled
                        and Hub.RoundState.active
                        and Hub.CoinFarm.endRoundGeneration == endRoundGeneration
                    shootState.completed = false

                    if flag8 then
                        n2 += 1

                        if type(runKnifeAura) == "function" and runKnifeAura(endRoundGeneration) == true then
                            shootState.completed = true
                            break
                        else
                            task.wait(0.25)
                            continue
                        end
                    end

                    break
                end
            elseif mode == "Fling All" then
                if handleDeadEndRoundPlayer(endRoundGeneration) then
                    return
                end
                if type(Hub.CoinFarm.flingAll) == "function" then
                    shootState.completed = Hub.CoinFarm.flingAll() == true
                end
            elseif mode == "Fling Murderer" then
                local n2 = 0
                while
                    n2 < 3
                    and Hub.CoinFarm.enabled
                    and Hub.CoinFarm.endRoundEnabled
                    and Hub.RoundState.active
                    and Hub.CoinFarm.endRoundGeneration == endRoundGeneration
                do
                    if handleDeadEndRoundPlayer(endRoundGeneration) then
                        return
                    end
                    n2 += 1
                    Hub.CoinFarm.SetPhase("Ending round: Fling Murderer")
                    if type(Hub.CoinFarm.flingMurderer) == "function" and Hub.CoinFarm.flingMurderer() == true then
                        shootState.completed = true
                        break
                    end
                    task.wait(0.4)
                end
            elseif mode == "Shoot only if Gun Dropped" then
                local waitTicks = 0
                local shotAttempt = 0
                while
                    shotAttempt < 8
                    and waitTicks < 100
                    and Hub.CoinFarm.enabled
                    and Hub.CoinFarm.endRoundEnabled
                    and Hub.RoundState.active
                    and Hub.CoinFarm.endRoundGeneration == endRoundGeneration
                do
                    if handleDeadEndRoundPlayer(endRoundGeneration) then
                        return
                    end
                    waitTicks += 1
                    local role = Hub.CoinFarm.GetCachedRole(localPlayer)
                    local hasGun = type(Hub.CoinFarm.FindLocalGun) == "function" and Hub.CoinFarm.FindLocalGun() ~= nil
                    if role ~= "Hero" and not hasGun then
                        local gunDrop = workspace:FindFirstChild("GunDrop")
                        if gunDrop and gunDrop:IsA("BasePart") and type(Hub.TakeDroppedGunOnce) == "function" then
                            Hub.CoinFarm.SetPhase("Ending round: Grabbing Dropped Gun")
                            Hub.TakeDroppedGunOnce(true)
                            task.wait(0.35)
                            toSafezone()
                            role = Hub.CoinFarm.GetCachedRole(localPlayer)
                            hasGun = type(Hub.CoinFarm.FindLocalGun) == "function"
                                and Hub.CoinFarm.FindLocalGun() ~= nil
                        end
                    end
                    if role == "Hero" or hasGun then
                        shotAttempt += 1
                        Hub.CoinFarm.SetPhase("Ending round: Auto Shoot (Hero)")
                        if tryEndRoundShoot(endRoundGeneration, shootState, shotAttempt) then
                            break
                        end
                        task.wait(0.2)
                    else
                        toSafezone()
                        Hub.CoinFarm.SetPhase("Ending round: Gun Not Dropped (Suppressed)")
                        task.wait(0.6)
                    end
                end
            else
                task.wait(0.12)
                local n2 = 0
                while
                    n2 < 8
                    and Hub.CoinFarm.enabled
                    and Hub.CoinFarm.endRoundEnabled
                    and Hub.RoundState.active
                    and Hub.CoinFarm.endRoundGeneration == endRoundGeneration
                do
                    shootState.completed = false
                    if handleDeadEndRoundPlayer(endRoundGeneration) then
                        return
                    end

                    n2 += 1
                    local role = Hub.CoinFarm.GetCachedRole(localPlayer)
                    local hasGun = type(Hub.CoinFarm.FindLocalGun) == "function" and Hub.CoinFarm.FindLocalGun() ~= nil
                    local canShoot = not Hub.CoinFarm.endRoundDeathRequested
                        and (role == "Sheriff" or role == "Hero" or hasGun)

                    if not canShoot and not Hub.CoinFarm.endRoundDeathRequested then
                        local gunDrop = workspace:FindFirstChild("GunDrop")
                        if gunDrop and gunDrop:IsA("BasePart") and type(Hub.TakeDroppedGunOnce) == "function" then
                            Hub.CoinFarm.SetPhase("Ending round: Grabbing Dropped Gun")
                            Hub.TakeDroppedGunOnce(true)
                            task.wait(0.35)
                            toSafezone()
                            role = Hub.CoinFarm.GetCachedRole(localPlayer)
                            hasGun = type(Hub.CoinFarm.FindLocalGun) == "function"
                                and Hub.CoinFarm.FindLocalGun() ~= nil
                            canShoot = role == "Hero" or role == "Sheriff" or hasGun
                        end
                    end

                    if canShoot and n2 <= 5 then
                        Hub.CoinFarm.SetPhase("Ending round: Auto Shoot")
                        if tryEndRoundShoot(endRoundGeneration, shootState, n2) then
                            break
                        end
                    elseif not canShoot or n2 > 5 then
                        Hub.CoinFarm.SetPhase("Ending round: Fling Murderer")
                        if type(Hub.CoinFarm.flingMurderer) == "function" and Hub.CoinFarm.flingMurderer() == true then
                            shootState.completed = true
                            break
                        end
                    end

                    task.wait(canShoot and n2 <= 5 and 0.15 or 0.5)
                end
            end

            if Hub.CoinFarm.endRoundGeneration == endRoundGeneration then
                Hub.CoinFarm.endRoundRunning = false
                Hub.CoinFarm.endRoundCompleted = shootState.completed
            end
        end)

        return true
    end

    Hub.CoinFarm.QueueEndRoundAfterRespawn = function()
        if
            Hub.CoinFarm.endRoundRespawnRetryRunning
            or not Hub.CoinFarm.enabled
            or not Hub.CoinFarm.endRoundEnabled
            or not Hub.RoundState.active
        then
            return false
        end
        Hub.CoinFarm.CancelXPFarmWait()
        local coinFarm = Hub.CoinFarm
        coinFarm.endRoundGeneration = coinFarm.endRoundGeneration + 1
        Hub.CoinFarm.endRoundRunning = false
        Hub.CoinFarm.endRoundCompleted = false
        Hub.CoinFarm.endRoundRespawnRetryRunning = true
        local coinFarm2 = Hub.CoinFarm
        coinFarm2.endRoundRespawnRetryGeneration = coinFarm2.endRoundRespawnRetryGeneration + 1
        local endRoundRespawnRetryGeneration = Hub.CoinFarm.endRoundRespawnRetryGeneration
        local character_ = localPlayer.Character
        Hub.CoinFarm.SetPhase("Waiting for respawn to fling Murderer")

        task.spawn(function()
            local exitTo = nil

            while true do
                if
                    ctx.foxnameMM2Runtime.alive
                    and not ctx.isTerminated
                    and Hub.CoinFarm.enabled
                    and Hub.CoinFarm.endRoundEnabled
                    and Hub.RoundState.active
                    and Hub.CoinFarm.endRoundRespawnRetryGeneration == endRoundRespawnRetryGeneration
                then
                    local character_2 = localPlayer.Character
                    local humanoid = character_2 and character_2:FindFirstChildOfClass("Humanoid")
                    local humanoidRootPart = character_2 and character_2:FindFirstChild("HumanoidRootPart")
                    if
                        not (
                            character_2
                            and character_2 ~= character_
                            and character_2:IsDescendantOf(workspace)
                            and humanoid
                            and humanoid.Health > 0
                            and humanoidRootPart
                        )
                    then
                        task.wait(0.1)
                        continue
                    end
                else
                    exitTo = 1
                    break
                end

                break
            end

            if exitTo ~= 1 then
                task.wait(0.2)

                if Hub.CoinFarm.endRoundRespawnRetryGeneration == endRoundRespawnRetryGeneration then
                    Hub.CoinFarm.endRoundRespawnRetryRunning = false
                    Hub.CoinFarm.endRoundCompleted = false
                    Hub.CoinFarm.StartEndRoundAction()
                    return
                end
            end

            if Hub.CoinFarm.endRoundRespawnRetryGeneration == endRoundRespawnRetryGeneration then
                Hub.CoinFarm.endRoundRespawnRetryRunning = false
            end
        end)

        return true
    end

    Hub.CoinFarm.OnPlayerDataChanged = function()
        local cache = Hub.RoleState.cache
        local flag7 = type(cache) == "table"
                and (cache[localPlayer.Name] or cache[tostring(localPlayer.UserId)] or cache[localPlayer.UserId])
            or nil
        local lastLocalDead = type(flag7) == "table" and flag7.Dead == true

        if
            lastLocalDead
            and not Hub.CoinFarm.lastLocalDead
            and Hub.CoinFarm.enabled
            and Hub.CoinFarm.endRoundEnabled
            and Hub.CoinFarm.ranThisRound
            and flag7.Role ~= "Murderer"
            and flag7.Role ~= "Zombie"
        then
            Hub.CoinFarm.endRoundDeathRequested = true
            Hub.CoinFarm.QueueEndRoundAfterRespawn()
        end

        Hub.CoinFarm.lastLocalDead = lastLocalDead
        Hub.CoinFarm.StartRoundSheriffFling()
    end

    Hub.CoinFarm.StartRoundSheriffFling = function()
        if type(Hub.RoleState.cache) ~= "table" or next(Hub.RoleState.cache) == nil then
            Hub.RoleState.Sync(false)
        end
        local v8 = Hub.CoinFarm.GetCachedRole(localPlayer)
        if
            Hub.CoinFarm.sheriffFlingRunning
            or Hub.CoinFarm.sheriffFlingCompleted
            or Hub.CoinFarm.bagFull
            or Hub.CoinFarm.endRoundRunning
            or not Hub.CoinFarm.enabled
            or not Hub.RoundState.active
        then
            return false
        end
        if v8 ~= "Murderer" and v8 ~= "Innocent" then
            return false
        end
        Hub.CoinFarm.sheriffFlingRunning = true
        Hub.CoinFarm.sheriffFlingBlocking = true
        local endRoundGeneration = Hub.CoinFarm.endRoundGeneration

        task.spawn(function()
            local function fn12()
                local v9 = Hub.CoinFarm.GetCachedRole(localPlayer)
                return Hub.CoinFarm.enabled
                    and not Hub.CoinFarm.bagFull
                    and Hub.RoundState.active
                    and Hub.CoinFarm.endRoundGeneration == endRoundGeneration
                    and (v9 == "Murderer" or v9 == "Innocent")
            end

            local function fn13()
                local gunDrop = workspace:FindFirstChild("GunDrop")
                return gunDrop ~= nil and gunDrop:IsA("BasePart")
            end

            local deadline = os.clock() + 20
            local flag8 = false
            local attempts = 0

            while fn12() and os.clock() < deadline do
                if fn13() then
                    flag8 = true
                    break
                end

                local getSheriffFlingTarget = Hub.CoinFarm.getSheriffFlingTarget
                local sheriffTarget = type(getSheriffFlingTarget) == "function" and getSheriffFlingTarget() or nil
                if not sheriffTarget then
                    Hub.RoleState.Sync(false)
                    sheriffTarget = type(getSheriffFlingTarget) == "function" and getSheriffFlingTarget() or nil
                end

                if sheriffTarget and sheriffTarget ~= localPlayer then
                    local character_ = localPlayer.Character
                    local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
                    local hrp = character_ and character_:FindFirstChild("HumanoidRootPart")
                    local character_2 = sheriffTarget.Character
                    local humanoid2 = character_2 and character_2:FindFirstChildOfClass("Humanoid")
                    local humanoidRootPart = character_2 and character_2:FindFirstChild("HumanoidRootPart")

                    if
                        Hub.CoinFarm.IsLocalPlayerInRound()
                        and humanoid
                        and humanoid.Health > 0
                        and hrp
                        and character_2
                        and character_2:IsDescendantOf(workspace)
                        and humanoid2
                        and humanoid2.Health > 0
                        and humanoidRootPart
                        and fn12()
                    then
                        Hub.CoinFarm.CancelTween()
                        Hub.CoinFarm.currentCoin = nil
                        Hub.CoinFarm.LeaveUnderSafely(nil, true)
                        RunService.Heartbeat:Wait()
                        local flingSheriff = Hub.CoinFarm.flingSheriff

                        if type(flingSheriff) == "function" then
                            attempts += 1
                            local ok, result = pcall(flingSheriff, endRoundGeneration, sheriffTarget)
                            flag8 = ok and result == true
                            if flag8 or fn13() or attempts >= 2 then
                                break
                            end
                            task.wait(0.2)
                            continue
                        end
                        break
                    end
                end

                if
                    not Hub.RoundState.coinsReady
                    and not Hub.CoinFarm.lobbyFarmEnabled
                    and Hub.CoinFarm.mode ~= "Stealth"
                then
                    Hub.CoinFarm.MaintainPreCoinHover("Waiting for coins")
                end
                task.wait(0.1)
            end

            local character_ = localPlayer.Character
            local hum = character_ and character_:FindFirstChildOfClass("Humanoid")
            local currentCamera2 = workspace.CurrentCamera

            if currentCamera2 and hum then
                currentCamera2.CameraType = Enum.CameraType.Custom
                currentCamera2.CameraSubject = hum
            end

            if Hub.CoinFarm.endRoundGeneration == endRoundGeneration then
                Hub.CoinFarm.sheriffFlingRunning = false
                Hub.CoinFarm.sheriffFlingBlocking = false
                Hub.CoinFarm.sheriffFlingCompleted = flag8 or fn13() or attempts >= 2
                if
                    Hub.CoinFarm.enabled
                    and Hub.RoundState.active
                    and not Hub.RoundState.coinsReady
                    and not Hub.CoinFarm.lobbyFarmEnabled
                    and Hub.CoinFarm.mode ~= "Stealth"
                    and not Hub.CoinFarm.bagFull
                then
                    Hub.CoinFarm.MaintainPreCoinHover("Waiting for coins")
                end
            end
        end)

        return true
    end

    Hub.CoinFarm.OnRoundStarted = function()
        local coinFarm = Hub.CoinFarm
        coinFarm.generation = coinFarm.generation + 1
        Hub.CoinFarm.CancelXPFarmWait()
        Hub.CoinFarm.CancelEndRoundRespawnRetry()
        Hub.CoinFarm.CancelTween()
        Hub.CoinFarm.ReleaseTravelNoclip(false)
        Hub.CoinFarm.DisableUnder()
        Hub.CoinFarm.ranThisRound = false
        Hub.CoinFarm.endTeleportDone = false
        Hub.CoinFarm.safetyChecked = false
        Hub.CoinFarm.safetyStartedAt = 0
        Hub.CoinFarm.nextMurdererCheckAt = 0
        Hub.CoinFarm.nextMurdererEscapeAt = 0
        Hub.CoinFarm.evasionGraceUntil = 0
        Hub.CoinFarm.lastLobbyCoinPos = nil
        Hub.CoinFarm.lastLobbyReturnAt = 0
        Hub.CoinFarm.stealthAnchorPos = nil
        Hub.CoinFarm.stealthAnchorMap = nil
        Hub.CoinFarm.lastStealthReturnAt = 0
        Hub.CoinFarm.bagCurrentValue = 0
        Hub.CoinFarm.lastBagCount = 0
        Hub.CoinFarm.bagMaximum = nil
        Hub.CoinFarm.bagFull = false
        Hub.CoinFarm.bagWebhookSent = false
        Hub.CoinFarm.resetRequestedForBag = false
        Hub.CoinFarm.endRoundRunning = false
        Hub.CoinFarm.endRoundCompleted = false
        local coinFarm2 = Hub.CoinFarm
        coinFarm2.endRoundGeneration = coinFarm2.endRoundGeneration + 1
        Hub.CoinFarm.sheriffFlingRunning = false
        Hub.CoinFarm.sheriffFlingBlocking = false
        Hub.CoinFarm.sheriffFlingCompleted = false
        Hub.CoinFarm.endRoundDeathRequested = false
        Hub.CoinFarm.lastLocalDead = false
        Hub.RoleState.lastGunDropPicker = nil
        Hub.RoleState.lastGunDropAt = 0
        Hub.CoinFarm.DisconnectMap()

        if type(Hub.RefreshCoinESP) == "function" then
            task.defer(Hub.RefreshCoinESP)
        end

        if Hub.CoinFarm.enabled then
            Hub.CoinFarm.SetPhase("Waiting for coins")
            Hub.CoinFarm.StartRoundSheriffFling()

            task.delay(0.75, function()
                if
                    ctx.foxnameMM2Runtime.alive
                    and Hub.CoinFarm.enabled
                    and Hub.RoundState.active
                    and Hub.CoinFarm.blackScreenEnabled
                then
                    Hub.CoinFarm.SetBlackScreen(true, true)
                end
            end)
        end

        Hub.CoinFarm.RefreshStats()
    end

    Hub.CoinFarm.OnCoinsStarted = function(arg)
        if type(arg) ~= "table" or (arg.Coin == nil and arg.Candy == nil) then
            return
        end
        Hub.CoinFarm.bagCurrentValue = 0
        Hub.CoinFarm.lastBagCount = 0
        local coin = arg.Candy ~= nil and arg.Candy or arg.Coin

        if type(coin) == "number" then
            Hub.CoinFarm.bagMaximum = coin
        elseif type(coin) == "table" then
            Hub.CoinFarm.bagMaximum = tonumber(coin.MaxCoins or coin.Maximum or coin.Max or coin.Capacity)
        end

        Hub.CoinFarm.bagFull = false
        Hub.CoinFarm.bagWebhookSent = false
        Hub.CoinFarm.resetRequestedForBag = false

        if Hub.CoinFarm.enabled then
            Hub.CoinFarm.IndexMap()
        end

        if Hub.CoinESP and type(Hub.RefreshCoinESP) == "function" then
            task.defer(Hub.RefreshCoinESP)
        end
    end

    Hub.CoinFarm.TeleportToMapSpawn = function(arg)
        local character_ = localPlayer.Character
        character_ = character_ and character_:FindFirstChild("HumanoidRootPart")
        if not arg or not arg.Parent or not character_ then
            return false
        end
        local huge = math.huge
        local v8 = nil

        for _, descendant in ipairs(arg:GetDescendants()) do
            if descendant:IsA("BasePart") and descendant.Name == "Spawn" then
                local magnitude = (descendant.Position - character_.Position).Magnitude

                if magnitude < huge then
                    huge = magnitude
                    v8 = descendant
                end
            end
        end

        if not v8 then
            return false
        end
        local n2 = v8.Size.Y * 0.5 + character_.Size.Y * 0.5 + 0.15
        character_.AssemblyLinearVelocity = Vector3.zero
        character_.AssemblyAngularVelocity = Vector3.zero
        character_.CFrame = v8.CFrame + Vector3.new(0, n2, 0)
        return true
    end

    Hub.CoinFarm.TeleportToMapSurface = function(arg)
        local character_ = localPlayer.Character
        local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
        character_ = character_ and character_:FindFirstChild("HumanoidRootPart")
        if
            not arg
            or not arg.Parent
            or not arg:IsDescendantOf(workspace)
            or not humanoid
            or humanoid.Health <= 0
            or not character_
        then
            return false
        end
        local raycastParams = RaycastParams.new()
        raycastParams.FilterType = Enum.RaycastFilterType.Include
        raycastParams.FilterDescendantsInstances = { arg }
        local n2 = character_.Position + Vector3.new(0, character_.Size.Y * 0.5 + 0.05, 0)
        local n3 = 512
        local v8 = nil

        for i = 1, 8 do
            local hit = workspace:Raycast(n2, Vector3.new(0, n3, 0), raycastParams)
            v8 = nil

            if hit then
                if hit.Instance.Name ~= "Coin_Server" then
                    v8 = hit
                    break
                else
                    n3 -= (hit.Position - n2).Magnitude + 0.1
                    v8 = nil

                    if not (n3 <= 0) then
                        n2 = hit.Position + Vector3.new(0, 0.1, 0)
                        v8 = nil
                        continue
                    end
                end
            end

            break
        end

        if not v8 then
            return false
        end
        local n4 = v8.Position.Y + humanoid.HipHeight + character_.Size.Y * 0.5 + 0.15
        character_.AssemblyLinearVelocity = Vector3.zero
        character_.AssemblyAngularVelocity = Vector3.zero
        local rotation = character_.CFrame.Rotation
        character_.CFrame = CFrame.new(character_.Position.X, n4, character_.Position.Z) * rotation
        return true
    end

    Hub.CoinFarm.LeaveUnderSafely = function(arg, arg2)
        local character_ = localPlayer.Character
        local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
        local humanoidRootPart = character_ and character_:FindFirstChild("HumanoidRootPart")
        local flag7 = (Hub.CoinFarm.underCharacter ~= nil or Hub.CoinFarm.stabilizer ~= nil)
            and humanoidRootPart
            and humanoid
            and humanoid.Health > 0
        local flag8 = false

        if flag7 then
            local indexedMap = arg
                or Hub.CoinFarm.indexedMap
                or Hub.RoundState.currentMapInstance
                or Hub.CoinFarm.ResolveMap()

            if arg2 ~= false then
                flag8 = Hub.CoinFarm.TeleportToMapSpawn(indexedMap)
            end

            flag8 = flag8 or Hub.CoinFarm.TeleportToMapSurface(indexedMap)

            if not flag8 then
                humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
                humanoidRootPart.AssemblyAngularVelocity = Vector3.zero
                humanoidRootPart.CFrame = humanoidRootPart.CFrame + Vector3.new(0, 8, 0)
                flag8 = true
            end
        end

        Hub.CoinFarm.ReleaseTravelNoclip(false)
        Hub.CoinFarm.DisableUnder()

        if flag8 and humanoidRootPart and humanoidRootPart.Parent then
            humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
            humanoidRootPart.AssemblyAngularVelocity = Vector3.zero
            humanoidRootPart.CFrame = CFrame.new(humanoidRootPart.Position)

            pcall(function()
                humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
            end)

            task.defer(function()
                RunService.Heartbeat:Wait()

                if humanoidRootPart.Parent then
                    humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
                    humanoidRootPart.AssemblyAngularVelocity = Vector3.zero
                end
            end)
        end

        return flag8
    end

    Hub.CoinFarm.OnRoundEnded = function()
        local coinFarm = Hub.CoinFarm
        coinFarm.generation = coinFarm.generation + 1
        Hub.CoinFarm.CancelXPFarmWait()
        Hub.CoinFarm.CancelEndRoundRespawnRetry()
        if not Hub.CoinFarm.blackScreenEnabled then
            local blackScreenGui = Hub.CoinFarm.blackScreenGui
            local coinFarm2 = Hub.CoinFarm
            coinFarm2.blackScreenUpdateGeneration = coinFarm2.blackScreenUpdateGeneration + 1

            if blackScreenGui and blackScreenGui.Parent then
                pcall(function()
                    blackScreenGui:Destroy()
                end)
            end

            Hub.CoinFarm.blackScreenGui = nil
            table.clear(Hub.CoinFarm.blackScreenLabels)
        end
        local indexedMap = Hub.CoinFarm.indexedMap or Hub.RoundState.currentMapInstance
        local flag7 = Hub.CoinFarm.enabled and Hub.CoinFarm.ranThisRound and not Hub.CoinFarm.endTeleportDone

        if flag7 then
            Hub.CoinFarm.endTeleportDone = true
        end

        Hub.CoinFarm.CancelTween()

        if flag7 then
            if not Hub.CoinFarm.LeaveUnderSafely(indexedMap, true) then
                Hub.CoinFarm.TeleportToMapSpawn(indexedMap)
            end
        else
            Hub.CoinFarm.DisableUnder()
        end
        Hub.CoinFarm.ReleaseTravelNoclip(false)

        Hub.CoinFarm.bagCurrentValue = nil
        Hub.CoinFarm.lastBagCount = nil
        Hub.CoinFarm.bagMaximum = nil
        Hub.CoinFarm.bagFull = false
        Hub.CoinFarm.resetRequestedForBag = false
        Hub.CoinFarm.endRoundRunning = false
        Hub.CoinFarm.endRoundCompleted = false
        local coinFarm3 = Hub.CoinFarm
        coinFarm3.endRoundGeneration = coinFarm3.endRoundGeneration + 1
        Hub.CoinFarm.sheriffFlingRunning = false
        Hub.CoinFarm.sheriffFlingBlocking = false
        Hub.CoinFarm.sheriffFlingCompleted = false
        Hub.CoinFarm.endRoundDeathRequested = false
        Hub.CoinFarm.lastLocalDead = false
        Hub.CoinFarm.safetyChecked = false
        Hub.CoinFarm.safetyStartedAt = 0
        Hub.CoinFarm.nextMurdererCheckAt = 0
        Hub.CoinFarm.nextMurdererEscapeAt = 0
        Hub.CoinFarm.evasionGraceUntil = 0
        Hub.CoinFarm.ranThisRound = false
        Hub.RoleState.cache = {}
        Hub.RoleState.lastGunDropPicker = nil
        Hub.RoleState.lastGunDropAt = 0
        Hub.CoinFarm.DisconnectMap()

        if type(Hub.DisconnectCoinESPMap) == "function" then
            Hub.DisconnectCoinESPMap(true)
        end

        if Hub.CoinFarm.enabled then
            Hub.CoinFarm.SetPhase("Waiting for round")
        end

        Hub.CoinFarm.RefreshStats()
    end
end
