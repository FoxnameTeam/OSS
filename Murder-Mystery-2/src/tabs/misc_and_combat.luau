return function(ctx)
    local Hub = ctx.Hub
    local Players = ctx.Players
    local RunService = ctx.RunService
    local budgetYield = ctx.budgetYield
    local localPlayer = ctx.localPlayer
    local tbl2 = ctx.tbl2
    local trackConn = ctx.trackConn
    trackConn(Players.PlayerRemoving:Connect(function(player)
        if Hub.SelectedFlingName and player and player.Name == Hub.SelectedFlingName then
            Hub.SelectedFlingName = nil
            ctx.fn21()
        end
    end))

    Hub.FrozenPlayers = {}
    Hub.FrozenPlayerReleaseIds = {}
    Hub.KnifeAuraFrozenPlayers = {}
    Hub.KnifeAuraReleaseId = 0

    Hub.CoinFarm.runKnifeAura = function(arg)
        local v12 = Hub.CoinFarm.GetCachedRole(localPlayer)
        local character_ = localPlayer.Character
        local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
        local humanoidRootPart = character_ and character_:FindFirstChild("HumanoidRootPart")
        local backpack = localPlayer:FindFirstChildOfClass("Backpack")
        local knife = character_
            and (
                character_:FindFirstChild("Knife")
                or character_:FindFirstChild("ZombieKnife")
                or character_:FindFirstChild("Claws")
            )
        backpack = backpack
            and (
                backpack:FindFirstChild("Knife")
                or backpack:FindFirstChild("ZombieKnife")
                or backpack:FindFirstChild("Claws")
            )
        local flag7 = v12 ~= "Murderer" and v12 ~= "Zombie"

        if flag7 then
            flag7 = not (knife or backpack)
        end

        if flag7 then
            return false
        end
        local flag8 = not character_ or not humanoid or humanoid.Health <= 0 or not humanoidRootPart

        if not flag8 then
            flag8 = not (knife or backpack)
        end

        if flag8 then
            return false
        end

        if not ctx.fn23() then
            return false
        end
        task.wait(0.15)
        local character_2 = localPlayer.Character
        local humanoid2 = character_2 and character_2:FindFirstChildOfClass("Humanoid")
        local humanoidRootPart2 = character_2 and character_2:FindFirstChild("HumanoidRootPart")
        local backpack2 = localPlayer:FindFirstChildOfClass("Backpack")
        local knife2 = character_2
            and (
                character_2:FindFirstChild("Knife")
                or character_2:FindFirstChild("ZombieKnife")
                or character_2:FindFirstChild("Claws")
            )
        backpack2 = backpack2
            and (
                backpack2:FindFirstChild("Knife")
                or backpack2:FindFirstChild("ZombieKnife")
                or backpack2:FindFirstChild("Claws")
            )
        local flag9 = not character_2 or not humanoid2 or humanoid2.Health <= 0 or not humanoidRootPart2
        local flag10

        if flag9 then
            flag10 = flag9
        else
            flag10 = not (knife2 or backpack2)
        end

        if flag10 then
            return false
        end

        if not knife2 then
            humanoid2:EquipTool(backpack2)
            task.wait(0.15)
            knife2 = character_2:FindFirstChild("Knife")
                or character_2:FindFirstChild("ZombieKnife")
                or character_2:FindFirstChild("Claws")
        end

        if not knife2 or not knife2:IsA("Tool") then
            return false
        end
        local stab = knife2:FindFirstChild("Stab")
        local events = knife2:FindFirstChild("Events") or knife2:WaitForChild("Events", 0.5)
        local knifeStabbed = events and events:FindFirstChild("KnifeStabbed")
        local flag11 = not (stab and stab:IsA("RemoteEvent"))

        if flag11 then
            flag11 = not (knifeStabbed and knifeStabbed:IsA("RemoteEvent"))
        end

        if flag11 then
            return false
        end

        local function fn55(arg2)
            if not arg2 or arg2 == localPlayer then
                return false
            end

            if ctx.fn6(arg2) and not ctx.isOwner then
                ctx.fn7("kill")
                return false
            end
            local v13 = Hub.RoleState.cache[arg2.Name]
                or Hub.RoleState.cache[tostring(arg2.UserId)]
                or Hub.RoleState.cache[arg2.UserId]
            if type(v13) == "table" then
                return v13.Dead ~= true and v13.Role ~= "Murderer" and v13.Role ~= "Zombie"
            end
            return not ctx.fn25(arg2)
        end

        local tbl7 = {}
        local cFrame = humanoidRootPart2.CFrame + humanoidRootPart2.CFrame.LookVector * 2

        for _, player in ipairs(Players:GetPlayers()) do
            local character_3 = player.Character
            local humanoid3 = character_3 and character_3:FindFirstChildOfClass("Humanoid")
            local humanoidRootPart3 = character_3 and character_3:FindFirstChild("HumanoidRootPart")

            if
                fn55(player)
                and humanoid3
                and humanoid3.Health > 0
                and humanoidRootPart3
                and character_3:IsDescendantOf(workspace)
            then
                table.insert(tbl7, { root = humanoidRootPart3, anchored = humanoidRootPart3.Anchored })
                humanoidRootPart3.Anchored = true
                humanoidRootPart3.CFrame = cFrame
            end
        end

        local flag12 = #tbl7 > 0
        local flag13 = false

        if flag12 then
            task.wait(0.15)

            if
                Hub.CoinFarm.endRoundGeneration == arg
                and Hub.CoinFarm.enabled
                and Hub.CoinFarm.endRoundEnabled
                and Hub.CoinFarm.bagFull
                and knife2.Parent
                and humanoid2.Health > 0
            then
                for i = 1, 3 do
                    if not (Hub.CoinFarm.endRoundGeneration ~= arg or not Hub.RoundState.active) then
                        local cFrame2 = humanoidRootPart2.CFrame + humanoidRootPart2.CFrame.LookVector * 2

                        for _, v13 in ipairs(tbl7) do
                            if v13.root and v13.root.Parent then
                                v13.root.Anchored = true
                                v13.root.CFrame = cFrame2
                            end
                        end

                        local ok = pcall(function()
                            knife2:Activate()

                            if stab and stab:IsA("RemoteEvent") then
                                stab:FireServer("Slash")
                            else
                                knifeStabbed:FireServer()
                            end
                        end)

                        flag13 = flag13 or ok
                        task.wait(0.1)
                        continue
                    end

                    break
                end

                task.wait(0.25)
            end
        end

        for _, v13 in ipairs(tbl7) do
            if v13.root and v13.root.Parent then
                v13.root.Anchored = v13.anchored == true
            end
        end

        local n2 = 0

        for _, player in ipairs(Players:GetPlayers()) do
            if fn55(player) then
                local character_3 = player.Character
                character_3 = character_3 and character_3:FindFirstChildOfClass("Humanoid")

                if character_3 and character_3.Health > 0 then
                    n2 += 1
                end
            end
        end

        return flag12 and flag13 and n2 == 0
    end

    local function fn55(arg)
        local flag7 = arg == "Murderer" and ctx.fn30() or ctx.fn31()
        if not flag7 or flag7 == localPlayer then
            return
        end
        local character_ = localPlayer.Character
        character_ = character_ and character_:FindFirstChild("HumanoidRootPart")
        if not character_ then
            return
        end
        local character_2 = flag7.Character
        character_2 = character_2 and character_2:FindFirstChild("HumanoidRootPart")
        if not character_2 then
            return
        end
        character_2.Anchored = true
        character_2.CFrame = character_.CFrame + character_.CFrame.LookVector * 5
        Hub.FrozenPlayers[flag7] = character_2
        local n2 = (Hub.FrozenPlayerReleaseIds[flag7] or 0) + 1
        Hub.FrozenPlayerReleaseIds[flag7] = n2

        task.delay(15, function()
            if Hub.FrozenPlayerReleaseIds[flag7] ~= n2 then
                return
            end
            local v12 = Hub.FrozenPlayers[flag7]

            if v12 and v12.Parent then
                v12.Anchored = false
            end

            Hub.FrozenPlayers[flag7] = nil
            Hub.FrozenPlayerReleaseIds[flag7] = nil
        end)
    end

    budgetYield()

    ctx.Tabs.Combat:Section({ Title = "Murderer", TextXAlignment = "Center", TextSize = 17, Opened = true })

    tbl2.Murderer:Button({
        Title = "Bring + Freeze Sheriff",
        Desc = "Automatically unfreezes after 15 seconds",
        Callback = function()
            fn55("Sheriff")
        end,
    })

    ctx.Tabs.Player:Toggle({
        Title = "Spinbot",
        Flag = "Misc_Spinbot",
        Default = false,
        Callback = function(arg)
            Hub.Spinbot.SetEnabled(arg)
        end,
    })

    ctx.Tabs.Player:Slider({
        Title = "Spin Speed",
        Flag = "Misc_SpinbotSpeed",
        Value = { Min = 1, Max = 3, Default = Hub.Spinbot.speed },
        Step = 1,
        Callback = function(arg)
            Hub.Spinbot.speed = math.clamp(tonumber(arg) or 1, 1, 3)
        end,
    })

    tbl2.Murderer:Toggle({
        Title = "Hitbox Expander",
        Desc = "Works during knife stabs",
        Flag = "Misc_HitboxExpander",
        Default = false,
        Callback = function(arg)
            Hub.HitboxExpander.SetEnabled(arg)
        end,
    })

    tbl2.Murderer:Slider({
        Title = "Hitbox Size",
        Flag = "Misc_HitboxSize",
        Value = { Min = 2, Max = 50, Default = Hub.HitboxExpander.size },
        Step = 1,
        Callback = function(arg)
            Hub.HitboxExpander.size = math.clamp(tonumber(arg) or 6, 2, 50)

            if Hub.HitboxExpander.stabActive then
                Hub.HitboxExpander.ApplyAll()
            end
        end,
    })

    tbl2.Murderer:Toggle({
        Title = "Show Hitboxes",
        Flag = "Misc_ShowHitboxes",
        Default = false,
        Callback = function(arg)
            Hub.HitboxExpander.visible = arg and true or false

            if Hub.HitboxExpander.stabActive then
                Hub.HitboxExpander.ApplyAll()
            end
        end,
    })

    tbl2.General:Toggle({
        Title = "Avoid Murderer",
        Flag = "General_AvoidMurderer",
        Default = false,
        Callback = function(arg)
            local avoidMurderer = Hub.AvoidMurderer
            avoidMurderer.enabled = arg and true or false
            avoidMurderer.nextTeleportAt = 0
            avoidMurderer.accumulator = 0

            if avoidMurderer.connection then
                avoidMurderer.connection:Disconnect()
                avoidMurderer.connection = nil
            end

            if not avoidMurderer.enabled then
                return
            end

            avoidMurderer.connection = RunService.Heartbeat:Connect(function(deltaTime)
                avoidMurderer.accumulator = avoidMurderer.accumulator + deltaTime
                if avoidMurderer.accumulator < 0.15 then
                    return
                end
                avoidMurderer.accumulator = 0
                if os.clock() < (avoidMurderer.nextTeleportAt or 0) then
                    return
                end
                if type(Hub.RoleState.cache) ~= "table" or next(Hub.RoleState.cache) == nil then
                    Hub.RoleState.Sync(false)
                end
                if not Hub.RoundState.active or not Hub.CoinFarm.IsLocalPlayerInRound() then
                    return
                end
                local myRole = Hub.CoinFarm.GetCachedRole(localPlayer)
                if myRole == "Murderer" or myRole == "Zombie" then
                    return
                end
                local character_ = localPlayer.Character
                local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
                character_ = character_ and character_:FindFirstChild("HumanoidRootPart")
                if not humanoid or humanoid.Health <= 0 or not character_ then
                    return
                end
                local v12 = Hub.CoinFarm.GetMurdererRoot(character_.Position)
                local murdHum = v12 and v12.Parent and v12.Parent:FindFirstChildOfClass("Humanoid")
                local curDist = v12 and (v12.Position - character_.Position).Magnitude or math.huge
                if not v12 or (murdHum and murdHum.Health <= 0) or curDist > avoidMurderer.distance then
                    return
                end
                local v13 = Hub.CoinFarm.ResolveMap()
                if not v13 then
                    return
                end
                local v14 = Hub.CoinFarm.GetFurthestSpawn(v13, v12.Position)
                if not v14 then
                    return
                end
                local furDist = (v14.Position - v12.Position).Magnitude
                if furDist <= curDist + 4 and not (curDist < 15 and furDist > curDist + 1) then
                    return
                end
                avoidMurderer.nextTeleportAt = os.clock() + 1.2
                Hub.CoinFarm.CancelTween()
                Hub.CoinFarm.currentCoin = nil
                if Hub.CoinFarm.stabilizer then
                    pcall(function()
                        Hub.CoinFarm.stabilizer:Destroy()
                    end)
                    Hub.CoinFarm.stabilizer = nil
                end
                Hub.CoinFarm.stabilizerRoot = nil
                local safeHeight = v14.Size.Y * 0.5 + character_.Size.Y * 0.5 + 3.0
                local targetPos = v14.Position + Vector3.new(0, safeHeight, 0)
                local rayParams = RaycastParams.new()
                rayParams.FilterType = Enum.RaycastFilterType.Exclude
                rayParams.RespectCanCollide = true
                rayParams.FilterDescendantsInstances = character_.Parent and { character_.Parent } or { character_ }
                local floorHit =
                    workspace:Raycast(v14.Position + Vector3.new(0, 2.5, 0), Vector3.new(0, -12, 0), rayParams)
                if floorHit then
                    local floorY = math.max(floorHit.Position.Y, v14.Position.Y - v14.Size.Y * 0.5)
                    targetPos = Vector3.new(
                        v14.Position.X,
                        floorY + (humanoid.HipHeight > 0 and humanoid.HipHeight or 2) + character_.Size.Y * 0.5 + 0.5,
                        v14.Position.Z
                    )
                end
                character_.AssemblyLinearVelocity = Vector3.zero
                character_.AssemblyAngularVelocity = Vector3.zero
                character_.CFrame = CFrame.new(targetPos)
                if Hub.CoinFarm.ReleaseTravelNoclip then
                    Hub.CoinFarm.ReleaseTravelNoclip(false)
                end
                if not Hub.FlyEnabled then
                    humanoid.PlatformStand = false
                end
                Hub.CoinFarm.evasionGraceUntil = math.max(Hub.CoinFarm.evasionGraceUntil or 0, os.clock() + 1.2)
                Hub.CoinFarm.nextCoin = nil
            end)
        end,
    })

    tbl2.General:Slider({
        Title = "Avoid Murderer Distance",
        Flag = "General_AvoidMurdererDistance",
        Value = { Min = 10, Max = 150, Default = 35 },
        Step = 1,
        Callback = function(arg)
            Hub.AvoidMurderer.distance = math.clamp(tonumber(arg) or 35, 10, 150)
        end,
    })

    Hub.ShowTimerControl = ctx.Tabs.Misc:Toggle({
        Title = "Show Timer",
        Flag = "Misc_ShowTimer",
        Default = false,
        Callback = function(arg)
            if Hub.ShowTimerForcedByXPFarm and not arg then
                Hub.ShowLockedDialog("Feature Locked", "Automatically enabled and locked while Farm XP is active.")
                if Hub.ShowTimerControl and type(Hub.ShowTimerControl.Set) == "function" then
                    task.defer(function()
                        Hub.ShowTimerControl:Set(true, false, true)
                    end)
                end
                return
            end
            Hub.ShowRoundTimer = arg and true or false

            if type(Hub.UpdateRoundTimer) == "function" then
                task.defer(Hub.UpdateRoundTimer)
            end
        end,
    })

    Hub.SetXPFarmTimerForced = function(arg)
        if arg then
            if not Hub.ShowTimerForcedByXPFarm then
                Hub.ShowTimerBeforeXPFarm = Hub.ShowRoundTimer
            end

            Hub.ShowTimerForcedByXPFarm = true
            Hub.ShowRoundTimer = true
            if Hub.ShowTimerControl and type(Hub.ShowTimerControl.Set) == "function" then
                Hub.ShowTimerControl:Set(true, false, true)
            end
        else
            if Hub.ShowTimerForcedByXPFarm then
                Hub.ShowTimerForcedByXPFarm = false
                Hub.ShowRoundTimer = Hub.ShowTimerBeforeXPFarm
                if Hub.ShowTimerControl and type(Hub.ShowTimerControl.Set) == "function" then
                    Hub.ShowTimerControl:Set(Hub.ShowTimerBeforeXPFarm, false, true)
                end
            end
        end

        if type(Hub.UpdateRoundTimer) == "function" then
            task.defer(Hub.UpdateRoundTimer)
        end
    end

    tbl2.General:Toggle({
        Title = "Mobile Quick Menu",
        Desc = "One compact button for Shoot, Throw, Get Gun, Bomb Jump, XRay, Aimlock and Wall Glitch.",
        Flag = "General_MobileQuickMenu",
        Default = false,
        Callback = function(arg)
            Hub.TouchButtons.ToggleQuickMenu(arg)
        end,
    })

    tbl2.General:Toggle({
        Title = "Get Gun Button",
        Flag = "General_GetGunButton",
        Default = false,
        Callback = function(arg)
            Hub.TouchButtons.ToggleGetGunButton(arg)
        end,
    })

    tbl2.General:Dropdown({
        Title = "Get Gun Button Size",
        Flag = "General_GetGunButtonSize",
        Values = { "Small", "Medium", "Large" },
        Value = Hub.GetGunButtonState.size,
        Callback = function(size)
            if Hub.TouchButtons.Sizes[size] then
                Hub.GetGunButtonState.size = size
                Hub.TouchButtons.ApplySize(Hub.GetGunButtonState.button, size, Hub.GetGunButtonState.shape)
            end
        end,
    })

    tbl2.General:Dropdown({
        Title = "Get Gun Button Shape",
        Flag = "General_GetGunButtonShape",
        Values = { "Square", "Rectangle" },
        Value = Hub.GetGunButtonState.shape,
        Callback = function(arg)
            Hub.GetGunButtonState.shape = arg == "Rectangle" and "Rectangle" or "Square"
            Hub.TouchButtons.ApplySize(
                Hub.GetGunButtonState.button,
                Hub.GetGunButtonState.size,
                Hub.GetGunButtonState.shape
            )
            Hub.TouchButtons.UpdateHoldHint(Hub.GetGunButtonState, Hub.GetGunButtonState.button)
        end,
    })

    tbl2.General:Colorpicker({
        Title = "Get Gun Icon Color",
        Flag = "General_GetGunButtonColor",
        Default = Hub.GetGunButtonState.outlineColor or Hub.TouchButtons.Theme.accentColor,
        Callback = function(outlineColor)
            Hub.GetGunButtonState.outlineColor = outlineColor
            Hub.TouchButtons.ApplyAppearance(Hub.GetGunButtonState.button, Hub.GetGunButtonState)
        end,
    })
    budgetYield()

    tbl2.General:Toggle({
        Title = "Get Gun Button Draggable",
        Flag = "General_GetGunButtonDraggable",
        Default = Hub.GetGunButtonState.draggable,
        Callback = function(arg)
            Hub.GetGunButtonState.draggable = arg and true or false
        end,
    })

    tbl2.General:Keybind({
        Title = "Get Gun Keybind",
        Flag = "General_GetGunKeybind",
        Value = "J",
        Callback = function()
            if Hub.TakeDroppedGunOnce then
                Hub.TakeDroppedGunOnce()
            end
        end,
    })

    tbl2.General:Toggle({
        Title = "Bomb Jump Button",
        Desc = "Jump and click Bomb Jump while you're in mid-air.",
        Flag = "General_BombJumpButton",
        Default = false,
        Callback = function(arg)
            Hub.TouchButtons.ToggleBombJumpButton(arg)
        end,
    })

    tbl2.General:Dropdown({
        Title = "Bomb Jump Button Size",
        Flag = "General_BombJumpButtonSize",
        Values = { "Small", "Medium", "Large" },
        Value = Hub.BombJumpButtonState.size,
        Callback = function(size)
            if Hub.TouchButtons.Sizes[size] then
                Hub.BombJumpButtonState.size = size
                Hub.TouchButtons.ApplySize(Hub.BombJumpButtonState.button, size, Hub.BombJumpButtonState.shape)
            end
        end,
    })

    tbl2.General:Dropdown({
        Title = "Bomb Jump Button Shape",
        Flag = "General_BombJumpButtonShape",
        Values = { "Square", "Rectangle" },
        Value = Hub.BombJumpButtonState.shape,
        Callback = function(arg)
            Hub.BombJumpButtonState.shape = arg == "Rectangle" and "Rectangle" or "Square"
            Hub.TouchButtons.ApplySize(
                Hub.BombJumpButtonState.button,
                Hub.BombJumpButtonState.size,
                Hub.BombJumpButtonState.shape
            )
            Hub.TouchButtons.UpdateHoldHint(Hub.BombJumpButtonState, Hub.BombJumpButtonState.button)
        end,
    })

    tbl2.General:Colorpicker({
        Title = "Bomb Jump Icon Color",
        Flag = "General_BombJumpButtonColor",
        Default = Hub.BombJumpButtonState.outlineColor or Hub.TouchButtons.Theme.accentColor,
        Callback = function(outlineColor)
            Hub.BombJumpButtonState.outlineColor = outlineColor
            Hub.TouchButtons.ApplyAppearance(Hub.BombJumpButtonState.button, Hub.BombJumpButtonState)
        end,
    })

    tbl2.General:Toggle({
        Title = "Bomb Jump Button Draggable",
        Flag = "General_BombJumpButtonDraggable",
        Default = Hub.BombJumpButtonState.draggable,
        Callback = function(arg)
            Hub.BombJumpButtonState.draggable = arg and true or false
        end,
    })

    tbl2.General:Keybind({
        Title = "Bomb Jump Keybind",
        Flag = "General_BombJumpKeybind",
        Value = "B",
        Callback = function()
            if Hub.RunBombJump then
                Hub.RunBombJump()
            end
        end,
    })

    local function fn56()
        local v12 = ctx.getPlayerNames()
        if #v12 == 0 then
            return { "(No other players)" }
        end
        return v12
    end

    ctx.flingDropdown = tbl2.General:Dropdown({
        Title = "Fling Target",
        Values = fn56(),
        Value = nil,
        Callback = function(selectedFlingName)
            if Hub.RefreshingPlayerDropdown then
                return
            end

            if not selectedFlingName or selectedFlingName == "(No other players)" then
                return
            end
            Hub.SelectedFlingName = selectedFlingName

            task.spawn(function()
                ctx.fn20(selectedFlingName)
            end)
        end,
    })

    tbl2.General:Button({
        Title = "Fling Sheriff",
        Callback = function()
            local Sheriff = ctx.fn29("Sheriff")
            if not Sheriff then
                ctx.fn19("Sheriff not found")
                return
            end

            task.spawn(function()
                ctx.fn20(Sheriff.Name)
            end)
        end,
    })

    tbl2.General:Button({
        Title = "Fling Murderer",
        Callback = function()
            local Murderer = ctx.fn29("Murderer")
            if not Murderer then
                ctx.fn19("Murderer not found")
                return
            end

            task.spawn(function()
                ctx.fn20(Murderer.Name)
            end)
        end,
    })

    tbl2.General:Button({
        Title = "Fling All Players",
        Callback = function()
            if Hub.FlingActive or Hub.FlingAllRunning then
                ctx.WindUI:Notify({
                    Title = "Fling All",
                    Content = "A fling is already running",
                    Icon = "loader",
                    Duration = 2,
                })
                return
            end
            Hub.FlingAllRunning = true

            task.spawn(function()
                local players = Players:GetPlayers()
                local n2 = 0
                local n3 = 0

                for _, player in ipairs(players) do
                    if not (not ctx.foxnameMM2Runtime.alive or false) then
                        if player ~= localPlayer and player.Parent and (ctx.isOwner or not ctx.fn6(player)) then
                            n2 += 1

                            if ctx.fn20(player.Name, nil, 1, true) then
                                n3 += 1
                            end

                            task.wait(0.1)
                        end

                        continue
                    end

                    break
                end

                Hub.FlingAllRunning = false

                ctx.WindUI:Notify({
                    Title = "Fling All",
                    Content = string.format("Tried %d player(s), flung %d", n2, n3),
                    Icon = "check",
                    Duration = 3,
                })
            end)
        end,
    })

    tbl2.General:Toggle({
        Title = "Anti Lag",
        Flag = "General_FPSBoost",
        Default = false,
        Callback = function(arg)
            Hub.SetFPSBoost(arg)
        end,
    })

    tbl2.General:Divider()

    tbl2.Murderer:Button({
        Title = "Knife Aura",
        Callback = function()
            if ctx.fn28(localPlayer) ~= "Murderer" then
                ctx.WindUI:Notify({
                    Title = "Error",
                    Content = "You must be Murderer for this",
                    Icon = "x",
                    Duration = 1.5,
                })
                return
            end
            local character_ = localPlayer.Character
            character_ = character_ and character_:FindFirstChild("HumanoidRootPart")
            if not character_ then
                return
            end
            Hub.KnifeAuraReleaseId = Hub.KnifeAuraReleaseId + 1
            local knifeAuraReleaseId = Hub.KnifeAuraReleaseId
            local n2 = 0

            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= localPlayer and ctx.fn6(player) and not ctx.isOwner and not ctx.fn25(player) then
                    ctx.fn7("kill")
                end

                local flag7 = player ~= localPlayer and not ctx.fn25(player)
                local flag8

                if flag7 then
                    local v9 = ctx.isOwner

                    if ctx.isOwner then
                        flag8 = v9
                    else
                        flag8 = not ctx.fn6(player)
                    end
                else
                    flag8 = flag7
                end

                if flag8 then
                    local character_2 = player.Character
                    character_2 = character_2 and character_2:FindFirstChild("HumanoidRootPart")

                    if character_2 then
                        character_2.Anchored = true
                        character_2.CFrame = character_.CFrame + character_.CFrame.LookVector * 5
                        Hub.KnifeAuraFrozenPlayers[player] = character_2
                        n2 += 1
                    end
                end
            end

            task.delay(30, function()
                if knifeAuraReleaseId ~= Hub.KnifeAuraReleaseId then
                    return
                end
                local n3 = 0

                for k, knifeAuraFrozenPlayer in pairs(Hub.KnifeAuraFrozenPlayers) do
                    if knifeAuraFrozenPlayer and knifeAuraFrozenPlayer.Parent then
                        knifeAuraFrozenPlayer.Anchored = false
                        n3 += 1
                    end

                    Hub.KnifeAuraFrozenPlayers[k] = nil
                end

                ctx.WindUI:Notify({
                    Title = "Knife Aura",
                    Content = "Released " .. tostring(n3) .. " player(s)",
                    Icon = "check",
                    Duration = 2,
                })
            end)

            ctx.WindUI:Notify({
                Title = "Done",
                Content = "Hostage applied to " .. tostring(n2) .. " player(s)",
                Icon = "check",
                Duration = 2,
            })
        end,
    })

    Hub.TouchButtons.ThrowKnifeToggleControl = tbl2.Murderer:Toggle({
        Title = "Throw Knife Button",
        Flag = "Murderer_ThrowKnifeButton",
        Default = Hub.ThrowKnifeButtonState.enabled,
        Callback = function(arg)
            Hub.TouchButtons.ToggleThrowKnifeButton(arg)
        end,
    })

    tbl2.Murderer:Dropdown({
        Title = "Throw Knife Mode",
        Flag = "Murderer_ThrowKnifeMode",
        Values = { "Normal", "Behind Walls" },
        Value = Hub.ThrowKnifeButtonState.mode,
        Callback = function(mode)
            if mode == "Normal" or mode == "Behind Walls" then
                Hub.ThrowKnifeButtonState.mode = mode
            end
        end,
    })

    tbl2.Murderer:Dropdown({
        Title = "Throw Knife Button Size",
        Flag = "Murderer_ThrowKnifeButtonSize",
        Values = { "Small", "Medium", "Large" },
        Value = Hub.ThrowKnifeButtonState.size,
        Callback = function(size)
            if Hub.TouchButtons.Sizes[size] then
                Hub.ThrowKnifeButtonState.size = size
                Hub.TouchButtons.ApplySize(Hub.ThrowKnifeButtonState.button, size, Hub.ThrowKnifeButtonState.shape)
            end
        end,
    })

    tbl2.Murderer:Dropdown({
        Title = "Throw Knife Button Shape",
        Flag = "Murderer_ThrowKnifeButtonShape",
        Values = { "Square", "Rectangle" },
        Value = Hub.ThrowKnifeButtonState.shape,
        Callback = function(arg)
            Hub.ThrowKnifeButtonState.shape = arg == "Rectangle" and "Rectangle" or "Square"
            Hub.TouchButtons.ApplySize(
                Hub.ThrowKnifeButtonState.button,
                Hub.ThrowKnifeButtonState.size,
                Hub.ThrowKnifeButtonState.shape
            )
            Hub.TouchButtons.UpdateHoldHint(Hub.ThrowKnifeButtonState, Hub.ThrowKnifeButtonState.button)
        end,
    })

    tbl2.Murderer:Colorpicker({
        Title = "Throw Knife Icon Color",
        Flag = "Murderer_ThrowKnifeButtonColor",
        Default = Hub.ThrowKnifeButtonState.outlineColor,
        Callback = function(outlineColor)
            Hub.ThrowKnifeButtonState.outlineColor = outlineColor
            Hub.TouchButtons.ApplyAppearance(Hub.ThrowKnifeButtonState.button, Hub.ThrowKnifeButtonState)
        end,
    })

    tbl2.Murderer:Toggle({
        Title = "Throw Knife Button Draggable",
        Flag = "Murderer_ThrowKnifeButtonDraggable",
        Default = Hub.ThrowKnifeButtonState.draggable,
        Callback = function(arg)
            Hub.ThrowKnifeButtonState.draggable = arg and true or false
        end,
    })

    tbl2.Murderer:Keybind({
        Title = "Throw Knife Keybind",
        Flag = "Murderer_ThrowKnifeKeybind",
        Value = "Z",
        Callback = function()
            if Hub.TriggerThrowKnifeInput then
                Hub.TriggerThrowKnifeInput()
            end
        end,
    })

    tbl2.Murderer:Divider()
    Hub.ApplyAutoLoadConfig = nil
end
