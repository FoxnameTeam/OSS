return function(ctx)
    local Hub = ctx.Hub
    local budgetYield = ctx.budgetYield
    local tbl2 = ctx.tbl2
    local trackConn = ctx.trackConn
    budgetYield()

    ctx.Tabs.Crosshair:Toggle({
        Title = "Custom Crosshair",
        Flag = "Visuals_CrosshairEnabled",
        Default = false,
        Callback = function(arg)
            Hub.Crosshair.SetEnabled(arg)
        end,
    })

    ctx.Tabs.Crosshair:Dropdown({
        Title = "Crosshair Style",
        Flag = "Visuals_CrosshairStyle",
        Values = { "star", "heart", "circle-plus", "crosshair" },
        Value = Hub.Crosshair.style,
        Callback = function(style)
            if style == "star" or style == "heart" or style == "circle-plus" or style == "crosshair" then
                Hub.Crosshair.style = style

                if Hub.Crosshair.enabled then
                    Hub.Crosshair.Rebuild()
                end
            end
        end,
    })

    ctx.Tabs.Crosshair:Dropdown({
        Title = "Crosshair Visibility",
        Flag = "Visuals_CrosshairMode",
        Values = { "Shiftlock / First Person", "Always" },
        Value = Hub.Crosshair.mode,
        Callback = function(mode)
            if mode == "Shiftlock / First Person" or mode == "Always" then
                Hub.Crosshair.mode = mode
            end
        end,
    })

    ctx.Tabs.Crosshair:Input({
        Title = "Custom Cursor Name",
        Desc = "Enter the name of any cursor from https://lucide.dev/icons",
        Type = "Input",
        Placeholder = "sparkles",
        Callback = function(arg)
            Hub.Crosshair.SetCustomIcon(arg)
        end,
    })

    ctx.Tabs.Crosshair:Slider({
        Title = "Crosshair Size",
        Flag = "Visuals_CrosshairSize",
        Value = { Min = 16, Max = 64, Default = Hub.Crosshair.size },
        Step = 1,
        Callback = function(arg)
            Hub.Crosshair.size = tonumber(arg) or 30

            if Hub.Crosshair.enabled then
                Hub.Crosshair.Rebuild()
            end
        end,
    })

    ctx.Tabs.Crosshair:Toggle({
        Title = "RGB Crosshair",
        Flag = "Visuals_CrosshairRGB",
        Default = false,
        Callback = function(arg)
            Hub.Crosshair.rgb = arg and true or false
            Hub.Crosshair.ApplyAppearance()
        end,
    })

    Hub.Crosshair.colorControl = ctx.Tabs.Crosshair:Colorpicker({
        Title = "Crosshair Color",
        Flag = "Visuals_CrosshairColor",
        Default = Hub.Crosshair.color,
        Callback = function(color)
            if typeof(color) == "Color3" then
                Hub.Crosshair.color = color
                Hub.Crosshair.ApplyAppearance()
            end
        end,
    })

    local syncConfigColorValues = Hub.SyncConfigColorValues

    Hub.SyncConfigColorValues = function()
        if syncConfigColorValues then
            syncConfigColorValues()
        end

        local colorControl = Hub.Crosshair.colorControl
        colorControl = colorControl and colorControl.Default

        if typeof(colorControl) == "Color3" then
            Hub.Crosshair.color = colorControl
            Hub.Crosshair.ApplyAppearance()
        end
    end

    budgetYield()

    ctx.Tabs.Combat:Section({ Title = "Aim", TextXAlignment = "Center", TextSize = 17, Opened = true })

    Hub.TouchButtons.AimToggleControl = ctx.Tabs.Aim:Toggle({
        Title = "Aim",
        Flag = "Aim_Enabled",
        Callback = function(arg)
            Hub.TouchButtons.SetAimEnabled(arg, false)
        end,
    })

    ctx.Tabs.Aim:Slider({
        Title = "Prediction Strength",
        Flag = "Aim_Prediction_Strength",
        Value = { Min = 1, Max = 15, Default = 5 },
        Step = 1,
        Suffix = "ms*10",
        Callback = function(predictionStrength)
            Hub.PredictionStrength = predictionStrength
        end,
    })

    ctx.Tabs.Aim:Dropdown({
        Title = "Aim Style",
        Flag = "Aim_Style",
        Values = { "Aimlock", "Silent Aim" },
        Value = Hub.AimStyle,
        Callback = function(aimStyle)
            if aimStyle == "Aimlock" or aimStyle == "Silent Aim" then
                Hub.AimStyle = aimStyle

                if aimStyle == "Silent Aim" and not ctx.silentAimSupported then
                    ctx.WindUI:Notify({
                        Title = "Silent Aim",
                        Content = "This feature may not work!",
                        Icon = "triangle-alert",
                        Duration = 5,
                    })
                end
            end
        end,
    })

    ctx.Tabs.Aim:Keybind({
        Title = "Aimlock Keybind",
        Flag = "Aim_Keybind",
        Value = "Q",
        Callback = function()
            Hub.TouchButtons.SetAimEnabled(not Hub.AimEnabled, true)
        end,
    })

    ctx.Tabs.Aim:Toggle({
        Title = "Aimlock Button",
        Flag = "Aim_Button",
        Default = false,
        Callback = function(arg)
            Hub.TouchButtons.ToggleAimlockButton(arg)
        end,
    })

    ctx.Tabs.Aim:Dropdown({
        Title = "Aimlock Button Size",
        Flag = "Aim_ButtonSize",
        Values = { "Small", "Medium", "Large" },
        Value = Hub.AimlockButtonState.size,
        Callback = function(size)
            if Hub.TouchButtons.Sizes[size] then
                Hub.AimlockButtonState.size = size
                Hub.TouchButtons.ApplySize(Hub.AimlockButtonState.button, size, Hub.AimlockButtonState.shape)
            end
        end,
    })

    ctx.Tabs.Aim:Dropdown({
        Title = "Aimlock Button Shape",
        Flag = "Aim_ButtonShape",
        Values = { "Square", "Rectangle" },
        Value = Hub.AimlockButtonState.shape,
        Callback = function(arg)
            Hub.AimlockButtonState.shape = arg == "Rectangle" and "Rectangle" or "Square"
            Hub.TouchButtons.ApplySize(
                Hub.AimlockButtonState.button,
                Hub.AimlockButtonState.size,
                Hub.AimlockButtonState.shape
            )
            Hub.TouchButtons.UpdateHoldHint(Hub.AimlockButtonState, Hub.AimlockButtonState.button)
        end,
    })

    ctx.Tabs.Aim:Colorpicker({
        Title = "Aimlock Icon Color",
        Flag = "Aim_ButtonColor",
        Default = Hub.AimlockButtonState.outlineColor or Hub.TouchButtons.Theme.accentColor,
        Callback = function(outlineColor)
            Hub.AimlockButtonState.outlineColor = outlineColor
            Hub.TouchButtons.ApplyAppearance(Hub.AimlockButtonState.button, Hub.AimlockButtonState)
        end,
    })

    ctx.Tabs.Aim:Toggle({
        Title = "Aimlock Button Draggable",
        Flag = "Aim_ButtonDraggable",
        Default = Hub.AimlockButtonState.draggable,
        Callback = function(arg)
            Hub.AimlockButtonState.draggable = arg and true or false
        end,
    })

    ctx.Tabs.Aim:Slider({
        Title = "FOV Size",
        Flag = "Aim_FOVSize",
        Value = { Min = 50, Max = 400, Default = Hub.FOV },
        Step = 5,
        Callback = function(fov)
            Hub.FOV = fov
        end,
    })

    ctx.Tabs.Aim:Dropdown({
        Title = "Aimlock Part",
        Flag = "Aim_AimlockPart",
        Values = { "Head", "HumanoidRootPart", "Torso" },
        Value = Hub.AimlockPart,
        Callback = function(aimlockPart)
            if aimlockPart == "Head" or aimlockPart == "HumanoidRootPart" or aimlockPart == "Torso" then
                Hub.AimlockPart = aimlockPart
            end
        end,
    })

    ctx.Tabs.Aim:Toggle({
        Title = "Hide FOV",
        Flag = "Aim_HideFOV",
        Callback = function(hideFOV)
            Hub.HideFOV = hideFOV
        end,
    })

    ctx.Tabs.Aim:Toggle({
        Title = "Only Aim While Sheriff",
        Flag = "Aim_OnlyWhileSheriff",
        Callback = function(arg)
            Hub.OnlyAimWhileSheriff = arg and true or false
        end,
    })

    ctx.Tabs.Aim:Toggle({
        Title = "Ignore Walls",
        Flag = "Aim_IgnoreWalls",
        Callback = function(ignoreWalls)
            Hub.IgnoreWalls = ignoreWalls
        end,
    })

    budgetYield()

    ctx.Tabs.Combat:Section({ Title = "Sheriff", TextXAlignment = "Center", TextSize = 17, Opened = true })

    Hub.TouchButtons.AutoShootToggleControl = tbl2.Sheriff:Toggle({
        Title = "Auto Shoot Button",
        Flag = "Sheriff_AutoShootButton",
        Desc = "You need a GUN for this",
        Default = Hub.AutoShootDragState.enabled,
        Callback = function(arg)
            Hub.TouchButtons.ToggleAutoShootButton(arg)
        end,
    })

    tbl2.Sheriff:Dropdown({
        Title = "Auto Shoot Mode",
        Flag = "Sheriff_AutoShootMode",
        Values = { "Normal", "Behind Walls" },
        Value = Hub.AutoShootState.mode,
        Callback = function(mode)
            if mode == "Normal" or mode == "Behind Walls" then
                Hub.AutoShootState.mode = mode
            end
        end,
    })

    tbl2.Sheriff:Dropdown({
        Title = "Auto Shoot Part",
        Flag = "Sheriff_AutoShootPart",
        Values = { "UpperTorso", "HumanoidRootPart", "Head", "Torso" },
        Value = Hub.AutoShootState.part,
        Callback = function(part)
            if part == "UpperTorso" or part == "HumanoidRootPart" or part == "Head" or part == "Torso" then
                Hub.AutoShootState.part = part
            end
        end,
    })

    tbl2.Sheriff:Dropdown({
        Title = "Shoot Button Size",
        Flag = "Sheriff_ShootButtonSize",
        Values = { "Small", "Medium", "Large" },
        Value = Hub.AutoShootDragState.size,
        Callback = function(size)
            if Hub.TouchButtons.Sizes[size] then
                Hub.AutoShootDragState.size = size
                Hub.TouchButtons.ApplySize(Hub.AutoShootTouchButton, size, Hub.AutoShootDragState.shape)
            end
        end,
    })

    tbl2.Sheriff:Dropdown({
        Title = "Shoot Button Shape",
        Flag = "Sheriff_ShootButtonShape",
        Values = { "Square", "Rectangle" },
        Value = Hub.AutoShootDragState.shape,
        Callback = function(arg)
            Hub.AutoShootDragState.shape = arg == "Rectangle" and "Rectangle" or "Square"
            Hub.TouchButtons.ApplySize(
                Hub.AutoShootTouchButton,
                Hub.AutoShootDragState.size,
                Hub.AutoShootDragState.shape
            )
            Hub.TouchButtons.UpdateHoldHint(Hub.AutoShootDragState, Hub.AutoShootTouchButton)
        end,
    })

    tbl2.Sheriff:Colorpicker({
        Title = "Shoot Icon Color",
        Flag = "Sheriff_ShootButtonColor",
        Default = Hub.AutoShootDragState.outlineColor,
        Callback = function(outlineColor)
            Hub.AutoShootDragState.outlineColor = outlineColor
            Hub.TouchButtons.ApplyAppearance(Hub.AutoShootTouchButton, Hub.AutoShootDragState)
        end,
    })

    tbl2.Sheriff:Toggle({
        Title = "Shoot Button Draggable",
        Flag = "Sheriff_ShootButtonDraggable",
        Default = Hub.AutoShootDragState.draggable == true,
        Callback = function(arg)
            Hub.AutoShootDragState.draggable = arg and true or false
        end,
    })

    tbl2.Sheriff:Keybind({
        Title = "Auto Shoot Keybind",
        Flag = "Sheriff_AutoShootKeybind",
        Value = "X",
        Callback = function()
            if Hub.TriggerAutoShootInput then
                Hub.TriggerAutoShootInput()
            end
        end,
    })

    ctx.Tabs.Movement:Toggle({
        Title = "Invisibility",
        Flag = "General_Invisibility",
        Callback = function(arg)
            ctx.fn36(arg)
        end,
    })

    ctx.Tabs.Farm:Section({ Title = "Progression", TextXAlignment = "Center", TextSize = 17, Opened = true })

    Hub.AutoPrestige.control = ctx.Tabs.Farm:Toggle({
        Title = "Auto Prestige",
        Flag = "Farm_AutoPrestige",
        Default = false,
        Callback = function(arg)
            Hub.AutoPrestige.SetEnabled(arg)
        end,
    })

    Hub.AutoClaimReward.control = ctx.Tabs.Farm:Toggle({
        Title = "Auto Claim Rewards",
        Desc = "Automatically claims random candy and item reward popups.",
        Flag = "Farm_AutoClaimRewards",
        Default = true,
        Callback = function(arg)
            Hub.AutoClaimReward.SetEnabled(arg)
        end,
    })

    ctx.Tabs.Farm:Section({ Title = "Coin Farm", TextXAlignment = "Center", TextSize = 17, Opened = true })

    Hub.CoinFarm.statsControl = ctx.Tabs.Farm:Paragraph({
        Title = "Coin Farm Statistics",
        Desc = [[Status: Disabled
    Total Collected Coins: 0
    Total Earned XP: 0
    Role: Unknown]],
        Icon = "coins",
    })

    Hub.CoinFarm.RefreshStats()

    Hub.CoinFarm.toggleControl = ctx.Tabs.Farm:Toggle({
        Title = "Coin Farm",
        Desc = "Automatically server hops and re-executes the script if the user is kicked.",
        Flag = "Farm_CoinFarm",
        Default = false,
        Callback = function(arg)
            Hub.CoinFarm.SetEnabled(arg)
        end,
    })

    Hub.CoinFarm.lobbyFarmControl = {
        Set = function(self, val)
            if val then
                if Hub.CoinFarm.modeControl and type(Hub.CoinFarm.modeControl.Set) == "function" then
                    Hub.CoinFarm.modeControl:Set("Lobby")
                else
                    Hub.CoinFarm.lobbyFarmEnabled = true
                end
            else
                if Hub.CoinFarm.mode == "Lobby" or Hub.CoinFarm.lobbyFarmEnabled then
                    if Hub.CoinFarm.modeControl and type(Hub.CoinFarm.modeControl.Set) == "function" then
                        Hub.CoinFarm.modeControl:Set("CFrame")
                    else
                        Hub.CoinFarm.lobbyFarmEnabled = false
                    end
                end
            end
        end,
        SetValue = function(self, val)
            self:Set(val)
        end,
    }

    Hub.CoinFarm.webhookInput = ctx.Tabs.Farm:Input({
        Title = "Coin Farm Webhook",
        Desc = "Press Enter to save. Leave empty and press Enter to clear.",
        Type = "Input",
        Value = Hub.CoinFarm.webhookUrl,
        Placeholder = "https://discord.com/api/webhooks/...",
        ClearTextOnFocus = false,
        Callback = function(arg)
            Hub.CoinFarm.webhookDraft = tostring(arg or "")
        end,
    })

    task.defer(function()
        local webhookInput = Hub.CoinFarm.webhookInput
        local inputFrame = webhookInput and typeof(webhookInput) == "table" and webhookInput.InputFrame
        local uiElements = inputFrame and typeof(inputFrame) == "table" and inputFrame.UIElements
        local main

        if uiElements and typeof(uiElements) == "table" then
            main = uiElements.Main or uiElements.Container
        else
            main = uiElements
        end

        main = main and typeof(main) == "Instance" and main:FindFirstChildWhichIsA("TextBox", true)
        if not main then
            return
        end

        trackConn(main.FocusLost:Connect(function(enterPressed)
            if not enterPressed then
                return
            end
            local v9, v10 = Hub.CoinFarm.SaveWebhook(main.Text)
            ctx.WindUI:Notify({ Title = "Coin Farm Webhook", Content = v10, Icon = v9 and "check" or "x", Duration = 3 })
        end))
    end)

    ctx.Tabs.Farm:Button({
        Title = "Test Webhook",
        Icon = "send",
        Callback = function()
            if tostring(Hub.CoinFarm.webhookUrl or "") == "" then
                ctx.WindUI:Notify({
                    Title = "Coin Farm Webhook",
                    Content = "Save a webhook URL first.",
                    Icon = "x",
                    Duration = 3,
                })
                return
            end
            local Test = Hub.CoinFarm.SendWebhook("Test")

            ctx.WindUI:Notify({
                Title = "Coin Farm Webhook",
                Content = Test and "Test webhook request sent." or "Test webhook could not be sent.",
                Icon = Test and "check" or "x",
                Duration = 3,
            })
        end,
    })

    budgetYield()

    Hub.CoinFarm.blackScreenControl = ctx.Tabs.Farm:Toggle({
        Title = "Black Screen",
        Flag = "Farm_BlackScreen",
        Default = false,
        Callback = function(arg)
            Hub.CoinFarm.SetBlackScreen(arg, false)
        end,
    })

    Hub.CoinFarm.renderingControl = ctx.Tabs.Farm:Toggle({
        Title = "Disable 3D Rendering",
        Flag = "Farm_Disable3DRendering",
        Default = false,
        Callback = function(arg)
            if
                not Hub.CoinFarm.Set3DRenderingDisabled(arg, false)
                and arg
                and Hub.CoinFarm.renderingControl
                and type(Hub.CoinFarm.renderingControl.Set) == "function"
            then
                task.defer(function()
                    pcall(function()
                        Hub.CoinFarm.renderingControl:Set(false)
                    end)
                end)
            end
        end,
    })

    Hub.CoinFarm.xpFarmControl = ctx.Tabs.Farm:Toggle({
        Title = "Farm XP While Coin Farming",
        Desc = "Keeps Innocent/Hero alive and lets Hero shoot at 10 seconds",
        Flag = "Farm_CoinFarmXP",
        Default = false,
        Callback = function(arg)
            if arg and not Hub.CoinFarm.endRoundEnabled then
                Hub.CoinFarm.xpFarmEnabled = false
                Hub.ShowLockedDialog(
                    "Feature Locked",
                    "Enable End Round When Coin Bag Is Full or Died before enabling Farm XP."
                )
                if Hub.CoinFarm.xpFarmControl and type(Hub.CoinFarm.xpFarmControl.Set) == "function" then
                    task.defer(function()
                        pcall(function()
                            Hub.CoinFarm.xpFarmControl:Set(false, false, true)
                        end)
                    end)
                end
                return
            end

            Hub.CoinFarm.xpFarmEnabled = arg and true or false

            if not Hub.CoinFarm.xpFarmEnabled then
                if type(Hub.CoinFarm.CancelXPFarmWait) == "function" then
                    Hub.CoinFarm.CancelXPFarmWait()
                end

                if Hub.CoinFarm.enabled and Hub.CoinFarm.bagFull and Hub.CoinFarm.endRoundEnabled then
                    Hub.CoinFarm.StartEndRoundAction()
                end
            elseif Hub.CoinFarm.enabled and Hub.CoinFarm.bagFull then
                if type(Hub.CoinFarm.StartXPFarmWait) == "function" then
                    Hub.CoinFarm.StartXPFarmWait()
                end
            end
        end,
    })

    Hub.CoinFarm.endRoundControl = ctx.Tabs.Farm:Toggle({
        Title = "End Round When Coin Bag Is Full or Died",
        Flag = "Farm_EndRoundOnFullOrDied",
        Default = false,
        Callback = function(arg)
            Hub.CoinFarm.endRoundEnabled = arg and true or false

            if type(Hub.CoinFarm.UpdateXPFarmLock) == "function" then
                Hub.CoinFarm.UpdateXPFarmLock()
            end

            if not Hub.CoinFarm.endRoundEnabled then
                local coinFarm = Hub.CoinFarm
                coinFarm.endRoundGeneration = coinFarm.endRoundGeneration + 1
                Hub.CoinFarm.endRoundRunning = false
                Hub.CoinFarm.sheriffFlingRunning = false
                Hub.CoinFarm.sheriffFlingBlocking = false
                Hub.CoinFarm.sheriffFlingCompleted = false
            elseif Hub.RoundState.active then
                if Hub.CoinFarm.bagFull then
                    if
                        not (
                            Hub.CoinFarm.xpFarmEnabled
                            and type(Hub.CoinFarm.StartXPFarmWait) == "function"
                            and Hub.CoinFarm.StartXPFarmWait()
                        )
                    then
                        Hub.CoinFarm.StartEndRoundAction()
                    end

                    return
                end

                local coinFarm = Hub.CoinFarm
                coinFarm.endRoundGeneration = coinFarm.endRoundGeneration + 1
                Hub.CoinFarm.endRoundRunning = false
                Hub.CoinFarm.sheriffFlingRunning = false
                Hub.CoinFarm.sheriffFlingBlocking = false
                Hub.CoinFarm.sheriffFlingCompleted = false
                Hub.CoinFarm.StartRoundSheriffFling()
            end
        end,
    })

    Hub.CoinFarm.endRoundModeControl = ctx.Tabs.Farm:Dropdown({
        Title = "End Round Mode",
        Values = { "Normal (shooting)", "Shoot only if Gun Dropped", "Fling Murderer", "Fling All" },
        Value = "Normal (shooting)",
        Callback = function(v)
            Hub.CoinFarm.endRoundMode = v
        end,
        Flag = "Farm_EndRoundMode",
    })

    Hub.CoinFarm.serverHopControl = ctx.Tabs.Farm:Toggle({
        Title = "Server Hop If Low Players",
        Flag = "Farm_ServerHopLowPlayers",
        Default = false,
        Callback = function(arg)
            Hub.CoinFarm.serverHopLowPlayers = arg and true or false
            if Hub.CoinFarm.serverHopLowPlayers and type(Hub.CoinFarm.StartLowPlayerServerHop) == "function" then
                task.defer(Hub.CoinFarm.StartLowPlayerServerHop)
            end
        end,
    })

    Hub.CoinFarm.serverHopThresholdControl = ctx.Tabs.Farm:Slider({
        Title = "Server Hop Player Threshold",
        Flag = "Farm_ServerHopPlayerThreshold",
        Value = { Min = 1, Max = 6, Default = Hub.CoinFarm.serverHopPlayerThreshold },
        Step = 1,
        Callback = function(arg)
            Hub.CoinFarm.serverHopPlayerThreshold = math.clamp(math.floor(tonumber(arg) or 4), 1, 6)
            if Hub.CoinFarm.serverHopLowPlayers and type(Hub.CoinFarm.StartLowPlayerServerHop) == "function" then
                task.defer(Hub.CoinFarm.StartLowPlayerServerHop)
            end
        end,
    })

    Hub.CoinFarm.serverHopTimerToggle = ctx.Tabs.Farm:Toggle({
        Title = "Server Hop by Timer",
        Flag = "Farm_ServerHopTimerEnabled",
        Default = false,
        Callback = function(arg)
            Hub.CoinFarm.serverHopTimerEnabled = arg and true or false
            Hub.CoinFarm.serverHopTimerStartedAt = Hub.CoinFarm.serverHopTimerEnabled
                    and Hub.CoinFarm.enabled
                    and os.clock()
                or 0
        end,
    })

    Hub.CoinFarm.serverHopTimerControl = ctx.Tabs.Farm:Slider({
        Title = "Server Hop Timer (Minutes)",
        Flag = "Farm_ServerHopTimerMinutes",
        Value = { Min = 10, Max = 30, Default = Hub.CoinFarm.serverHopTimerMinutes },
        Step = 1,
        Callback = function(arg)
            Hub.CoinFarm.serverHopTimerMinutes = math.clamp(math.floor(tonumber(arg) or 15), 10, 30)
            Hub.CoinFarm.serverHopTimerStartedAt = Hub.CoinFarm.serverHopTimerEnabled
                    and Hub.CoinFarm.enabled
                    and os.clock()
                or 0
        end,
    })

    Hub.CoinFarm.antiBotControl = ctx.Tabs.Farm:Toggle({
        Title = "Anti Bot Server Hop",
        Desc = "Server hops if suspicious bot server detected",
        Flag = "Farm_AntiBotServerHop",
        Default = false,
        Callback = function(arg)
            Hub.CoinFarm.antiBotEnabled = arg and true or false

            if Hub.CoinFarm.antiBotEnabled and type(Hub.CoinFarm.StartAntiBotServerHop) == "function" then
                task.defer(Hub.CoinFarm.StartAntiBotServerHop)
            end
        end,
    })

    Hub.CoinFarm.UpdateXPFarmLock = function()
        local xpFarmControl = Hub.CoinFarm.xpFarmControl
        if not xpFarmControl then
            return
        end

        if not Hub.CoinFarm.endRoundEnabled and Hub.CoinFarm.xpFarmEnabled then
            Hub.CoinFarm.xpFarmEnabled = false
            Hub.CoinFarm.CancelXPFarmWait()
            pcall(function()
                xpFarmControl:Set(false, false, true)
            end)
        end
    end

    Hub.CoinFarm.UpdateXPFarmLock()

    Hub.CoinFarm.speedControl = ctx.Tabs.Farm:Slider({
        Title = "Coin Farm Speed",
        Desc = "Movement & Tween speed for collecting coins",
        Flag = "Farm_CoinFarmSpeed",
        Value = { Min = 10, Max = 60, Default = Hub.CoinFarm.speed or 28 },
        Step = 1,
        Suffix = "studs/s",
        Callback = function(arg)
            Hub.CoinFarm.speed = tonumber(arg) or 28
        end,
    })

    Hub.CoinFarm.modeControl = ctx.Tabs.Farm:Dropdown({
        Title = "Coin Farm Mode",
        Flag = "Farm_CoinFarmMode",
        Values = { "CFrame", "Tween", "Lobby", "Stealth" },
        Value = Hub.CoinFarm.lobbyFarmEnabled and "Lobby" or Hub.CoinFarm.mode,
        Callback = function(mode)
            if mode ~= "CFrame" and mode ~= "Tween" and mode ~= "Lobby" and mode ~= "Stealth" then
                return
            end
            if mode == "Lobby" then
                Hub.CoinFarm.lobbyFarmEnabled = true
                Hub.CoinFarm.mode = "Lobby"
                if not Hub.CoinFarm.enabled then
                    if Hub.CoinFarm.toggleControl and type(Hub.CoinFarm.toggleControl.SetValue) == "function" then
                        Hub.CoinFarm.toggleControl:SetValue(true)
                    else
                        Hub.CoinFarm.SetEnabled(true)
                    end
                end
            else
                Hub.CoinFarm.lobbyFarmEnabled = false
                Hub.CoinFarm.mode = mode
            end
            Hub.CoinFarm.currentCoin = nil
            Hub.CoinFarm.stealthAnchorPos = nil
            Hub.CoinFarm.stealthAnchorMap = nil
            Hub.CoinFarm.CancelTween()

            if mode ~= "Tween" and mode ~= "Stealth" and Hub.CoinFarm.position ~= "Under" then
                Hub.CoinFarm.DisableUnder()
            end
        end,
    })

    Hub.CoinFarm.positionControl = ctx.Tabs.Farm:Dropdown({
        Title = "Coin Farm Position",
        Flag = "Farm_CoinFarmPosition",
        Values = { "Normal", "Under" },
        Value = Hub.CoinFarm.position,
        Callback = function(position)
            if position ~= "Normal" and position ~= "Under" then
                return
            end
            Hub.CoinFarm.position = position
            Hub.CoinFarm.currentCoin = nil
            Hub.CoinFarm.CancelTween()

            if position ~= "Under" then
                Hub.CoinFarm.DisableUnder()
            end
        end,
    })

    Hub.CoinFarm.movementModeControl = ctx.Tabs.Farm:Dropdown({
        Title = "Movement Mode",
        Flag = "Farm_MovementMode",
        Values = { "Stop and Go", "Continuous" },
        Value = Hub.CoinFarm.movementMode or "Stop and Go",
        Callback = function(mode)
            if mode ~= "Stop and Go" and mode ~= "Continuous" then
                return
            end
            Hub.CoinFarm.movementMode = mode
            if mode == "Continuous" and Hub.CoinFarm.currentCoin then
                Hub.CoinFarm.nextCoin =
                    Hub.CoinFarm.PrecalculateNextCoin(Hub.CoinFarm.currentCoin, Hub.CoinFarm.currentCoin)
            end
        end,
    })

    Hub.CoinFarm.targetingMethodControl = ctx.Tabs.Farm:Dropdown({
        Title = "Targeting Method",
        Flag = "Farm_TargetingMethod",
        Values = { "Advanced method", "Simple method" },
        Value = Hub.CoinFarm.targetingMethod or "Advanced method",
        Callback = function(method)
            if method == "Advanced method" or method == "Simple method" then
                Hub.CoinFarm.targetingMethod = method
                if Hub.CoinFarm.movementMode == "Continuous" and Hub.CoinFarm.currentCoin then
                    Hub.CoinFarm.nextCoin =
                        Hub.CoinFarm.PrecalculateNextCoin(Hub.CoinFarm.currentCoin, Hub.CoinFarm.currentCoin)
                end
            end
        end,
    })
end
