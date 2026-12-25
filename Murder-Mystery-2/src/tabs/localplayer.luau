return function(ctx)
    local Hub = ctx.Hub
    local budgetYield = ctx.budgetYield
    local localChar = ctx.localChar
    local localPlayer = ctx.localPlayer
    local trackConn = ctx.trackConn
    local function fn38(arg)
        Hub.PlayerFOV = math.clamp(tonumber(arg) or Hub.PlayerFOV or 70, 40, 120)
        local currentCamera2 = workspace.CurrentCamera

        if currentCamera2 then
            currentCamera2.FieldOfView = Hub.PlayerFOV
        end
    end

    budgetYield()

    ctx.Tabs.LocalPlayer:Slider({
        Title = "Field of View",
        Flag = "LocalPlayer_FieldOfView",
        Value = { Min = 40, Max = 120, Default = Hub.PlayerFOV },
        Step = 1,
        Callback = fn38,
    })

    ctx.Tabs.LocalPlayer:Slider({
        Title = "WalkSpeed",
        Flag = "LocalPlayer_WalkSpeed",
        Value = { Min = 16, Max = 500, Default = Hub.WalkSpeed },
        Step = 1,
        Callback = function(walkSpeed)
            Hub.WalkSpeed = walkSpeed

            if localChar.humanoid then
                localChar.humanoid.WalkSpeed = Hub.WalkSpeed
            end
        end,
    })

    ctx.Tabs.LocalPlayer:Toggle({
        Title = "Speed Glitch (Jumping)",
        Flag = "LocalPlayer_SpeedGlitch",
        Default = false,
        Callback = function(speedGlitchEnabled)
            Hub.SpeedGlitchEnabled = speedGlitchEnabled
        end,
    })

    ctx.Tabs.LocalPlayer:Slider({
        Title = "Speed Glitch Power",
        Flag = "LocalPlayer_SpeedGlitchPower",
        Value = { Min = 1, Max = 5, Default = Hub.SpeedGlitchPower },
        Step = 1,
        Callback = function(speedGlitchPower)
            Hub.SpeedGlitchPower = speedGlitchPower
        end,
    })

    trackConn(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        ctx.currentCamera = workspace.CurrentCamera or ctx.currentCamera
        task.defer(fn38, Hub.PlayerFOV)
    end))

    Hub.TouchButtons.NoclipToggleControl = ctx.Tabs.LocalPlayer:Toggle({
        Title = "Noclip",
        Flag = "LocalPlayer_Noclip",
        Callback = function(arg)
            Hub.TouchButtons.SetNoclipEnabled(arg, false)
        end,
    })

    ctx.Tabs.LocalPlayer:Keybind({
        Title = "Noclip Keybind",
        Flag = "LocalPlayer_NoclipKeybind",
        Value = "N",
        Callback = function()
            Hub.TouchButtons.SetNoclipEnabled(not Hub.NoclipEnabled, true)
        end,
    })

    ctx.Tabs.LocalPlayer:Toggle({
        Title = "Noclip Button",
        Flag = "LocalPlayer_NoclipButton",
        Default = false,
        Callback = function(arg)
            Hub.TouchButtons.ToggleNoclipButton(arg)
        end,
    })

    ctx.Tabs.LocalPlayer:Dropdown({
        Title = "Noclip Button Size",
        Flag = "LocalPlayer_NoclipButtonSize",
        Values = { "Small", "Medium", "Large" },
        Value = Hub.NoclipButtonState.size,
        Callback = function(size)
            if Hub.TouchButtons.Sizes[size] then
                Hub.NoclipButtonState.size = size
                Hub.TouchButtons.ApplySize(Hub.NoclipButtonState.button, size, Hub.NoclipButtonState.shape)
            end
        end,
    })

    ctx.Tabs.LocalPlayer:Dropdown({
        Title = "Noclip Button Shape",
        Flag = "LocalPlayer_NoclipButtonShape",
        Values = { "Square", "Rectangle" },
        Value = Hub.NoclipButtonState.shape,
        Callback = function(arg)
            Hub.NoclipButtonState.shape = arg == "Rectangle" and "Rectangle" or "Square"
            Hub.TouchButtons.ApplySize(
                Hub.NoclipButtonState.button,
                Hub.NoclipButtonState.size,
                Hub.NoclipButtonState.shape
            )
        end,
    })

    ctx.Tabs.LocalPlayer:Colorpicker({
        Title = "Noclip Icon Color",
        Flag = "LocalPlayer_NoclipButtonColor",
        Default = Hub.NoclipButtonState.outlineColor or Hub.TouchButtons.Theme.accentColor,
        Callback = function(outlineColor)
            Hub.NoclipButtonState.outlineColor = outlineColor
            Hub.TouchButtons.ApplyAppearance(Hub.NoclipButtonState.button, Hub.NoclipButtonState)
        end,
    })

    ctx.Tabs.LocalPlayer:Toggle({
        Title = "Noclip Button Draggable",
        Flag = "LocalPlayer_NoclipButtonDraggable",
        Default = Hub.NoclipButtonState.draggable,
        Callback = function(arg)
            Hub.NoclipButtonState.draggable = arg and true or false
        end,
    })

    Hub.AntiFlingToggleControl = ctx.Tabs.Player:Toggle({
        Title = "Anti Fling",
        Flag = "General_AntiFling",
        Default = false,
        Callback = function(arg)
            if Hub.AntiFlingForcedByCoinFarm and not arg then
                Hub.ShowLockedDialog("Feature Locked", "Automatically enabled and locked while Coin Farm is active.")
                if Hub.AntiFlingToggleControl and type(Hub.AntiFlingToggleControl.Set) == "function" then
                    task.defer(function()
                        Hub.AntiFlingToggleControl:Set(true, false, true)
                    end)
                end
                return
            end
            Hub.SetAntiFlingSource("manual", arg)
        end,
    })

    Hub.AntiFlingBeforeCoinFarm = false
    Hub.AntiFlingForcedByCoinFarm = false

    Hub.SetCoinFarmAntiFling = function(arg)
        if arg then
            if not Hub.AntiFlingForcedByCoinFarm then
                Hub.AntiFlingBeforeCoinFarm = Hub.AntiFlingSources.manual == true
            end

            Hub.AntiFlingForcedByCoinFarm = true
            Hub.SetAntiFlingSource("manual", true)
            if Hub.AntiFlingToggleControl and type(Hub.AntiFlingToggleControl.Set) == "function" then
                Hub.AntiFlingToggleControl:Set(true, false, true)
            end
        else
            if Hub.AntiFlingForcedByCoinFarm then
                Hub.AntiFlingForcedByCoinFarm = false
                Hub.SetAntiFlingSource("manual", Hub.AntiFlingBeforeCoinFarm)
                if Hub.AntiFlingToggleControl and type(Hub.AntiFlingToggleControl.Set) == "function" then
                    Hub.AntiFlingToggleControl:Set(Hub.AntiFlingBeforeCoinFarm, false, true)
                end
            end
        end
    end

    Hub.TouchButtons.FlyToggleControl = ctx.Tabs.LocalPlayer:Toggle({
        Title = "Fly",
        Flag = "LocalPlayer_Fly",
        Callback = function(arg)
            Hub.TouchButtons.SetFlyEnabled(arg, false)
        end,
    })

    ctx.Tabs.LocalPlayer:Keybind({
        Title = "Fly Keybind",
        Flag = "LocalPlayer_FlyKeybind",
        Value = "F",
        Callback = function()
            Hub.TouchButtons.SetFlyEnabled(not Hub.FlyEnabled, true)
        end,
    })

    ctx.Tabs.LocalPlayer:Toggle({
        Title = "Fly Button",
        Flag = "LocalPlayer_FlyButton",
        Default = false,
        Callback = function(arg)
            Hub.TouchButtons.ToggleFlyButton(arg)
        end,
    })

    ctx.Tabs.LocalPlayer:Dropdown({
        Title = "Fly Button Size",
        Flag = "LocalPlayer_FlyButtonSize",
        Values = { "Small", "Medium", "Large" },
        Value = Hub.FlyButtonState.size,
        Callback = function(size)
            if Hub.TouchButtons.Sizes[size] then
                Hub.FlyButtonState.size = size
                Hub.TouchButtons.ApplySize(Hub.FlyButtonState.button, size, Hub.FlyButtonState.shape)
            end
        end,
    })

    ctx.Tabs.LocalPlayer:Dropdown({
        Title = "Fly Button Shape",
        Flag = "LocalPlayer_FlyButtonShape",
        Values = { "Square", "Rectangle" },
        Value = Hub.FlyButtonState.shape,
        Callback = function(arg)
            Hub.FlyButtonState.shape = arg == "Rectangle" and "Rectangle" or "Square"
            Hub.TouchButtons.ApplySize(Hub.FlyButtonState.button, Hub.FlyButtonState.size, Hub.FlyButtonState.shape)
        end,
    })

    ctx.Tabs.LocalPlayer:Colorpicker({
        Title = "Fly Icon Color",
        Flag = "LocalPlayer_FlyButtonColor",
        Default = Hub.FlyButtonState.outlineColor or Hub.TouchButtons.Theme.accentColor,
        Callback = function(outlineColor)
            Hub.FlyButtonState.outlineColor = outlineColor
            Hub.TouchButtons.ApplyAppearance(Hub.FlyButtonState.button, Hub.FlyButtonState)
        end,
    })

    ctx.Tabs.LocalPlayer:Toggle({
        Title = "Fly Button Draggable",
        Flag = "LocalPlayer_FlyButtonDraggable",
        Default = Hub.FlyButtonState.draggable,
        Callback = function(arg)
            Hub.FlyButtonState.draggable = arg and true or false
        end,
    })

    ctx.Tabs.LocalPlayer:Slider({
        Title = "Fly Speed",
        Flag = "LocalPlayer_FlySpeed",
        Value = { Min = 50, Max = 100, Default = Hub.FlySpeed },
        Step = 1,
        Callback = function(flySpeed)
            Hub.FlySpeed = flySpeed
        end,
    })

    ctx.Tabs.LocalPlayer:Toggle({
        Title = "Infinite Jump",
        Flag = "LocalPlayer_InfiniteJump",
        Default = false,
        Callback = function(arg)
            Hub.ToggleInfiniteJump(arg)
        end,
    })

    ctx.Tabs.LocalPlayer:Slider({
        Title = "Jump Power",
        Flag = "LocalPlayer_JumpPower",
        Value = { Min = 1, Max = 5, Default = Hub.JumpPower / 50 },
        Step = 1,
        Callback = function(arg)
            Hub.JumpPower = arg * 50

            if localChar.humanoid then
                localChar.humanoid.JumpPower = Hub.JumpPower
            end
        end,
    })

    do
        local tbl7 = { generation = 0, active = false, tool = nil, track = nil, connections = {} }

        local function fn39()
            tbl7.active = false

            if tbl7.track then
                pcall(function()
                    tbl7.track:Stop()
                end)

                tbl7.track = nil
            end
        end

        local function cleanupJerk()
            tbl7.generation = tbl7.generation + 1
            fn39()

            for _, connection in ipairs(tbl7.connections) do
                if connection and connection.Connected then
                    connection:Disconnect()
                end
            end

            table.clear(tbl7.connections)

            if tbl7.tool then
                pcall(function()
                    tbl7.tool:Destroy()
                end)

                tbl7.tool = nil
            end
        end

        ctx.Tabs.LocalPlayer:Button({
            Title = "Jerk",
            Callback = function()
                cleanupJerk()
                local character_ = localPlayer.Character
                local humanoid = character_ and character_:FindFirstChildWhichIsA("Humanoid")
                local backpack = localPlayer:FindFirstChildWhichIsA("Backpack")
                if not humanoid or not backpack then
                    ctx.WindUI:Notify({ Title = "Jerk", Content = "Character is not ready", Icon = "x", Duration = 2 })
                    return
                end
                local tool = Instance.new("Tool")
                tool.Name = "Jerk Off"
                tool.ToolTip = "Equip the tool to play the animation."
                tool.RequiresHandle = false
                tool.Parent = backpack
                tbl7.tool = tool
                local generation = tbl7.generation

                table.insert(
                    tbl7.connections,
                    tool.Equipped:Connect(function()
                        tbl7.active = true
                    end)
                )

                table.insert(tbl7.connections, tool.Unequipped:Connect(fn39))
                table.insert(tbl7.connections, humanoid.Died:Connect(fn39))

                task.spawn(function()
                    while true do
                        if
                            ctx.foxnameMM2Runtime.alive
                            and not ctx.isTerminated
                            and tbl7.generation == generation
                            and tool.Parent
                        then
                            if not tbl7.active then
                                task.wait(0.1)
                                continue
                            else
                                local flag7 = humanoid.RigType == Enum.HumanoidRigType.R15
                                local track, v9, adjustSpeed, n2, flag8

                                if not tbl7.track then
                                    local animation = Instance.new("Animation")
                                    animation.AnimationId = flag7 and "rbxassetid://698251653"
                                        or "rbxassetid://72042024"
                                    local ok, track2 = pcall(humanoid.LoadAnimation, humanoid, animation)
                                    animation:Destroy()

                                    if not (not ok or not track2) then
                                        tbl7.track = track2
                                        track = tbl7.track
                                        track:Play()
                                        v9 = track
                                        adjustSpeed = v9.AdjustSpeed
                                        n2 = flag7 and 0.7 or 0.65
                                        adjustSpeed(v9, n2)
                                        track.TimePosition = 0.6
                                        task.wait(0.1)
                                        flag7 = flag7 and 0.7 or 0.65

                                        while true do
                                            flag8 = tbl7.active and tbl7.track == track and track.TimePosition < flag7
                                            if flag8 then
                                                task.wait(0.1)
                                                continue
                                            end
                                            break
                                        end

                                        if tbl7.track == track then
                                            track:Stop()
                                            tbl7.track = nil
                                        end

                                        continue
                                    end
                                else
                                    track = tbl7.track
                                    track:Play()
                                    v9 = track
                                    adjustSpeed = v9.AdjustSpeed
                                    n2 = flag7 and 0.7 or 0.65
                                    adjustSpeed(v9, n2)
                                    track.TimePosition = 0.6
                                    task.wait(0.1)
                                    flag7 = flag7 and 0.7 or 0.65

                                    while true do
                                        flag8 = tbl7.active and tbl7.track == track and track.TimePosition < flag7
                                        if flag8 then
                                            task.wait(0.1)
                                            continue
                                        end
                                        break
                                    end

                                    if tbl7.track == track then
                                        track:Stop()
                                        tbl7.track = nil
                                    end

                                    continue
                                end
                            end
                        end

                        break
                    end

                    fn39()
                end)
            end,
        })

        Hub.CleanupJerk = cleanupJerk
    end
end
