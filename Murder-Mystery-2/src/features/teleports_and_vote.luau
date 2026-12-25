return function(ctx)
    local Hub = ctx.Hub
    local Players = ctx.Players
    local RunService = ctx.RunService
    local budgetYield = ctx.budgetYield
    local localPlayer = ctx.localPlayer
    local trackConn = ctx.trackConn
    local function fn39(arg)
        local character_ = localPlayer.Character
        character_ = character_ and character_:FindFirstChild("HumanoidRootPart")
        if not character_ then
            return
        end
        local humanoidRootPart

        if arg == "Gun" then
            humanoidRootPart = nil

            for _, descendant in ipairs(workspace:GetDescendants()) do
                if ctx.fn24(descendant) then
                    humanoidRootPart = descendant
                    break
                else
                    humanoidRootPart = nil
                end
            end
        else
            humanoidRootPart = nil

            for _, player in ipairs(Players:GetPlayers()) do
                if
                    player ~= localPlayer
                    and player.Character
                    and player.Character:FindFirstChild("HumanoidRootPart")
                then
                    local knife = arg == "Murderer"
                        and (
                            player.Character:FindFirstChild("Knife")
                            or player:FindFirstChildOfClass("Backpack") and player.Backpack:FindFirstChild("Knife")
                        )
                    local str = ""

                    if knife then
                        str = "Murderer"
                    end

                    local flag7 = arg == "Sheriff"
                    local gun

                    if flag7 then
                        local gun2 = player.Character:FindFirstChild("Gun")

                        if gun2 then
                            gun = gun2
                        else
                            gun = player:FindFirstChildOfClass("Backpack") and player.Backpack:FindFirstChild("Gun")
                        end
                    else
                        gun = flag7
                    end

                    if gun then
                        str = "Sheriff"
                    end

                    if str == arg then
                        humanoidRootPart = player.Character.HumanoidRootPart
                        break
                    else
                        humanoidRootPart = nil
                    end
                else
                    humanoidRootPart = nil
                end
            end
        end

        if humanoidRootPart then
            if type(Hub.CoinFarm.InterruptForManualTeleport) == "function" then
                Hub.CoinFarm.InterruptForManualTeleport(2.5)
            end
            character_.AssemblyLinearVelocity = Vector3.zero
            character_.AssemblyAngularVelocity = Vector3.zero
            if arg == "Murderer" and humanoidRootPart.Parent:FindFirstChild("HumanoidRootPart") then
                character_.CFrame = CFrame.new(
                    humanoidRootPart.Position - humanoidRootPart.CFrame.LookVector * 15 + Vector3.new(0, 3, 0)
                )
            else
                character_.CFrame = humanoidRootPart.CFrame + Vector3.new(0, 3, 0)
            end
        else
            ctx.WindUI:Notify({ Title = "Error", Content = arg .. " cannot be found", Icon = "x", Duration = 1.5 })
        end
    end

    local function fn40(cFrame, arg)
        local character_ = localPlayer.Character
        local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
        local humanoidRootPart = character_ and character_:FindFirstChild("HumanoidRootPart")
        if not character_ or not humanoid or humanoid.Health <= 0 or not humanoidRootPart then
            ctx.WindUI:Notify({
                Title = "Teleport",
                Content = "Your character is not alive.",
                Icon = "x",
                Duration = 2.5,
            })
            return false
        end

        if type(Hub.CoinFarm.InterruptForManualTeleport) == "function" then
            Hub.CoinFarm.InterruptForManualTeleport(2.5)
        end

        pcall(function()
            humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
            humanoidRootPart.AssemblyAngularVelocity = Vector3.zero
            character_:PivotTo(cFrame)
            humanoidRootPart.CFrame = cFrame
        end)

        ctx.WindUI:Notify({
            Title = "Teleport",
            Content = "Teleported to " .. (arg or "location") .. "!",
            Icon = "check",
            Duration = 2,
        })

        return true
    end

    local function fn41()
        local cf, label = Hub.GetLobbyCFrame()
        if cf then
            return cf, label or "Lobby"
        end
        return nil, nil
    end

    local function fn42()
        local tbl7 = {
            SummerLobby = true,
            Lobby = true,
            NormalLobby = true,
            HalloweenLobby = true,
            ChristmasLobby = true,
            EasterLobby = true,
            EffectLoader = true,
            ServerStatus = true,
            PetContainer = true,
            WeaponDisplays = true,
            RCCars = true,
            Terrain = true,
            Camera = true,
        }

        local function fn43(arg)
            if not arg then
                return false
            end
            local name = arg.Name
            if tbl7[name] then
                return true
            end

            if string.find(string.lower(name), "lobby") then
                return true
            end
            return false
        end

        local currentMapInstance = Hub.RoundState and Hub.RoundState.currentMapInstance
        local resolveMap

        if currentMapInstance then
            resolveMap = currentMapInstance
        else
            resolveMap = Hub.CoinFarm and Hub.CoinFarm.ResolveMap and Hub.CoinFarm.ResolveMap()
        end

        resolveMap = resolveMap or Hub.CoinFarm and Hub.CoinFarm.indexedMap

        if not (resolveMap and resolveMap.Parent and resolveMap:IsDescendantOf(workspace)) then
            resolveMap = nil

            for _, child in ipairs(workspace:GetChildren()) do
                if
                    (child:IsA("Model") or child:IsA("Folder"))
                    and not fn43(child)
                    and not Players:GetPlayerFromCharacter(child)
                then
                    if
                        child:FindFirstChild("CoinContainer", true)
                        or child:FindFirstChild("Coin_Server", true)
                        or child:FindFirstChild("CoinVisual", true)
                    then
                        resolveMap = child
                        break
                    else
                        resolveMap = nil
                    end
                else
                    resolveMap = nil
                end
            end
        end

        if not (resolveMap and resolveMap.Parent and resolveMap:IsDescendantOf(workspace)) then
            for _, child in ipairs(workspace:GetChildren()) do
                if child:IsA("Model") and not fn43(child) and not Players:GetPlayerFromCharacter(child) then
                    local spawns = child:FindFirstChild("Spawns")
                    if spawns and spawns:FindFirstChildWhichIsA("BasePart") then
                        resolveMap = child
                        break
                    end
                end
            end
        end

        if resolveMap and resolveMap:IsDescendantOf(workspace) then
            local spawns = resolveMap:FindFirstChild("Spawns")

            if spawns then
                local tbl8 = {}

                for _, child in ipairs(spawns:GetChildren()) do
                    if child:IsA("BasePart") then
                        table.insert(tbl8, child)
                    end
                end

                if #tbl8 > 0 then
                    return tbl8[math.random(1, #tbl8)].CFrame + Vector3.new(0, 3.5, 0),
                        "Arena Spawns (" .. resolveMap.Name .. ")"
                end
            end

            local coinContainer = resolveMap:FindFirstChild("CoinContainer")
                or resolveMap:FindFirstChild("CoinContainer", true)

            if coinContainer then
                local basePart = coinContainer:FindFirstChildWhichIsA("BasePart", true)
                if basePart then
                    return basePart.CFrame + Vector3.new(0, 3, 0), "Arena (" .. resolveMap.Name .. ")"
                end
            end

            local primaryPart = resolveMap.PrimaryPart or resolveMap:FindFirstChildWhichIsA("BasePart", true)
            if primaryPart then
                return primaryPart.CFrame + Vector3.new(0, 5, 0), "Arena (" .. resolveMap.Name .. ")"
            end
        end

        local gunDrop = workspace:FindFirstChild("GunDrop", true)
        if gunDrop and gunDrop:IsA("BasePart") then
            return gunDrop.CFrame + Vector3.new(0, 3, 0), "Arena (GunDrop)"
        end
        local coinServer = workspace:FindFirstChild("Coin_Server", true) or workspace:FindFirstChild("CoinVisual", true)
        if coinServer and coinServer:IsA("BasePart") and not fn43(coinServer.Parent) then
            return coinServer.CFrame + Vector3.new(0, 3, 0), "Arena (Coins)"
        end
        local flag7 = typeof(ctx.fn30) == "function" and ctx.fn30()

        if flag7 and flag7 ~= localPlayer and flag7.Character then
            local humanoidRootPart = flag7.Character:FindFirstChild("HumanoidRootPart")
            if humanoidRootPart and humanoidRootPart:IsA("BasePart") then
                return humanoidRootPart.CFrame + Vector3.new(0, 3.5, 0), "Arena (Near Murderer)"
            end
        end

        local flag8 = typeof(ctx.fn31) == "function" and ctx.fn31()

        if flag8 and flag8 ~= localPlayer and flag8.Character then
            local humanoidRootPart = flag8.Character:FindFirstChild("HumanoidRootPart")
            if humanoidRootPart and humanoidRootPart:IsA("BasePart") then
                return humanoidRootPart.CFrame + Vector3.new(0, 3.5, 0), "Arena (Near Sheriff)"
            end
        end

        return nil, nil
    end

    local function fn43()
        local v9, v10 = fn41()
        if v9 then
            return fn40(v9, v10 or "Lobby")
        end
        ctx.WindUI:Notify({ Title = "Error", Content = "Lobby not found.", Icon = "x", Duration = 2 })
        return false
    end

    local function fn44()
        local v9, v10 = fn42()
        if v9 then
            return fn40(v9, v10 or "Game Arena")
        end
        ctx.WindUI:Notify({ Title = "Error", Content = "No active game arena map found.", Icon = "x", Duration = 2 })
        return false
    end

    local function resolveVotePads()
        local lobbyNames =
            { "RegularLobby", "Lobby", "NormalLobby", "SummerLobby", "HalloweenLobby", "ChristmasLobby", "EasterLobby" }
        for _, name in ipairs(lobbyNames) do
            local lob = workspace:FindFirstChild(name)
            if lob then
                if lob:FindFirstChild("VotePad1") then
                    return lob
                end
                local vp = lob:FindFirstChild("VotePads")
                if vp and vp:FindFirstChild("VotePad1") then
                    return vp
                end
            end
        end
        local pad1 = workspace:FindFirstChild("VotePad1", true)
        return pad1 and pad1.Parent or nil
    end

    local function resolveVotingPad(selection)
        local vp = resolveVotePads()
        if not vp then
            return nil
        end
        local str = tostring(selection or "1")
        local num = str:match("%d") or "1"
        return vp:FindFirstChild("VotePad" .. num)
    end

    local function getBoardCFrame(pad)
        if not pad then
            return nil
        end
        local padPart = pad:FindFirstChild("Pad")
        if not padPart or not padPart:IsA("BasePart") then
            return nil
        end
        local adornee = pad:FindFirstChild("MapInfoGui") and pad.MapInfoGui.Adornee
        local targetPos = padPart.Position + Vector3.new(0, 3, 0)
        if adornee and adornee:IsA("BasePart") then
            return CFrame.lookAt(targetPos, Vector3.new(adornee.Position.X, targetPos.Y, adornee.Position.Z))
        end
        return padPart.CFrame + Vector3.new(0, 3, 0)
    end

    local function getPadVotes(pad)
        if not pad then
            return 0
        end
        local vi = pad:FindFirstChild("VoteInfoGui")
        local container = vi and vi:FindFirstChild("Container")
        local votesLabel = container and container:FindFirstChild("Votes")
        if votesLabel and votesLabel:IsA("TextLabel") then
            local num = tonumber(votesLabel.Text:match("%d+"))
            return num or 0
        end
        return 0
    end

    local function isVotingActive()
        local vp = resolveVotePads()
        if not vp then
            return false
        end
        for i = 1, 3 do
            local pad = vp:FindFirstChild("VotePad" .. i)
            local vi = pad and pad:FindFirstChild("VoteInfoGui")
            if vi and vi:IsA("SurfaceGui") and vi.Enabled then
                return true
            end
        end
        return false
    end

    local function teleportToVotePad(cf)
        local character_ = localPlayer.Character
        local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
        local humanoidRootPart = character_ and character_:FindFirstChild("HumanoidRootPart")
        if not character_ or not humanoid or humanoid.Health <= 0 or not humanoidRootPart then
            return false
        end
        pcall(function()
            humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
            humanoidRootPart.AssemblyAngularVelocity = Vector3.zero
            character_:PivotTo(cf)
            humanoidRootPart.CFrame = cf
        end)
        return true
    end

    local function resetCharacterForVote()
        local character_ = localPlayer.Character
        local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
        if humanoid and humanoid.Health > 0 then
            pcall(function()
                humanoid.Health = 0
            end)
            if humanoid.Health > 0 then
                pcall(function()
                    character_:BreakJoints()
                end)
            end
        end
    end

    local function waitForRespawn(timeout)
        local deadline = os.clock() + (timeout or 6)
        while os.clock() < deadline and Hub.AutoMapVote.enabled do
            local character_ = localPlayer.Character
            local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
            local humanoidRootPart = character_ and character_:FindFirstChild("HumanoidRootPart")
            if character_ and humanoid and humanoidRootPart and humanoid.Health > 0 then
                task.wait(0.12)
                return character_
            end
            task.wait(0.05)
        end
        return localPlayer.Character
    end

    local function runAutoMapVoteCycle()
        while Hub.AutoMapVote.enabled do
            if not isVotingActive() then
                task.wait(0.5)
                continue
            end

            local pad = resolveVotingPad(Hub.AutoMapVote.board)
            if not pad then
                task.wait(0.5)
                continue
            end

            local cf = getBoardCFrame(pad)
            if not cf then
                task.wait(0.5)
                continue
            end

            local startVotes = getPadVotes(pad)
            teleportToVotePad(cf)

            local voteRose = false
            local waitStart = os.clock()
            while Hub.AutoMapVote.enabled and isVotingActive() and (os.clock() - waitStart < 3) do
                if getPadVotes(pad) > startVotes then
                    voteRose = true
                    break
                end
                if os.clock() - waitStart > 1.2 then
                    teleportToVotePad(cf)
                end
                task.wait(0.05)
            end

            if voteRose and Hub.AutoMapVote.enabled and isVotingActive() then
                resetCharacterForVote()
                waitForRespawn(6)
            else
                task.wait(0.2)
            end
        end
    end

    local function teleportToVotingBoard()
        local pad = resolveVotingPad(Hub.AutoMapVote.board)
        local cf = getBoardCFrame(pad)
        if cf then
            local mapName = pad:FindFirstChild("VoteInfoGui")
                and pad.VoteInfoGui:FindFirstChild("Container")
                and pad.VoteInfoGui.Container:FindFirstChild("MapName")
                and pad.VoteInfoGui.Container.MapName.Text
            local label = Hub.AutoMapVote.board
            if mapName and mapName ~= "" then
                label ..= " (" .. mapName .. ")"
            end
            return fn40(cf, label)
        end
        ctx.WindUI:Notify({ Title = "Error", Content = "Voting board not found.", Icon = "x", Duration = 2 })
        return false
    end

    local function fn45(arg)
        local v9 = Players:FindFirstChild(arg)
        if not v9 or not v9.Character then
            ctx.WindUI:Notify({ Title = "Error", Content = "Player not found", Icon = "x", Duration = 1.5 })
            return
        end
        local humanoidRootPart = v9.Character:FindFirstChild("HumanoidRootPart")
        if not humanoidRootPart then
            return
        end
        local character_ = localPlayer.Character
        character_ = character_ and character_:FindFirstChild("HumanoidRootPart")
        if not character_ then
            return
        end
        character_.CFrame = humanoidRootPart.CFrame + Vector3.new(0, 3, 0)
    end

    ctx.getPlayerNames = function()
        local tbl7 = {}

        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= localPlayer then
                table.insert(tbl7, player.Name)
            end
        end

        table.sort(tbl7)
        return tbl7
    end

    local v9 = nil
    ctx.flingDropdown = nil
    local v11 = nil
    Hub.RefreshingPlayerDropdown = false

    local function fn47(arg, arg2)
        if not arg then
            return
        end
        local flag7 = false

        if arg.SetValues then
            flag7 = pcall(function()
                arg:SetValues(arg2)
            end)
        end

        if not flag7 and arg.Refresh then
            flag7 = pcall(function()
                arg:Refresh(arg2)
            end)
        end

        if not flag7 and arg.Update then
            pcall(function()
                arg:Update(arg2)
            end)
        end
    end

    local function fn48()
        Hub.RefreshingPlayerDropdown = true
        local tbl7 = ctx.getPlayerNames()

        if #tbl7 == 0 then
            tbl7 = { "(No other players)" }
        end

        fn47(v9, tbl7)
        fn47(ctx.flingDropdown, tbl7)

        if v11 and not Players:FindFirstChild(v11) then
            v11 = nil
        end

        if Hub.SelectedFlingName and not Players:FindFirstChild(Hub.SelectedFlingName) then
            Hub.SelectedFlingName = nil
        end

        task.defer(function()
            Hub.RefreshingPlayerDropdown = false
        end)
    end

    local function fn49()
        local tbl7 = {
            enabled = false,
            generation = 0,
            connections = {},
            restoreItems = {},
            processed = setmetatable({}, { __mode = "k" }),
            stats = { parts = 0, textures = 0, effects = 0 },
        }

        local function fn50(arg, arg2)
            local stats = tbl7.stats
            stats[arg2] = stats[arg2] + 1
        end

        local function fn51(arg, arg2, arg3)
            if not arg then
                return false
            end

            local ok, result = pcall(function()
                return arg[arg2]
            end)

            if not ok then
                return false
            end

            if result == arg3 then
                return true
            end
            table.insert(tbl7.restoreItems, arg)
            table.insert(tbl7.restoreItems, arg2)
            table.insert(tbl7.restoreItems, result)

            return pcall(function()
                arg[arg2] = arg3
            end)
        end

        local function fn52(arg)
            if not arg then
                return false
            end

            while arg and arg ~= workspace do
                if arg:IsA("Model") then
                    if Players:GetPlayerFromCharacter(arg) then
                        return true
                    end
                    local v12 = Players:FindFirstChild(arg.Name)
                    local flag7

                    if v12 then
                        flag7 = v12.Character == arg or arg:FindFirstChildOfClass("Humanoid") ~= nil
                    else
                        flag7 = v12
                    end

                    if flag7 then
                        return true
                    end
                end

                arg = arg.Parent
            end

            return false
        end

        local function fn53(arg)
            if not tbl7.enabled or not arg or fn52(arg) or tbl7.processed[arg] then
                return
            end
            tbl7.processed[arg] = true

            if arg:IsA("BasePart") then
                fn51(arg, "Material", Enum.Material.SmoothPlastic)
                fn50(arg, "parts")

                if arg:IsA("MeshPart") then
                    fn51(arg, "TextureID", "")
                    fn50(arg, "textures")
                end
            elseif arg:IsA("Decal") or arg:IsA("Texture") then
                fn51(arg, "Texture", "")
                fn51(arg, "Transparency", 1)
                fn50(arg, "textures")
            elseif arg:IsA("SurfaceAppearance") then
                fn51(arg, "ColorMap", "")
                fn51(arg, "MetalnessMap", "")
                fn51(arg, "NormalMap", "")
                fn51(arg, "RoughnessMap", "")
                fn50(arg, "textures")
            elseif
                arg:IsA("ParticleEmitter")
                or arg:IsA("Smoke")
                or arg:IsA("Sparkles")
                or arg:IsA("Fire")
                or arg:IsA("Trail")
                or arg:IsA("Beam")
            then
                fn51(arg, "Enabled", false)
                fn50(arg, "effects")
            end
        end

        local function fn54()
            local restoreItems = tbl7.restoreItems

            for i = #restoreItems - 2, 1, -3 do
                local v12 = restoreItems[i]
                local v13 = restoreItems[i + 1]
                local v14 = restoreItems[i + 2]

                if v12 and v12.Parent then
                    pcall(function()
                        v12[v13] = v14
                    end)
                end
            end

            table.clear(restoreItems)
        end

        Hub.SetFPSBoost = function(enabled, arg)
            enabled = enabled and true or false
            if tbl7.enabled == enabled then
                return
            end
            tbl7.enabled = enabled
            tbl7.generation = tbl7.generation + 1
            local generation = tbl7.generation

            for i = #tbl7.connections, 1, -1 do
                local v12 = tbl7.connections[i]
                tbl7.connections[i] = nil

                if v12 and v12.Connected then
                    pcall(function()
                        v12:Disconnect()
                    end)
                end
            end

            if not enabled then
                fn54()
                tbl7.processed = setmetatable({}, { __mode = "k" })

                if not arg then
                    ctx.WindUI:Notify({
                        Title = "Anti Lag",
                        Content = "Original materials, textures and particle effects restored.",
                        Icon = "rotate-ccw",
                        Duration = 2.5,
                    })
                end

                return
            end

            table.clear(tbl7.restoreItems)
            tbl7.processed = setmetatable({}, { __mode = "k" })
            tbl7.stats = { parts = 0, textures = 0, effects = 0 }

            table.insert(
                tbl7.connections,
                workspace.DescendantAdded:Connect(function(descendant)
                    task.defer(function()
                        if tbl7.enabled and tbl7.generation == generation then
                            fn53(descendant)
                        end
                    end)
                end)
            )

            task.spawn(function()
                local n2 = 0

                local function fn55(arg2)
                    for _, descendant in ipairs(arg2:GetDescendants()) do
                        if not tbl7.enabled or tbl7.generation ~= generation then
                            return false
                        end
                        fn53(descendant)
                        n2 += 1

                        if n2 % 200 == 0 then
                            RunService.Heartbeat:Wait()
                        end
                    end

                    return true
                end

                if fn55(workspace) and tbl7.enabled and tbl7.generation == generation and not arg then
                    ctx.WindUI:Notify({
                        Title = "Anti Lag",
                        Content = string.format(
                            "Reduced %d parts, %d textures and %d particle effects. Lighting was preserved.",
                            tbl7.stats.parts,
                            tbl7.stats.textures,
                            tbl7.stats.effects
                        ),
                        Icon = "gauge",
                        Duration = 3,
                    })
                end
            end)
        end
    end

    fn49()

    local function fn50()
        local character_ = localPlayer.Character
        character_ = character_ and character_:FindFirstChild("HumanoidRootPart")
        if not character_ then
            return nil
        end
        local huge = math.huge
        local v12 = nil

        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= localPlayer and player.Character and ctx.fn26(player) and not ctx.fn25(player) then
                local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")

                if humanoidRootPart then
                    local magnitude = (character_.Position - humanoidRootPart.Position).Magnitude

                    if magnitude < huge then
                        huge = magnitude
                        v12 = player
                    end
                end
            end
        end

        if not v12 then
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= localPlayer and player.Character and ctx.fn26(player) then
                    local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")

                    if humanoidRootPart then
                        local magnitude = (character_.Position - humanoidRootPart.Position).Magnitude

                        if magnitude < huge then
                            huge = magnitude
                            v12 = player
                        end
                    end
                end
            end
        end

        return v12
    end

    local function fn51(arg)
        local character_ = localPlayer.Character
        local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
        local humanoidRootPart = character_ and character_:FindFirstChild("HumanoidRootPart")
        if not (character_ and humanoid and humanoidRootPart) then
            return false
        end
        local knife = character_:FindFirstChild("Knife")
            or character_:FindFirstChild("ZombieKnife")
            or character_:FindFirstChild("Claws")

        if not knife then
            local backpack = localPlayer:FindFirstChildOfClass("Backpack")
            backpack = backpack
                and (
                    backpack:FindFirstChild("Knife")
                    or backpack:FindFirstChild("ZombieKnife")
                    or backpack:FindFirstChild("Claws")
                )

            if backpack then
                humanoid:EquipTool(backpack)
                task.wait(0.05)
                knife = character_:FindFirstChild("Knife")
                    or character_:FindFirstChild("ZombieKnife")
                    or character_:FindFirstChild("Claws")
                    or backpack
            end
        end

        local isMurderer = ctx.fn28(localPlayer) == "Murderer"
            or ctx.fn28(localPlayer) == "Zombie"
            or knife ~= nil
            or (
                localPlayer:FindFirstChildOfClass("Backpack")
                and (
                    localPlayer.Backpack:FindFirstChild("Knife") ~= nil
                    or localPlayer.Backpack:FindFirstChild("ZombieKnife") ~= nil
                    or localPlayer.Backpack:FindFirstChild("Claws") ~= nil
                )
            )
        if not isMurderer then
            if not arg then
                ctx.WindUI:Notify({
                    Title = "Error",
                    Content = "You must be Murderer for this",
                    Icon = "x",
                    Duration = 1.5,
                })
            end

            return false
        end

        if not knife then
            if not arg then
                ctx.WindUI:Notify({ Title = "Error", Content = "Knife not found", Icon = "x", Duration = 1.5 })
            end

            return false
        end

        local v12 = fn50()

        if not v12 or not v12.Character then
            if not arg then
                ctx.WindUI:Notify({ Title = "Error", Content = "No target found", Icon = "x", Duration = 1.5 })
            end

            return false
        end

        local humanoidRootPart2 = v12.Character:FindFirstChild("HumanoidRootPart")
        local humanoid2 = v12.Character:FindFirstChildOfClass("Humanoid")
        if not humanoidRootPart2 then
            return false
        end
        local rightHand = character_:FindFirstChild("RightHand") or character_:FindFirstChild("Right Arm")
        local position = rightHand and rightHand.Position or humanoidRootPart.Position
        local moveDirection = humanoid2 and humanoid2.MoveDirection or Vector3.new()
        local n2 = (Hub.AutoShootState and Hub.AutoShootState.offset or 2.8) + 1
        local n3 = humanoidRootPart2.Position
            + humanoidRootPart2.AssemblyLinearVelocity * Vector3.new(0.75, 0.5, 0.75) * n2 / 15
            + moveDirection * n2

        local behindWalls = Hub.ThrowKnifeButtonState.mode == "Behind Walls"
        if behindWalls then
            local unit

            if moveDirection.Magnitude <= 0.001 then
                local n4 = humanoidRootPart2.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
                unit = n4.Magnitude > 0.001 and n4.Unit or humanoidRootPart2.CFrame.LookVector
            else
                unit = moveDirection.Unit
            end

            position = n3 + unit * 1.35 + Vector3.new(0, 0.8, 0)
            local raycastWeapon = Hub.CoinFarm and Hub.CoinFarm.RaycastWeapon
            if type(raycastWeapon) == "function" then
                local extraIgnore = { v12.Character, knife }
                local candidates = {
                    position - n3,
                    Vector3.new(2, 0.35, 0),
                    Vector3.new(-2, 0.35, 0),
                    Vector3.new(0, 0.35, 2),
                    Vector3.new(0, 0.35, -2),
                    Vector3.new(0, 2.2, 0),
                }
                for _, off in ipairs(candidates) do
                    local cand = n3 + off
                    if not raycastWeapon(n3, off, extraIgnore) and not raycastWeapon(cand, n3 - cand, extraIgnore) then
                        position = cand
                        break
                    end
                end
            end
        end

        local events = knife:FindFirstChild("Events") or knife:WaitForChild("Events", 1)
        local knifeThrown

        if events then
            knifeThrown = events:FindFirstChild("KnifeThrown") or events:WaitForChild("KnifeThrown", 1)
        else
            knifeThrown = events
        end

        if not knifeThrown or not knifeThrown:IsA("RemoteEvent") then
            if not arg then
                ctx.WindUI:Notify({ Title = "Error", Content = "Knife remote not found", Icon = "x", Duration = 1.5 })
            end

            return false
        end

        local originCFrame
        if behindWalls then
            originCFrame = (n3 - position).Magnitude > 0.01 and CFrame.lookAt(position, n3) or CFrame.new(position)
        else
            local handle = knife:FindFirstChild("Handle")
            originCFrame = handle and handle.CFrame or CFrame.new(position)
        end

        local ok = pcall(function()
            knifeThrown:FireServer(originCFrame, CFrame.new(n3))
        end)

        if not ok and not arg then
            ctx.WindUI:Notify({ Title = "Error", Content = "Throw failed", Icon = "x", Duration = 1.5 })
        end

        return ok
    end

    local function fn52()
        Hub.TouchButtons.Destroy(Hub.ThrowKnifeButtonState)
    end

    local function fn53()
        Hub.TouchButtons.ToggleThrowKnifeButton(true)
    end

    Hub.TriggerThrowKnifeInput = function()
        local throwKnifeButtonState = Hub.ThrowKnifeButtonState
        local now = tick()
        if throwKnifeButtonState.inputBusy or now < throwKnifeButtonState.nextInputAt then
            return false
        end
        throwKnifeButtonState.inputBusy = true
        throwKnifeButtonState.nextInputAt = now + throwKnifeButtonState.inputCooldown

        task.spawn(function()
            pcall(fn51, false)
            throwKnifeButtonState.inputBusy = false
        end)

        return true
    end

    Hub.ToggleThrowKnifeButton = function(arg)
        Hub.TouchButtons.ToggleThrowKnifeButton(arg)
    end

    budgetYield()

    ctx.Tabs.Teleports:Button({
        Title = "TP to Murderer",
        Callback = function()
            fn39("Murderer")
        end,
    })

    ctx.Tabs.Teleports:Button({
        Title = "TP to Sheriff",
        Callback = function()
            fn39("Sheriff")
        end,
    })

    ctx.Tabs.Teleports:Button({
        Title = "TP to Gun",
        Callback = function()
            fn39("Gun")
        end,
    })

    ctx.Tabs.Teleports:Button({
        Title = "TP to Safezone",
        Callback = function()
            ctx.fn23()
        end,
    })

    ctx.Tabs.Teleports:Button({
        Title = "TP to Lobby",
        Callback = function()
            fn43()
        end,
    })

    ctx.Tabs.Teleports:Button({
        Title = "TP to Game Arena",
        Callback = function()
            fn44()
        end,
    })

    ctx.Tabs.Teleports:Button({
        Title = "TP to Voting Board",
        Callback = function()
            teleportToVotingBoard()
        end,
    })

    ctx.Tabs.Teleports:Divider()
    budgetYield()

    Hub.AutoMapVote.control = ctx.Tabs.Teleports:Toggle({
        Title = "Auto Map Vote",
        Flag = "Teleports_AutoMapVote",
        Default = false,
        Callback = function(arg)
            Hub.AutoMapVote.enabled = arg and true or false
            if Hub.AutoMapVote.enabled then
                if not Hub.AutoMapVote.thread then
                    Hub.AutoMapVote.thread = task.spawn(function()
                        runAutoMapVoteCycle()
                        Hub.AutoMapVote.thread = nil
                    end)
                end
            else
                Hub.AutoMapVote.thread = nil
            end
        end,
    })

    Hub.AutoMapVote.boardControl = ctx.Tabs.Teleports:Dropdown({
        Title = "Voting Board",
        Flag = "Teleports_VotingBoard",
        Values = { "Board 1", "Board 2", "Board 3" },
        Value = Hub.AutoMapVote.board,
        Callback = function(arg)
            Hub.AutoMapVote.board = arg or "Board 1"
        end,
    })

    ctx.Tabs.Teleports:Divider()

    local function fn54()
        local v12 = ctx.getPlayerNames()
        if #v12 == 0 then
            return { "(No other players)" }
        end
        return v12
    end

    v9 = ctx.Tabs.Teleports:Dropdown({
        Title = "TP to Player",
        Values = fn54(),
        Value = nil,
        Callback = function(arg)
            if Hub.RefreshingPlayerDropdown then
                return
            end

            if not arg or arg == "(No other players)" then
                return
            end
            v11 = arg
            fn45(arg)
        end,
    })

    ctx.Tabs.Teleports:Button({
        Title = "Refresh Player List",
        Callback = function()
            fn48()
        end,
    })

    trackConn(Players.PlayerAdded:Connect(function()
        task.defer(fn48)
    end))
end
