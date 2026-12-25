return function(ctx)
    local Hub = ctx.Hub
    local Players = ctx.Players
    local ReplicatedStorage = ctx.ReplicatedStorage
    local TweenService = ctx.TweenService
    local localPlayer = ctx.localPlayer
    local safeRequire = ctx.safeRequire
    Hub.CoinFarm.ResolveMap = function()
        local currentMapInstance = Hub.RoundState.currentMapInstance
        if currentMapInstance and currentMapInstance.Parent and currentMapInstance:IsDescendantOf(workspace) then
            return currentMapInstance
        end
        local currentMapName = Hub.RoundState.currentMapName

        if type(currentMapName) == "string" and currentMapName ~= "" then
            local v8 = workspace:FindFirstChild(currentMapName) or workspace:FindFirstChild(currentMapName, true)
            if v8 and (v8:IsA("Model") or v8:IsA("Folder")) then
                Hub.RoundState.currentMapInstance = v8
                return v8
            end
            local str = string.lower(currentMapName):gsub("[^%w]", "")

            for _, child in ipairs(workspace:GetChildren()) do
                if
                    (child:IsA("Model") or child:IsA("Folder"))
                    and string.lower(child.Name):gsub("[^%w]", "") == str
                then
                    Hub.RoundState.currentMapInstance = child
                    return child
                end
            end
        end

        local excludedLobbies = {
            Lobby = true,
            SummerLobby = true,
            NormalLobby = true,
            HalloweenLobby = true,
            ChristmasLobby = true,
            WinterLobby = true,
            EasterLobby = true,
            SpringLobby = true,
        }

        for _, child in ipairs(workspace:GetChildren()) do
            if
                not excludedLobbies[child.Name]
                and (child:IsA("Model") or child:IsA("Folder"))
                and (
                    child:FindFirstChild("Coin_Server", true)
                    or child:FindFirstChild("Candy_Server", true)
                    or child:FindFirstChild("CoinContainer", true)
                    or child:FindFirstChild("CandyContainer", true)
                )
            then
                Hub.RoundState.currentMapName = child.Name
                Hub.RoundState.currentMapInstance = child
                return child
            end
        end

        return nil
    end

    Hub.RoleState.Sync = function(forceRemote)
        local now = os.clock()
        if not forceRemote and Hub.RoleState.lastSyncAttemptAt and now - Hub.RoleState.lastSyncAttemptAt <= 1 then
            return type(Hub.RoleState.cache) == "table" and next(Hub.RoleState.cache) ~= nil
        end
        Hub.RoleState.lastSyncAttemptAt = now

        local mods = ReplicatedStorage:FindFirstChild("Modules")
        local crMod = mods and mods:FindFirstChild("CurrentRoundClient")
        if crMod then
            local crData = safeRequire(crMod)
            if type(crData) == "table" then
                local pd = type(crData.PlayerData) == "table" and next(crData.PlayerData) ~= nil and crData.PlayerData
                    or nil
                if not pd and type(crData.GetLatestPlayerData) == "function" then
                    local okLatest, latest = pcall(crData.GetLatestPlayerData)
                    if okLatest and type(latest) == "table" and next(latest) ~= nil then
                        pd = latest
                    end
                end
                if pd then
                    Hub.RoleState.cache = pd
                    Hub.RoundState.active = true
                    return true
                end
            end
        end

        if forceRemote or not Hub.RoleState.lastRemoteSyncAt or now - Hub.RoleState.lastRemoteSyncAt >= 2 then
            Hub.RoleState.lastRemoteSyncAt = now
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            local gameplay = remotes and remotes:FindFirstChild("Gameplay")
            local getCurrent = gameplay and gameplay:FindFirstChild("GetCurrentPlayerData")
            if getCurrent and getCurrent:IsA("RemoteFunction") then
                local okRem, remData = pcall(getCurrent.InvokeServer, getCurrent)
                if okRem and type(remData) == "table" and next(remData) ~= nil then
                    Hub.RoleState.cache = remData
                    Hub.RoundState.active = true
                    return true
                end
            end
        end

        return type(Hub.RoleState.cache) == "table" and next(Hub.RoleState.cache) ~= nil
    end

    Hub.CoinFarm.IsLocalPlayerInRound = function()
        local character_ = localPlayer.Character
        local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
        if not character_ or not character_:IsDescendantOf(workspace) or not humanoid or humanoid.Health <= 0 then
            return false
        end
        if type(Hub.RoleState.cache) ~= "table" or next(Hub.RoleState.cache) == nil then
            Hub.RoleState.Sync(false)
        end

        local cache = Hub.RoleState.cache
        local flag7 = type(cache) == "table"
                and (cache[localPlayer.Name] or cache[tostring(localPlayer.UserId)] or cache[localPlayer.UserId])
            or nil

        if type(flag7) == "table" then
            if
                flag7.Role == "Murderer"
                or flag7.Role == "Zombie"
                or flag7.Role == "Sheriff"
                or flag7.Role == "Innocent"
                or flag7.Role == "Hero"
            then
                if flag7.Dead ~= true then
                    return true
                end
                return false
            end
        end

        local backpack = localPlayer:FindFirstChildOfClass("Backpack")

        if character_ and (character_:FindFirstChild("Gun") ~= nil or character_:FindFirstChild("Knife") ~= nil) then
            return true
        end
        if backpack and (backpack:FindFirstChild("Gun") ~= nil or backpack:FindFirstChild("Knife") ~= nil) then
            return true
        end

        if Hub.RoundState.active then
            if type(localPlayer.GetAttribute) == "function" and localPlayer:GetAttribute("Alive") == true then
                return true
            end
            local hrp = character_:FindFirstChild("HumanoidRootPart")
            local map = hrp and Hub.CoinFarm.ResolveMap()
            if hrp and map and map.Parent then
                local okBB, bbCF, bbSize = pcall(map.GetBoundingBox, map)
                if okBB and bbCF and bbSize then
                    local dist = (hrp.Position - bbCF.Position).Magnitude
                    if dist <= math.max(bbSize.Magnitude * 0.75, 250) then
                        return true
                    end
                end
            end
        end

        return false
    end

    Hub.CoinFarm.GetCachedRole = function(arg)
        if not arg or type(Hub.RoleState.cache) ~= "table" then
            return nil
        end
        local v8 = Hub.RoleState.cache[arg.Name]
            or Hub.RoleState.cache[tostring(arg.UserId)]
            or Hub.RoleState.cache[arg.UserId]
        local role = type(v8) == "table" and v8.Role or nil

        if arg == localPlayer and Hub.RoundState.active then
            local character_ = localPlayer.Character
            local backpack = localPlayer:FindFirstChildOfClass("Backpack")
            local hasKnife = (
                character_
                and (
                    character_:FindFirstChild("Knife")
                    or character_:FindFirstChild("ZombieKnife")
                    or character_:FindFirstChild("Claws")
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
            if hasKnife then
                return role == "Zombie" and "Zombie" or "Murderer"
            end

            if type(Hub.CoinFarm.FindLocalGun) == "function" and Hub.CoinFarm.FindLocalGun() then
                return role == "Sheriff" and "Sheriff" or "Hero"
            end
        end

        return role
    end

    Hub.CoinFarm.FindLocalGun = function()
        local v8 = workspace:FindFirstChild(localPlayer.Name)
        local gun = v8 and v8:FindFirstChild("Gun")
        if gun and gun:IsA("Tool") then
            return gun
        end
        local backpack = localPlayer:FindFirstChildOfClass("Backpack")
        backpack = backpack and backpack:FindFirstChild("Gun")
        if backpack and backpack:IsA("Tool") then
            return backpack
        end
        return nil
    end

    Hub.CoinFarm.UnequipWeapons = function()
        if not Hub.CoinFarm.enabled or Hub.CoinFarm.endRoundRunning then
            return
        end
        local character = localPlayer and localPlayer.Character
        if not character then
            return
        end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid and type(humanoid.UnequipTools) == "function" then
            pcall(function()
                humanoid:UnequipTools()
            end)
        end
        local backpack = localPlayer:FindFirstChildOfClass("Backpack")
        if backpack then
            for _, item in ipairs(character:GetChildren()) do
                if item:IsA("Tool") then
                    pcall(function()
                        item.Parent = backpack
                    end)
                end
            end
        end
    end

    Hub.CoinFarm.GetMurdererRoot = function(nearPos)
        local refPos = (typeof(nearPos) == "Vector3" and nearPos)
            or (type(nearPos) == "table" and nearPos.X ~= nil and nearPos.Y ~= nil and nearPos.Z ~= nil and nearPos.Position == nil and nearPos)
            or (nearPos and type(nearPos.IsA) == "function" and nearPos:IsA("BasePart") and nearPos.Position)
            or (nearPos and type(nearPos.IsA) == "function" and nearPos:IsA("Model") and nearPos.PrimaryPart and nearPos.PrimaryPart.Position)
            or (
                localPlayer.Character
                and localPlayer.Character:FindFirstChild("HumanoidRootPart")
                and localPlayer.Character.HumanoidRootPart.Position
            )
        local closestRoot = nil
        local closestDist = math.huge
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= localPlayer then
                local character = player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                local root = character and character:FindFirstChild("HumanoidRootPart")
                if humanoid and humanoid.Health > 0 and root then
                    local hasKnife = character:FindFirstChild("Knife") ~= nil
                        or character:FindFirstChild("ZombieKnife") ~= nil
                        or character:FindFirstChild("Claws") ~= nil
                    if not hasKnife then
                        local backpack = player:FindFirstChildOfClass("Backpack")
                        hasKnife = backpack
                            and (
                                backpack:FindFirstChild("Knife") ~= nil
                                or backpack:FindFirstChild("ZombieKnife") ~= nil
                                or backpack:FindFirstChild("Claws") ~= nil
                            )
                    end
                    local role = Hub.CoinFarm.GetCachedRole(player)
                    if hasKnife or Hub.CoinFarm.GetCachedRole(player) == "Murderer" or role == "Zombie" then
                        if not refPos then
                            return root
                        end
                        local d = (root.Position - refPos).Magnitude
                        if d < closestDist then
                            closestDist = d
                            closestRoot = root
                        end
                    end
                end
            end
        end

        return closestRoot
    end

    Hub.CoinFarm.GetMapSpawns = function(map)
        local spawns = {}
        local spawnsFolder = (map and (map:FindFirstChild("Spawns") or map:FindFirstChild("SpawnPoints")))
            or workspace:FindFirstChild("Spawns")
            or workspace:FindFirstChild("SpawnPoints")
        if spawnsFolder then
            for _, child in ipairs(spawnsFolder:GetChildren()) do
                if child:IsA("BasePart") then
                    table.insert(spawns, child)
                end
            end
        end
        if #spawns == 0 and map then
            for _, descendant in ipairs(map:GetDescendants()) do
                if
                    descendant:IsA("BasePart")
                    and (
                        descendant.Name == "Spawn"
                        or descendant.Name == "SpawnLocation"
                        or descendant:IsA("SpawnLocation")
                    )
                then
                    table.insert(spawns, descendant)
                end
            end
        end
        if #spawns == 0 then
            for _, descendant in ipairs(workspace:GetDescendants()) do
                if
                    descendant:IsA("SpawnLocation")
                    or (
                        descendant:IsA("BasePart")
                        and (descendant.Name == "Spawn" or descendant.Name == "SpawnLocation")
                    )
                then
                    table.insert(spawns, descendant)
                end
            end
        end
        return spawns
    end

    Hub.CoinFarm.GetFurthestSpawn = function(map, fromPosition)
        local spawns = Hub.CoinFarm.GetMapSpawns(map)
        local maxDist = -math.huge
        local bestSpawn = nil
        for _, spawnPart in ipairs(spawns) do
            local dist = (spawnPart.Position - fromPosition).Magnitude
            if dist > maxDist then
                maxDist = dist
                bestSpawn = spawnPart
            end
        end
        return bestSpawn
    end

    Hub.CoinFarm.RunInitialSafety = function(arg)
        if Hub.CoinFarm.safetyChecked then
            return true
        end

        local myRole = Hub.CoinFarm.GetCachedRole(localPlayer)
        if myRole == "Murderer" or myRole == "Zombie" then
            Hub.CoinFarm.safetyChecked = true
            return true
        end

        if Hub.CoinFarm.safetyStartedAt == 0 then
            Hub.CoinFarm.safetyStartedAt = os.clock()
        end

        local v8 = Hub.CoinFarm.GetMurdererRoot()

        if not v8 then
            local safetyStartedAt = Hub.CoinFarm.safetyStartedAt
            if os.clock() - safetyStartedAt < 3 then
                return false
            end
            Hub.CoinFarm.safetyChecked = true
            return true
        end

        Hub.CoinFarm.safetyChecked = true
        if Hub.CoinFarm.murdererNearRange < (v8.Position - arg.Position).Magnitude then
            return true
        end
        local indexedMap = Hub.CoinFarm.indexedMap or Hub.CoinFarm.ResolveMap()
        if not indexedMap then
            return true
        end
        local v9 = Hub.CoinFarm.GetFurthestSpawn(indexedMap, v8.Position)

        if not v9 then
            return true
        end
        Hub.CoinFarm.CancelTween()
        Hub.CoinFarm.ReleaseTravelNoclip(false)
        Hub.CoinFarm.DisableUnder()
        local n3 = v9.Size.Y * 0.5 + arg.Size.Y * 0.5 + 3.5
        arg.AssemblyLinearVelocity = Vector3.zero
        arg.AssemblyAngularVelocity = Vector3.zero
        arg.CFrame = v9.CFrame + Vector3.new(0, n3, 0)
        Hub.CoinFarm.currentCoin = nil
        return true
    end

    Hub.CoinFarm.GetNearbyMurderer = function(arg)
        local myRole = Hub.CoinFarm.GetCachedRole(localPlayer)
        if not arg or myRole == "Murderer" or myRole == "Zombie" or Hub.FlingActive or Hub.CoinFarm.endRoundRunning then
            return nil
        end
        local now = os.clock()
        if now < Hub.CoinFarm.nextMurdererCheckAt then
            return nil
        end
        Hub.CoinFarm.nextMurdererCheckAt = now + 0.2
        local argPos = (typeof(arg) == "Vector3" and arg)
            or (arg and arg:IsA("BasePart") and arg.Position)
            or (arg and arg:IsA("Model") and arg.PrimaryPart and arg.PrimaryPart.Position)
            or (arg and arg.Position)
        if not argPos then
            return nil
        end
        local v8 = Hub.CoinFarm.GetMurdererRoot(argPos)
        if v8 and (v8.Position - argPos).Magnitude <= Hub.CoinFarm.murdererNearRange then
            return v8
        end
        return nil
    end

    Hub.CoinFarm.EscapeMurderer = function(arg, arg2)
        if not arg or not arg2 then
            return false
        end
        local now = os.clock()
        local murdererDist = (arg.Position - arg2.Position).Magnitude

        if now < (Hub.CoinFarm.evasionGraceUntil or 0) and murdererDist > 12 then
            return false
        end

        if now < (Hub.CoinFarm.nextMurdererEscapeAt or 0) and murdererDist > 12 then
            return false
        end

        local maxDist = -math.huge
        local bestCoin = nil

        for k in pairs(Hub.CoinFarm.coins) do
            if Hub.CoinFarm.IsCoinAvailable(k) and (Hub.CoinFarm.retryUntil[k] or 0) <= now then
                local dist = (k.Position - arg2.Position).Magnitude
                if dist > maxDist then
                    maxDist = dist
                    bestCoin = k
                end
            end
        end

        if bestCoin then
            Hub.CoinFarm.evasionGraceUntil = now + 1.8
            Hub.CoinFarm.nextMurdererEscapeAt = now + 1.8
            Hub.CoinFarm.currentCoin = bestCoin
            Hub.CoinFarm.escapeCoin = bestCoin
            Hub.CoinFarm.escapeUnderActive = true
            Hub.CoinFarm.SetPhase("Avoiding Murderer")
            return true
        end

        local map = Hub.CoinFarm.indexedMap or Hub.CoinFarm.ResolveMap()
        local furthestSpawn = Hub.CoinFarm.GetFurthestSpawn(map, arg2.Position)
        if furthestSpawn then
            Hub.CoinFarm.CancelTween()
            local spawnTargetPos = furthestSpawn.Position
                + Vector3.new(0, furthestSpawn.Size.Y * 0.5 + arg.Size.Y * 0.5 + 3.5, 0)
            local dist = (arg.Position - spawnTargetPos).Magnitude
            local speed = Hub.CoinFarm.speed or 28
            local transitDuration = math.max(0.1, math.min(dist / math.max(1, speed), 2.5))

            if Hub.CoinFarm.stabilizer then
                pcall(function()
                    Hub.CoinFarm.stabilizer:Destroy()
                end)
                Hub.CoinFarm.stabilizer = nil
            end
            Hub.CoinFarm.stabilizerRoot = nil
            Hub.CoinFarm._travelHoldCFrame = nil

            arg.AssemblyLinearVelocity = Vector3.zero
            arg.AssemblyAngularVelocity = Vector3.zero

            if arg.Parent then
                for _, limb in ipairs(arg.Parent:GetDescendants()) do
                    if limb:IsA("BasePart") then
                        limb.CanCollide = false
                    end
                end
            end

            local tween = TweenService:Create(arg, TweenInfo.new(transitDuration, Enum.EasingStyle.Linear), {
                CFrame = CFrame.new(spawnTargetPos),
            })
            Hub.CoinFarm.activeTween = tween
            tween:Play()

            Hub.CoinFarm.evasionGraceUntil = now + transitDuration + 0.5
            Hub.CoinFarm.nextMurdererEscapeAt = now + transitDuration + 0.5
            Hub.CoinFarm.SetPhase("Avoiding Murderer")
            return true
        end

        return false
    end

    Hub.CoinFarm.TrackCoin = function(arg)
        if
            arg
            and (arg:IsA("Folder") or arg:IsA("Model"))
            and (arg.Name == "CoinContainer" or arg.Name == "CandyContainer")
            and arg.Parent
        then
            Hub.CoinFarm.indexedCoinContainer = arg
            for _, descendant in ipairs(arg:GetDescendants()) do
                Hub.CoinFarm.TrackCoin(descendant)
            end
            return
        end
        if arg and arg:IsA("BasePart") and (arg.Name == "Coin_Server" or arg.Name == "Candy_Server") and arg.Parent then
            Hub.CoinFarm.coins[arg] = true

            if Hub.CoinFarm.enabled and Hub.CoinFarm.OptimizeCoinVisual then
                Hub.CoinFarm.OptimizeCoinVisual(arg)

                task.defer(function()
                    if Hub.CoinFarm.enabled and arg.Parent then
                        Hub.CoinFarm.OptimizeCoinVisual(arg)
                    end
                end)
            end
        end
    end

    Hub.CoinFarm.OptimizeCoinVisual = function(arg)
        if not Hub.CoinFarm.enabled or not Hub.CoinFarm.reduceCoinVisuals or not arg or not arg.Parent then
            return
        end
        local coinVisual = arg:FindFirstChild("CoinVisual")
        if not coinVisual then
            return
        end
        local optimizedCoinVisuals = Hub.CoinFarm.optimizedCoinVisuals

        local function fn12(arg2)
            if
                (arg2:IsA("ParticleEmitter") or arg2:IsA("Trail") or arg2:IsA("Beam"))
                and optimizedCoinVisuals[arg2] == nil
            then
                optimizedCoinVisuals[arg2] = arg2.Enabled
                arg2.Enabled = false
            elseif arg2:IsA("Light") and optimizedCoinVisuals[arg2] == nil then
                optimizedCoinVisuals[arg2] = arg2.Enabled
                arg2.Enabled = false
            end
        end

        fn12(coinVisual)

        for _, descendant in ipairs(coinVisual:GetDescendants()) do
            fn12(descendant)
        end
    end

    Hub.CoinFarm.RestoreCoinVisuals = function()
        for k, optimizedCoinVisual in pairs(Hub.CoinFarm.optimizedCoinVisuals) do
            if k and k.Parent then
                pcall(function()
                    k.Enabled = optimizedCoinVisual
                end)
            end

            Hub.CoinFarm.optimizedCoinVisuals[k] = nil
        end
    end

    Hub.CoinFarm.OptimizeIndexedCoins = function()
        if not Hub.CoinFarm.enabled then
            return
        end

        for k in pairs(Hub.CoinFarm.coins) do
            Hub.CoinFarm.OptimizeCoinVisual(k)
        end
    end

    Hub.CoinFarm.IsCoinVisualPartVisible = function(arg, arg2)
        return arg
            and arg:IsA("BasePart")
            and (arg == arg2 or arg:IsDescendantOf(arg2))
            and arg.Transparency < 0.99
            and arg.LocalTransparencyModifier < 0.99
    end

    Hub.CoinFarm.IsCoinAvailable = function(arg)
        if
            not arg
            or not arg.Parent
            or not arg:IsA("BasePart")
            or (arg.Name ~= "Coin_Server" and arg.Name ~= "Candy_Server")
        then
            return false
        end
        if arg:GetAttribute("Collected") == true then
            return false
        end
        local coinVisual = arg:FindFirstChild("CoinVisual")
        if coinVisual and coinVisual:GetAttribute("Collected") == true then
            return false
        end
        if not coinVisual then
            return true
        end
        local v8 = Hub.CoinFarm.coinVisualParts[arg]

        if not Hub.CoinFarm.IsCoinVisualPartVisible(v8, coinVisual) then
            v8 = Hub.CoinFarm.IsCoinVisualPartVisible(coinVisual, coinVisual) and coinVisual or nil
            local hasAnyPart = coinVisual:IsA("BasePart")

            if not v8 then
                for _, descendant in ipairs(coinVisual:GetDescendants()) do
                    if descendant:IsA("BasePart") then
                        hasAnyPart = true
                        if Hub.CoinFarm.IsCoinVisualPartVisible(descendant, coinVisual) then
                            v8 = descendant
                            break
                        end
                    end
                end
            end

            if not hasAnyPart then
                return true
            end

            Hub.CoinFarm.coinVisualParts[arg] = v8
        end

        return v8 ~= nil
    end

    Hub.CoinFarm.IndexMap = function()
        local v8 = Hub.CoinFarm.ResolveMap()
        local cachedContainer = Hub.CoinFarm.indexedCoinContainer
        if
            v8
            and Hub.CoinFarm.indexedMap == v8
            and (not cachedContainer or cachedContainer.Parent ~= nil)
            and next(Hub.CoinFarm.coins) ~= nil
        then
            return true
        end
        local now = os.clock()
        if now - Hub.CoinFarm.lastIndexAttemptAt < 0.75 then
            return false
        end
        Hub.CoinFarm.lastIndexAttemptAt = now
        local v9 = v8 or Hub.CoinFarm.ResolveMap()
        if not v9 then
            return false
        end
        Hub.CoinFarm.DisconnectMap()
        Hub.CoinFarm.indexedMap = v9
        local coinContainer = v9:FindFirstChild("CoinContainer")
            or v9:FindFirstChild("CandyContainer")
            or v9:FindFirstChild("CoinContainer", true)
            or v9:FindFirstChild("CandyContainer", true)
        local flag7

        if coinContainer then
            flag7 = not (coinContainer:IsA("Model") or coinContainer:IsA("Folder"))
        else
            flag7 = coinContainer
        end

        if flag7 then
            coinContainer = nil
        end

        v9 = coinContainer or v9
        Hub.CoinFarm.indexedCoinContainer = coinContainer

        for _, descendant in ipairs(v9:GetDescendants()) do
            Hub.CoinFarm.TrackCoin(descendant)
        end

        Hub.CoinFarm.mapAddedConnection = v9.DescendantAdded:Connect(Hub.CoinFarm.TrackCoin)

        Hub.CoinFarm.mapRemovingConnection = v9.DescendantRemoving:Connect(function(descendant)
            Hub.CoinFarm.coins[descendant] = nil
            Hub.CoinFarm.retryUntil[descendant] = nil
            Hub.CoinFarm.contactAttempts[descendant] = nil
            Hub.CoinFarm.coinVisualParts[descendant] = nil

            if Hub.CoinFarm.currentCoin == descendant then
                Hub.CoinFarm.currentCoin = nil
            end

            if Hub.CoinFarm.escapeCoin == descendant then
                Hub.CoinFarm.escapeCoin = nil
                Hub.CoinFarm.escapeUnderActive = false
            end
        end)

        Hub.CoinFarm.OptimizeIndexedCoins()
        return true
    end

    Hub.CoinFarm.GetMurdererPositions = function()
        local positions = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= localPlayer then
                local character = player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                local root = character and character:FindFirstChild("HumanoidRootPart")
                if humanoid and humanoid.Health > 0 and root then
                    local hasKnife = character:FindFirstChild("Knife") ~= nil
                        or character:FindFirstChild("ZombieKnife") ~= nil
                        or character:FindFirstChild("Claws") ~= nil
                    if not hasKnife then
                        local backpack = player:FindFirstChildOfClass("Backpack")
                        hasKnife = backpack
                            and (
                                backpack:FindFirstChild("Knife") ~= nil
                                or backpack:FindFirstChild("ZombieKnife") ~= nil
                                or backpack:FindFirstChild("Claws") ~= nil
                            )
                    end
                    local role = Hub.CoinFarm.GetCachedRole(player)
                    if hasKnife or role == "Murderer" or role == "Zombie" then
                        table.insert(positions, root.Position)
                    end
                end
            end
        end
        return positions
    end

    Hub.CoinFarm.GetCompetitorPlayers = function()
        local competitors = {}
        local roleCache = Hub.RoleState.cache
        local hasRoleCache = type(roleCache) == "table" and next(roleCache) ~= nil

        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= localPlayer then
                local roleEntry = hasRoleCache
                    and (roleCache[p.Name] or roleCache[tostring(p.UserId)] or roleCache[p.UserId])
                local isDead = type(roleEntry) == "table" and roleEntry.Dead == true
                local isMurderer = type(roleEntry) == "table"
                    and (roleEntry.Role == "Murderer" or roleEntry.Role == "Zombie")

                if not isDead and not isMurderer then
                    local char = p.Character
                    local root = char and char:FindFirstChild("HumanoidRootPart")
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    if root and hum and hum.Health > 0 and char:IsDescendantOf(workspace) then
                        local hasKnife = not hasRoleCache
                            and (
                                char:FindFirstChild("Knife") ~= nil
                                or char:FindFirstChild("ZombieKnife") ~= nil
                                or char:FindFirstChild("Claws") ~= nil
                            )
                        if not hasKnife then
                            local vel = root.AssemblyLinearVelocity or root.Velocity or Vector3.zero
                            local horizVel = Vector3.new(vel.X, 0, vel.Z)
                            table.insert(competitors, {
                                pos = root.Position,
                                vel = vel,
                                speed = horizVel.Magnitude,
                            })
                        end
                    end
                end
            end
        end
        return competitors
    end

    Hub.CoinFarm.IsCoinContested = function(cPos, myDist, competitors, murdererPos, mySpeed)
        if typeof(murdererPos) == "Vector3" then
            if (cPos - murdererPos).Magnitude <= (Hub.CoinFarm.murdererNearRange or 30) then
                return true
            end
        elseif type(murdererPos) == "table" then
            local nearRange = Hub.CoinFarm.murdererNearRange or 30
            for _, mPos in ipairs(murdererPos) do
                if typeof(mPos) == "Vector3" and (cPos - mPos).Magnitude <= nearRange then
                    return true
                end
            end
        end

        if not competitors or #competitors == 0 then
            return false
        end

        mySpeed = math.max(1, tonumber(mySpeed) or tonumber(Hub.CoinFarm.speed) or 28)
        local tMe = myDist / mySpeed

        for _, comp in ipairs(competitors) do
            local oPos = comp.pos
            local yDiff = math.abs(cPos.Y - oPos.Y)
            if yDiff <= 6.5 then
                local oDist = (cPos - oPos).Magnitude

                if oDist <= 3.5 and myDist > 3.5 then
                    return true
                end

                local compSpeed = comp.speed or 0
                if compSpeed > 1.5 then
                    local dirX = cPos.X - oPos.X
                    local dirZ = cPos.Z - oPos.Z
                    local horizDist = math.sqrt(dirX * dirX + dirZ * dirZ)

                    if horizDist > 0.01 then
                        local dot = comp.vel.X * dirX + comp.vel.Z * dirZ
                        if dot > 0 then
                            local vApproach = dot / horizDist
                            local cosTheta = vApproach / compSpeed
                            local tClosest = dot / (compSpeed * compSpeed)
                            local missDistSq =
                                math.max(0, (horizDist * horizDist) - (tClosest * compSpeed) * (tClosest * compSpeed))
                            local missDist = math.sqrt(missDistSq)

                            if missDist <= 4.0 then
                                local tOther = tClosest
                                if tOther <= tMe + 0.15 then
                                    return true
                                end
                            elseif horizDist <= 20 and cosTheta >= 0.6 then
                                local tOther = (horizDist / math.max(compSpeed, 16)) + 0.35
                                if tOther <= tMe + 0.15 then
                                    return true
                                end
                            end
                        end
                    end
                elseif oDist <= 5.0 and oDist < myDist then
                    return true
                end
            end
        end

        return false
    end

    Hub.CoinFarm.selectCoinCandidate = function(coins, playerUserId, k)
        k = (k and k > 0) and k or Hub.CoinFarm.candidatePoolSize or 3
        if not coins or #coins == 0 then
            return nil
        end

        local valid = {}
        for _, c in ipairs(coins) do
            if type(c) == "table" then
                if c.active ~= false and (c.Parent ~= false) then
                    table.insert(valid, c)
                end
            elseif typeof(c) == "Instance" then
                if c.Parent and Hub.CoinFarm.IsCoinAvailable(c) then
                    table.insert(valid, c)
                end
            elseif c ~= nil then
                table.insert(valid, c)
            end
        end

        if #valid == 0 then
            return nil
        end
        if #valid == 1 then
            return valid[1]
        end

        local poolSize = math.min(#valid, k)
        if Hub.CoinFarm.useRandomCoinSelection then
            return valid[math.random(1, poolSize)]
        end

        local rawId = playerUserId or (localPlayer and localPlayer.UserId) or 1
        local safeUserId = math.floor(math.abs(tonumber(rawId) or 1))
        local offset = (safeUserId % poolSize) + 1
        return valid[offset]
    end

    Hub.CoinFarm.GetNearestCoin = function(arg, k, playerUserId)
        if not arg then
            return nil
        end
        local argPos = (typeof(arg) == "Vector3" and arg) or arg.Position
        if not argPos then
            return nil
        end

        local now = os.clock()
        local candidates = {}

        for coin in pairs(Hub.CoinFarm.coins) do
            if not coin.Parent then
                Hub.CoinFarm.coins[coin] = nil
                Hub.CoinFarm.retryUntil[coin] = nil
                Hub.CoinFarm.contactAttempts[coin] = nil
            else
                local available = Hub.CoinFarm.IsCoinAvailable(coin)
                if available then
                    available = (Hub.CoinFarm.retryUntil[coin] or 0) <= now
                end

                if available then
                    local dist = (coin.Position - argPos).Magnitude
                    table.insert(candidates, { coin = coin, dist = dist })
                end
            end
        end

        if #candidates == 0 then
            return nil
        end

        if Hub.AvoidMurderer and Hub.AvoidMurderer.enabled then
            local murdRoot = Hub.CoinFarm.GetMurdererRoot(argPos)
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
            local poolSize = math.min(#candidates, k or Hub.CoinFarm.candidatePoolSize or 3)
            local maxDelta = Hub.CoinFarm.candidateMaxDistanceDelta
            if maxDelta and maxDelta > 0 and poolSize > 1 then
                local minDist = candidates[1].dist
                local filteredSize = 1
                for i = 2, poolSize do
                    if (candidates[i].dist - minDist) <= maxDelta then
                        filteredSize = i
                    else
                        break
                    end
                end
                poolSize = filteredSize
            end

            local topCoins = table.create(poolSize)
            for i = 1, poolSize do
                topCoins[i] = candidates[i].coin
            end

            return Hub.CoinFarm.selectCoinCandidate(topCoins, playerUserId, poolSize)
        end

        local competitors = Hub.CoinFarm.GetCompetitorPlayers()
        local murdererPositions = Hub.CoinFarm.GetMurdererPositions()
        local mySpeed = Hub.CoinFarm.speed or 28

        for _, cand in ipairs(candidates) do
            if
                not Hub.CoinFarm.IsCoinContested(cand.coin.Position, cand.dist, competitors, murdererPositions, mySpeed)
            then
                return cand.coin
            end
        end

        return candidates[1].coin
    end

    Hub.CoinFarm.MarkCurrentCollected = function()
        local currentCoin = Hub.CoinFarm.currentCoin
        if not currentCoin then
            return
        end
        Hub.CoinFarm.coins[currentCoin] = nil
        Hub.CoinFarm.retryUntil[currentCoin] = nil
        Hub.CoinFarm.contactAttempts[currentCoin] = nil
        Hub.CoinFarm.currentCoin = nil

        if Hub.CoinFarm.escapeCoin == currentCoin then
            Hub.CoinFarm.escapeCoin = nil
            Hub.CoinFarm.escapeUnderActive = false
        end
    end

    local function findActiveBagGui()
        local playerGui = localPlayer:FindFirstChild("PlayerGui")
        local mainGui = playerGui and playerGui:FindFirstChild("MainGUI")
        local gameGui = mainGui and mainGui:FindFirstChild("Game")
        local coinBags = gameGui and gameGui:FindFirstChild("CoinBags")
        if not coinBags then
            return nil
        end
        local candidates = {}
        local container = coinBags:FindFirstChild("Container")
        if container then
            for _, child in ipairs(container:GetChildren()) do
                if child:IsA("GuiObject") then
                    table.insert(candidates, child)
                end
            end
        end
        local legacy = coinBags:FindFirstChild("CoinBagContainerScript")
        if legacy then
            for _, child in ipairs(legacy:GetChildren()) do
                if
                    child:IsA("GuiObject") and (child:FindFirstChild("CurrencyFrame") or child:FindFirstChild("Full"))
                then
                    table.insert(candidates, child)
                end
            end
        end
        for _, bag in ipairs(candidates) do
            if bag.Visible then
                return bag
            end
        end
        return candidates[1]
    end

    Hub.CoinFarm.FindBagCountLabel = function()
        local bag = findActiveBagGui()
        local coin = bag and bag:FindFirstChild("CurrencyFrame")
        coin = coin and coin:FindFirstChild("Icon")
        coin = coin and coin:FindFirstChild("Coins")
        return coin and coin:IsA("TextLabel") and coin or nil
    end

    Hub.CoinFarm.GetBagCount = function()
        if type(Hub.CoinFarm.bagCurrentValue) == "number" then
            return Hub.CoinFarm.bagCurrentValue
        end
        local bagCountLabel = Hub.CoinFarm.bagCountLabel

        if not bagCountLabel or not bagCountLabel.Parent then
            bagCountLabel = Hub.CoinFarm.FindBagCountLabel()
            Hub.CoinFarm.bagCountLabel = bagCountLabel
        end

        if not bagCountLabel then
            return nil
        end
        local match = tostring(bagCountLabel.Text or ""):match("%d[%d,]*")

        if match then
            local v8 = tonumber
            local str = match:gsub(",", "")
            match = v8(str)
        end

        return match or nil
    end

    Hub.CoinFarm.SyncTotalCollected = function()
        if not Hub.CoinFarm.enabled then
            return
        end
        local v8 = Hub.CoinFarm.GetBagCount()
        if type(v8) ~= "number" then
            return
        end
        local lastBagCount = math.max(0, math.floor(v8))
        local lastBagCount2 = Hub.CoinFarm.lastBagCount
        if lastBagCount2 == nil then
            Hub.CoinFarm.lastBagCount = lastBagCount
            return
        end

        if lastBagCount >= lastBagCount2 and lastBagCount > lastBagCount2 then
            local coinFarm = Hub.CoinFarm
            coinFarm.totalCollected = coinFarm.totalCollected + lastBagCount - lastBagCount2
            Hub.CoinFarm.RefreshStats()
        end

        Hub.CoinFarm.lastBagCount = lastBagCount
    end

    Hub.CoinFarm.ResetAfterBagFull = function()
        if not Hub.CoinFarm.enabled then
            return false
        end

        if Hub.CoinFarm.resetRequestedForBag then
            return true
        end
        local character_ = localPlayer.Character
        local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
        if not character_ or not humanoid or humanoid.Health <= 0 then
            return false
        end
        Hub.CoinFarm.resetRequestedForBag = true
        Hub.CoinFarm.SetPhase("Coin bag full: Resetting")
        Hub.CoinFarm.CancelTween()
        Hub.CoinFarm.LeaveUnderSafely(nil, true)

        pcall(function()
            humanoid.Health = 0
        end)

        if humanoid.Health > 0 then
            pcall(function()
                character_:BreakJoints()
            end)
        end

        return true
    end

    Hub.CoinFarm.ApplyBagCount = function(arg, arg2)
        if not Hub.CoinFarm.enabled then
            return
        end
        local num = tonumber(arg)
        if not num then
            return
        end
        local bagCurrentValue = math.max(0, math.floor(num))
        Hub.CoinFarm.bagCurrentValue = bagCurrentValue
        local num2 = tonumber(arg2)

        if num2 and num2 > 0 then
            Hub.CoinFarm.bagMaximum = math.floor(num2)
        end

        Hub.CoinFarm.SyncTotalCollected()

        if Hub.CoinFarm.bagMaximum and bagCurrentValue >= Hub.CoinFarm.bagMaximum then
            Hub.CoinFarm.bagFull = true
            Hub.CoinFarm.ReportBagFull()
            Hub.CoinFarm.currentCoin = nil
            Hub.CoinFarm.CancelTween()
            Hub.CoinFarm.LeaveUnderSafely(nil, true)

            if not (type(Hub.CoinFarm.StartXPFarmWait) == "function" and Hub.CoinFarm.StartXPFarmWait()) then
                if Hub.CoinFarm.endRoundEnabled then
                    Hub.CoinFarm.SetPhase("Coin bag full")
                    Hub.CoinFarm.StartEndRoundAction()
                else
                    Hub.CoinFarm.ResetAfterBagFull()
                end
            end
        end
    end

    task.spawn(function()
        while ctx.foxnameMM2Runtime.alive and not ctx.isTerminated do
            if Hub.CoinFarm.enabled then
                Hub.CoinFarm.SyncEarnedXP()

                if Hub.RoundState.active then
                    Hub.CoinFarm.SyncTotalCollected()
                end
            end

            task.wait(1)
        end
    end)

    Hub.CoinFarm.CheckBagFullGui = function()
        if not Hub.CoinFarm.enabled then
            return false
        end
        local bag = findActiveBagGui()
        if not bag then
            return false
        end
        local full = bag:FindFirstChild("Full")
        local fullIcon = bag:FindFirstChild("FullBagIcon")
        local isFull = (full and full:IsA("GuiObject") and full.Visible == true)
            or (fullIcon and fullIcon:IsA("GuiObject") and fullIcon.Visible == true)
        if not isFull then
            return false
        end
        Hub.CoinFarm.bagFull = true
        Hub.CoinFarm.ReportBagFull()
        Hub.CoinFarm.currentCoin = nil
        Hub.CoinFarm.CancelTween()
        Hub.CoinFarm.LeaveUnderSafely(nil, true)

        if not (type(Hub.CoinFarm.StartXPFarmWait) == "function" and Hub.CoinFarm.StartXPFarmWait()) then
            if Hub.CoinFarm.endRoundEnabled then
                Hub.CoinFarm.SetPhase("Coin bag full")
                Hub.CoinFarm.StartEndRoundAction()
            else
                Hub.CoinFarm.ResetAfterBagFull()
            end
        end

        return true
    end
end
