return function(ctx)
    local Hub = ctx.Hub
    local TweenService = ctx.TweenService
    local UserInputService = ctx.UserInputService
    local localChar = ctx.localChar
    local localPlayer = ctx.localPlayer
    Hub.TouchButtons.SetAimEnabled = function(aimEnabled, arg)
        aimEnabled = aimEnabled and true or false
        Hub.AimEnabled = aimEnabled

        if Hub.UpdateAimBinding then
            Hub.UpdateAimBinding()
        end

        Hub.TouchButtons.UpdateText(Hub.AimlockButtonState, "Aimlock", aimEnabled)

        if arg then
            Hub.TouchButtons.SetControlValue(Hub.TouchButtons.AimToggleControl, aimEnabled)
        end

        if Hub.TouchButtons.RefreshQuickMenu then
            Hub.TouchButtons.RefreshQuickMenu()
        end
    end

    Hub.TouchButtons.SetNoclipEnabled = function(arg, arg2)
        local noclipEnabled = arg and true or false
        Hub.NoclipEnabled = noclipEnabled

        if noclipEnabled then
            ctx.fn17()
        else
            ctx.fn18()
        end

        Hub.TouchButtons.UpdateText(Hub.NoclipButtonState, "Noclip", noclipEnabled)

        if arg2 then
            Hub.TouchButtons.SetControlValue(Hub.TouchButtons.NoclipToggleControl, noclipEnabled)
        end
    end

    Hub.TouchButtons.SetFlyEnabled = function(flyEnabled, arg)
        flyEnabled = flyEnabled and true or false
        Hub.FlyEnabled = flyEnabled

        if flyEnabled then
            if Hub.StartFly then
                Hub.StartFly()
            end
        else
            if Hub.StopFly then
                Hub.StopFly()
            end

            if localChar.rootPart then
                localChar.rootPart.Velocity = Vector3.zero
            end
        end

        Hub.TouchButtons.UpdateText(Hub.FlyButtonState, "Fly", flyEnabled)

        if arg then
            Hub.TouchButtons.SetControlValue(Hub.TouchButtons.FlyToggleControl, flyEnabled)
        end
    end

    Hub.TouchButtons.Disconnect = function(arg)
        if arg.beginConn then
            arg.beginConn:Disconnect()
            arg.beginConn = nil
        end

        if arg.inputConn then
            arg.inputConn:Disconnect()
            arg.inputConn = nil
        end

        if arg.globalConn then
            arg.globalConn:Disconnect()
            arg.globalConn = nil
        end

        if arg.endConn then
            arg.endConn:Disconnect()
            arg.endConn = nil
        end

        arg.input = nil
        arg.start = nil
        arg.startPos = nil
        arg.dragging = false
    end

    Hub.TouchButtons.Destroy = function(arg)
        Hub.TouchButtons.Disconnect(arg)

        if arg.button then
            arg.position = arg.button.Position
            arg.button:Destroy()
            arg.button = nil
        end

        if arg.gui then
            arg.gui:Destroy()
            arg.gui = nil
        end
    end

    Hub.TouchButtons.Create = function(arg, name, name2, text, arg2, arg3, arg4)
        if arg.gui and arg.gui.Parent and arg.button and arg.button.Parent then
            local updateDisplay = Hub.TouchButtons.UpdateDisplay

            if arg4 then
            end

            updateDisplay(arg, text, arg2(), arg4)
            Hub.TouchButtons.ApplySize(arg.button, arg.size, arg.shape)
            Hub.TouchButtons.ApplyAppearance(arg.button, arg)
            return
        end

        Hub.TouchButtons.Destroy(arg)
        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = name
        screenGui.ResetOnSpawn = false
        screenGui.IgnoreGuiInset = true
        screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        screenGui.DisplayOrder = 999996

        if
            not pcall(function()
                screenGui.Parent = ctx.getSafeGuiParent()
            end) or not screenGui.Parent
        then
            screenGui.Parent = localPlayer:FindFirstChildOfClass("PlayerGui") or localPlayer:WaitForChild("PlayerGui")
        end
        local textButton = Instance.new("TextButton")
        textButton.Name = name2
        textButton.AnchorPoint = Vector2.new(0.5, 0.5)
        textButton.Position = arg.position or arg.buttonPos or UDim2.new(0.84, 0, 0.62, 0)
        textButton.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
        textButton.BackgroundTransparency = 0.35
        textButton.BorderSizePixel = 0
        textButton.Text = ""
        textButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        textButton.Font = Enum.Font.GothamBold
        textButton.AutoButtonColor = true
        textButton.Active = true
        textButton.ZIndex = 30
        textButton.Parent = screenGui
        Hub.TouchButtons.ApplySize(textButton, arg.size, arg.shape)
        local uiCorner = Instance.new("UICorner")
        uiCorner.CornerRadius = UDim.new(0, 12)
        uiCorner.Parent = textButton
        local uiStroke = Instance.new("UIStroke")
        uiStroke.Thickness = 1.5
        uiStroke.Color = Color3.fromRGB(255, 255, 255)
        uiStroke.Transparency = 0.4
        uiStroke.Parent = textButton
        local textLabel = Instance.new("TextLabel")
        textLabel.Name = "ButtonTitle"
        textLabel.BackgroundTransparency = 1
        textLabel.Font = Enum.Font.GothamBold
        textLabel.Text = text
        textLabel.TextColor3 = Color3.fromRGB(240, 236, 247)
        textLabel.TextXAlignment = Enum.TextXAlignment.Center
        textLabel.TextYAlignment = Enum.TextYAlignment.Center
        textLabel.ZIndex = textButton.ZIndex + 1
        textLabel.Parent = textButton
        local frame = Instance.new("Frame")
        frame.Name = "TitleDivider"
        frame.BorderSizePixel = 0
        frame.BackgroundColor3 = Color3.fromRGB(174, 92, 255)
        frame.ZIndex = textButton.ZIndex + 1
        frame.Parent = textButton
        local imageLabel = Instance.new("ImageLabel")
        imageLabel.Name = "ButtonIcon"
        imageLabel.BackgroundTransparency = 1
        imageLabel.ImageColor3 = Color3.fromRGB(174, 92, 255)
        imageLabel.ScaleType = Enum.ScaleType.Fit
        imageLabel.ZIndex = textButton.ZIndex + 1
        imageLabel.Parent = textButton
        Hub.TouchButtons.ApplyLucideIcon(imageLabel, text)
        local frame2 = Instance.new("Frame")
        frame2.Name = "StatusDot"
        frame2.AnchorPoint = Vector2.new(0.5, 0.5)
        frame2.BorderSizePixel = 0
        frame2.ZIndex = textButton.ZIndex + 2
        frame2.Parent = textButton
        local uiCorner2 = Instance.new("UICorner")
        uiCorner2.CornerRadius = UDim.new(1, 0)
        uiCorner2.Parent = frame2
        local textLabel2 = Instance.new("TextLabel")
        textLabel2.Name = "HoldHint"
        textLabel2.BackgroundTransparency = 1
        textLabel2.Font = Enum.Font.GothamMedium
        textLabel2.TextColor3 = Color3.fromRGB(174, 168, 185)
        textLabel2.TextXAlignment = Enum.TextXAlignment.Center
        textLabel2.TextYAlignment = Enum.TextYAlignment.Center
        textLabel2.TextTruncate = Enum.TextTruncate.None
        textLabel2.TextWrapped = false
        textLabel2.ZIndex = textButton.ZIndex + 1
        textLabel2.Parent = textButton
        Hub.TouchButtons.ApplySize(textButton, arg.size, arg.shape)
        Hub.TouchButtons.ApplyAppearance(textButton, arg)
        arg.gui = screenGui
        arg.button = textButton
        local updateDisplay = Hub.TouchButtons.UpdateDisplay

        if arg4 then
        end

        updateDisplay(arg, text, arg2(), arg4)

        textButton.Activated:Connect(function()
            if Hub.TouchButtons.ShouldSuppressActivation(arg) then
                return
            end

            if arg4 then
                arg3()
            else
                arg3(not arg2())
            end
        end)

        Hub.TouchButtons.BindHoldDrag(arg, textButton, "position")
    end

    Hub.TouchButtons.ToggleGetGunButton = function(arg)
        local getGunButtonState = Hub.GetGunButtonState
        getGunButtonState.enabled = arg and true or false

        if getGunButtonState.enabled then
            Hub.TouchButtons.Create(getGunButtonState, "Foxname_MM2_GetGunButton", "GetGunButton", "Get Gun", function()
                return false
            end, function()
                if Hub.TakeDroppedGunOnce then
                    Hub.TakeDroppedGunOnce()
                end
            end, true)
        else
            Hub.TouchButtons.Destroy(getGunButtonState)
        end
    end

    Hub.TouchButtons.ToggleBombJumpButton = function(arg)
        local bombJumpButtonState = Hub.BombJumpButtonState
        bombJumpButtonState.enabled = arg and true or false

        if bombJumpButtonState.enabled then
            Hub.TouchButtons.Create(
                bombJumpButtonState,
                "Foxname_MM2_BombJumpButton",
                "BombJumpButton",
                "Bomb Jump",
                function()
                    return false
                end,
                function()
                    if Hub.RunBombJump then
                        Hub.RunBombJump()
                    end
                end,
                true
            )
        else
            Hub.TouchButtons.Destroy(bombJumpButtonState)
        end
    end

    Hub.TouchButtons.ToggleXRayButton = function(arg)
        local xRayButtonState = Hub.XRayButtonState
        xRayButtonState.enabled = arg and true or false

        if xRayButtonState.enabled then
            Hub.TouchButtons.Create(xRayButtonState, "Foxname_MM2_XRayButton", "XRayButton", "XRay", function()
                return Hub.XRayEnabled
            end, function(arg2)
                Hub.TouchButtons.SetXRayEnabled(arg2, true)
            end)
        else
            Hub.TouchButtons.Destroy(xRayButtonState)
        end
    end

    Hub.TouchButtons.ToggleAimlockButton = function(arg)
        local aimlockButtonState = Hub.AimlockButtonState
        aimlockButtonState.enabled = arg and true or false

        if aimlockButtonState.enabled then
            Hub.TouchButtons.Create(
                aimlockButtonState,
                "Foxname_MM2_AimlockButton",
                "AimlockButton",
                "Aimlock",
                function()
                    return Hub.AimEnabled
                end,
                function(arg2)
                    Hub.TouchButtons.SetAimEnabled(arg2, true)
                end
            )
        else
            Hub.TouchButtons.Destroy(aimlockButtonState)
        end
    end

    Hub.TouchButtons.ToggleFlyButton = function(arg)
        local flyButtonState = Hub.FlyButtonState
        flyButtonState.enabled = arg and true or false

        if flyButtonState.enabled then
            Hub.TouchButtons.Create(flyButtonState, "Foxname_MM2_FlyButton", "FlyButton", "Fly", function()
                return Hub.FlyEnabled
            end, function(arg2)
                Hub.TouchButtons.SetFlyEnabled(arg2, true)
            end)
        else
            Hub.TouchButtons.Destroy(flyButtonState)
        end
    end

    Hub.TouchButtons.ToggleNoclipButton = function(arg)
        local noclipButtonState = Hub.NoclipButtonState
        noclipButtonState.enabled = arg and true or false

        if noclipButtonState.enabled then
            Hub.TouchButtons.Create(noclipButtonState, "Foxname_MM2_NoclipButton", "NoclipButton", "Noclip", function()
                return Hub.NoclipEnabled
            end, function(arg2)
                Hub.TouchButtons.SetNoclipEnabled(arg2, true)
            end)
        else
            Hub.TouchButtons.Destroy(noclipButtonState)
        end
    end

    Hub.TouchButtons.ToggleThrowKnifeButton = function(arg)
        local throwKnifeButtonState = Hub.ThrowKnifeButtonState
        throwKnifeButtonState.enabled = arg and true or false

        if throwKnifeButtonState.enabled then
            Hub.TouchButtons.Create(
                throwKnifeButtonState,
                "Foxname_MM2_ThrowKnifeButton",
                "ThrowKnifeButton",
                "Throw Knife",
                function()
                    return false
                end,
                function()
                    if Hub.TriggerThrowKnifeInput then
                        Hub.TriggerThrowKnifeInput()
                    end
                end,
                true
            )
        else
            Hub.TouchButtons.Destroy(throwKnifeButtonState)
        end
    end

    Hub.TouchButtons.ToggleAutoShootButton = function(arg)
        local autoShootDragState = Hub.AutoShootDragState
        autoShootDragState.enabled = arg and true or false
        Hub.AutoShootState.enabled = autoShootDragState.enabled

        if autoShootDragState.enabled then
            Hub.TouchButtons.Create(
                autoShootDragState,
                "Foxname_MM2_AutoShootButton",
                "AutoShootButton",
                "Shoot",
                function()
                    return false
                end,
                function()
                    if Hub.TriggerAutoShootInput then
                        Hub.TriggerAutoShootInput()
                    elseif Hub.UpdateAutoShoot then
                        Hub.UpdateAutoShoot()
                    end
                end,
                true
            )

            Hub.AutoShootTouchButton = autoShootDragState.button
        else
            Hub.TouchButtons.Destroy(autoShootDragState)
            Hub.AutoShootTouchButton = nil
        end
    end

    Hub.TouchButtons.ToggleShootButton = Hub.TouchButtons.ToggleAutoShootButton
    Hub.ToggleThrowKnifeButton = Hub.TouchButtons.ToggleThrowKnifeButton
    Hub.ToggleAutoShoot = Hub.TouchButtons.ToggleAutoShootButton

    Hub.TouchButtons.RefreshQuickMenu = function()
        local actions = Hub.QuickMenuState.actions
        local xRay = actions.XRay
        local aimlock = actions.Aimlock

        if xRay and xRay.Parent then
            xRay.Text = Hub.XRayEnabled and "XRay ON" or "XRay"
            xRay.BackgroundColor3 = Hub.XRayEnabled and Color3.fromRGB(210, 45, 90) or Color3.fromRGB(22, 22, 25)
        end

        if aimlock and aimlock.Parent then
            aimlock.Text = Hub.AimEnabled and "Aim ON" or "Aimlock"
            aimlock.BackgroundColor3 = Hub.AimEnabled and Color3.fromRGB(210, 45, 90) or Color3.fromRGB(22, 22, 25)
        end
    end

    Hub.TouchButtons.PositionQuickMenuActions = function(arg)
        local quickMenuState = Hub.QuickMenuState
        local button = quickMenuState.button
        if not button or not button.Parent then
            return
        end
        local currentCamera2 = workspace.CurrentCamera
        local n2 = button.AbsolutePosition.X + button.AbsoluteSize.X * 0.5
                    > (currentCamera2 and currentCamera2.ViewportSize.X or 1000) * 0.5
                and -1
            or 1

        local tbl7 = {
            Shoot = Vector2.new(48 * n2, -132),
            Throw = Vector2.new(108 * n2, -88),
            GetGun = Vector2.new(140 * n2, -24),
            BombJump = Vector2.new(132 * n2, 48),
            XRay = Vector2.new(82 * n2, 108),
            Aimlock = Vector2.new(16 * n2, 138),
            WallPhase = Vector2.new(-52 * n2, 124),
        }

        for k, action in pairs(quickMenuState.actions) do
            if action and action.Parent then
                local vector2 = tbl7[k] or Vector2.zero
                local udim2 = UDim2.new(
                    quickMenuState.position.X.Scale,
                    quickMenuState.position.X.Offset + vector2.X,
                    quickMenuState.position.Y.Scale,
                    quickMenuState.position.Y.Offset + vector2.Y
                )

                if quickMenuState.open then
                    action.Visible = true

                    if arg then
                        TweenService
                            :Create(
                                action,
                                TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                                { Position = udim2, BackgroundTransparency = 0.18, TextTransparency = 0 }
                            )
                            :Play()
                    else
                        action.Position = udim2
                        action.BackgroundTransparency = 0.18
                        action.TextTransparency = 0
                    end
                elseif arg then
                    local tbl8 =
                        { Position = quickMenuState.position, BackgroundTransparency = 1, TextTransparency = 1 }
                    TweenService
                        :Create(action, TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.In), tbl8)
                        :Play()

                    task.delay(0.12, function()
                        if action.Parent and not quickMenuState.open then
                            action.Visible = false
                        end
                    end)
                else
                    action.Position = quickMenuState.position
                    action.BackgroundTransparency = 1
                    action.TextTransparency = 1
                    action.Visible = false
                end
            end
        end
    end

    Hub.TouchButtons.SetQuickMenuOpen = function(arg, arg2)
        Hub.QuickMenuState.open = arg and true or false
        local button = Hub.QuickMenuState.button

        if button and button.Parent then
            button.Text = Hub.QuickMenuState.open and "Ã—" or "Quick"
        end

        Hub.TouchButtons.PositionQuickMenuActions(arg2 ~= false)
    end

    Hub.TouchButtons.DestroyQuickMenu = function()
        local quickMenuState = Hub.QuickMenuState

        if quickMenuState.button and quickMenuState.button.Parent then
            quickMenuState.position = quickMenuState.button.Position
        end

        for _, connection in ipairs(quickMenuState.connections) do
            if connection and connection.Connected then
                connection:Disconnect()
            end
        end

        table.clear(quickMenuState.connections)
        table.clear(quickMenuState.actions)

        if quickMenuState.gui then
            quickMenuState.gui:Destroy()
        end

        quickMenuState.gui = nil
        quickMenuState.button = nil
        quickMenuState.open = false
        quickMenuState.dragging = false
        quickMenuState.dragInput = nil
    end

    Hub.TouchButtons.ToggleQuickMenu = function(arg)
        local quickMenuState = Hub.QuickMenuState
        quickMenuState.enabled = arg and true or false
        if not quickMenuState.enabled then
            Hub.TouchButtons.DestroyQuickMenu()
            return
        end

        if
            quickMenuState.gui
            and quickMenuState.gui.Parent
            and quickMenuState.button
            and quickMenuState.button.Parent
        then
            return
        end
        Hub.TouchButtons.DestroyQuickMenu()
        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = "Foxname_MM2_QuickMenu"
        screenGui.ResetOnSpawn = false
        screenGui.IgnoreGuiInset = true
        screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        screenGui.DisplayOrder = 999998

        if
            not pcall(function()
                screenGui.Parent = ctx.getSafeGuiParent()
            end) or not screenGui.Parent
        then
            screenGui.Parent = localPlayer:FindFirstChildOfClass("PlayerGui") or localPlayer:WaitForChild("PlayerGui")
        end

        local function fn35(parent, size, textSize)
            parent.AnchorPoint = Vector2.new(0.5, 0.5)
            parent.Size = size
            parent.BackgroundColor3 = Color3.fromRGB(22, 22, 25)
            parent.BorderSizePixel = 0
            parent.TextColor3 = Color3.fromRGB(255, 255, 255)
            parent.Font = Enum.Font.GothamBold
            parent.TextSize = textSize
            parent.AutoButtonColor = true
            parent.Active = true
            parent.ZIndex = 50
            parent.Parent = screenGui
            local uiCorner = Instance.new("UICorner")
            uiCorner.CornerRadius = UDim.new(0, 12)
            uiCorner.Parent = parent
            local uiStroke = Instance.new("UIStroke")
            uiStroke.Thickness = 1.5
            uiStroke.Color = Color3.fromRGB(240, 55, 100)
            uiStroke.Transparency = 0.12
            uiStroke.Parent = parent
        end

        local textButton = Instance.new("TextButton")
        textButton.Name = "QuickMenuButton"
        textButton.Text = "Quick"
        textButton.Position = quickMenuState.position
        fn35(textButton, UDim2.fromOffset(58, 58), 14)
        quickMenuState.gui = screenGui
        quickMenuState.button = textButton

        for _, v9 in ipairs({
            {
                "Shoot",
                "Shoot",
                function()
                    if Hub.TriggerAutoShootInput then
                        Hub.TriggerAutoShootInput()
                    end
                end,
            },
            {
                "Throw",
                "Throw",
                function()
                    if Hub.TriggerThrowKnifeInput then
                        Hub.TriggerThrowKnifeInput()
                    end
                end,
            },
            {
                "GetGun",
                "Gun",
                function()
                    if Hub.TakeDroppedGunOnce then
                        Hub.TakeDroppedGunOnce()
                    end
                end,
            },
            {
                "BombJump",
                "Bomb",
                function()
                    if Hub.RunBombJump then
                        Hub.RunBombJump()
                    end
                end,
            },
            {
                "XRay",
                "XRay",
                function()
                    Hub.TouchButtons.SetXRayEnabled(not Hub.XRayEnabled, true)
                end,
            },
            {
                "Aimlock",
                "Aimlock",
                function()
                    Hub.TouchButtons.SetAimEnabled(not Hub.AimEnabled, true)
                end,
            },
            {
                "WallPhase",
                "Wall Glitch",
                function()
                    local wallPhaseAssist = Hub.WallPhaseAssist

                    if wallPhaseAssist and type(wallPhaseAssist.Run) == "function" then
                        wallPhaseAssist.Run()
                    end
                end,
            },
        }) do
            local textButton2 = Instance.new("TextButton")
            textButton2.Name = v9[1] .. "QuickAction"
            textButton2.Text = v9[2]
            textButton2.Position = quickMenuState.position
            fn35(textButton2, UDim2.fromOffset(68, 40), 13)
            textButton2.Visible = false
            textButton2.BackgroundTransparency = 1
            textButton2.TextTransparency = 1
            quickMenuState.actions[v9[1]] = textButton2
            table.insert(quickMenuState.connections, textButton2.Activated:Connect(v9[3]))
        end

        table.insert(
            quickMenuState.connections,
            textButton.Activated:Connect(function()
                if quickMenuState.dragMoved then
                    quickMenuState.dragMoved = false
                    return
                end
                Hub.TouchButtons.SetQuickMenuOpen(not quickMenuState.open, true)
            end)
        )

        table.insert(
            quickMenuState.connections,
            textButton.InputBegan:Connect(function(input)
                local userInputType = input.UserInputType
                if userInputType ~= Enum.UserInputType.Touch and userInputType ~= Enum.UserInputType.MouseButton1 then
                    return
                end
                quickMenuState.dragging = true
                quickMenuState.dragInput = input
                quickMenuState.dragStart = input.Position
                quickMenuState.dragStartPosition = textButton.Position
                quickMenuState.dragMoved = false
                local connection = nil

                connection = input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        quickMenuState.dragging = false
                        quickMenuState.position = textButton.Position

                        if connection then
                            connection:Disconnect()
                            connection = nil
                        end

                        task.defer(function()
                            quickMenuState.dragMoved = false
                        end)
                    end
                end)
            end)
        )

        table.insert(
            quickMenuState.connections,
            textButton.InputChanged:Connect(function(input)
                local userInputType = input.UserInputType

                if userInputType == Enum.UserInputType.Touch or userInputType == Enum.UserInputType.MouseMovement then
                    quickMenuState.dragInput = input
                end
            end)
        )

        table.insert(
            quickMenuState.connections,
            UserInputService.InputChanged:Connect(function(input)
                if
                    not quickMenuState.dragging
                    or input ~= quickMenuState.dragInput
                    or not quickMenuState.dragStart
                    or not quickMenuState.dragStartPosition
                then
                    return
                end
                local n2 = input.Position - quickMenuState.dragStart

                if n2.Magnitude > 7 then
                    quickMenuState.dragMoved = true
                end

                textButton.Position = UDim2.new(
                    quickMenuState.dragStartPosition.X.Scale,
                    quickMenuState.dragStartPosition.X.Offset + n2.X,
                    quickMenuState.dragStartPosition.Y.Scale,
                    quickMenuState.dragStartPosition.Y.Offset + n2.Y
                )
                quickMenuState.position = textButton.Position
                Hub.TouchButtons.PositionQuickMenuActions(false)
            end)
        )

        Hub.TouchButtons.RefreshQuickMenu()
        Hub.TouchButtons.SetQuickMenuOpen(false, false)
    end
end
