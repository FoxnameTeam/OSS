return function(ctx)
    local Hub = ctx.Hub
    Hub.TouchButtons.ApplySize = function(arg, arg2, arg3)
        if not arg then
            return
        end
        local medium = Hub.TouchButtons.Sizes[arg2] or Hub.TouchButtons.Sizes.Medium
        local str = arg3 == "Rectangle" and "Rectangle" or "Square"
        local textWrapped = str == "Square"

        if textWrapped then
            local n2 = math.floor(medium.size.Y.Offset * 1.25 + 0.5)
            arg.Size = UDim2.fromOffset(n2, n2)
        else
            arg.Size = medium.size
        end

        arg.Text = ""
        local uiCorner = arg:FindFirstChildOfClass("UICorner")

        if uiCorner then
            if str == "Circle" then
                uiCorner.CornerRadius = UDim.new(1, 0)
            elseif str == "Square" then
                uiCorner.CornerRadius = UDim.new(0, 8)
            else
                uiCorner.CornerRadius = UDim.new(0, 12)
            end
        end

        local buttonTitle = arg:FindFirstChild("ButtonTitle")
        local titleDivider = arg:FindFirstChild("TitleDivider")
        local buttonIcon = arg:FindFirstChild("ButtonIcon")
        local statusDot = arg:FindFirstChild("StatusDot")
        local holdHint = arg:FindFirstChild("HoldHint")

        if buttonTitle then
            buttonTitle.Visible = not textWrapped
            buttonTitle.Position = UDim2.fromScale(0.34, 0.08)
            buttonTitle.Size = UDim2.fromScale(0.62, 0.42)
            buttonTitle.TextSize = arg2 == "Small" and 11 or arg2 == "Large" and 16 or 14
        end

        if titleDivider then
            titleDivider.Visible = not textWrapped
            titleDivider.Position = UDim2.fromScale(0.36, 0.52)
            titleDivider.Size = UDim2.new(0.56, 0, 0, 1)
        end

        if buttonIcon then
            buttonIcon.Position = textWrapped and UDim2.fromScale(0.1, 0.1) or UDim2.fromScale(0.06, 0.18)
            buttonIcon.Size = textWrapped and UDim2.fromScale(0.8, 0.8) or UDim2.fromScale(0.24, 0.5)
        end

        if statusDot then
            statusDot.Visible = false
            statusDot.Size = UDim2.fromOffset(arg2 == "Small" and 6 or 8, arg2 == "Small" and 6 or 8)
        end

        if holdHint then
            holdHint.Position = textWrapped and UDim2.fromScale(0.13, 0.68) or UDim2.fromScale(0.34, 0.56)
            holdHint.Size = textWrapped and UDim2.fromScale(0.74, 0.23) or UDim2.fromScale(0.62, 0.34)
            holdHint.TextWrapped = textWrapped
            textWrapped = textWrapped and (arg2 == "Small" and 7 or arg2 == "Large" and 9 or 8)
            local textSize

            if textWrapped then
                textSize = textWrapped
            else
                local n2 = arg2 == "Small" and 9
                local n3

                if n2 then
                    n3 = n2
                else
                    n3 = arg2 == "Large" and 12
                end

                textSize = n3 or 11
            end

            holdHint.TextSize = textSize
        end
    end

    Hub.TouchButtons.ApplyAppearance = function(arg, arg2)
        if not arg or not arg2 then
            return
        end
        local theme = Hub.TouchButtons.Theme
        local backgroundColor = theme.backgroundColor
        local outlineColor = arg2.outlineColor or theme.accentColor
        local color = Color3.new(1, 1, 1)
        arg.BackgroundColor3 = backgroundColor
        arg.BackgroundTransparency = 0.28
        arg.TextColor3 = color
        local uiStroke = arg:FindFirstChildOfClass("UIStroke")

        if uiStroke then
            uiStroke.Color = outlineColor
            uiStroke.Transparency = 0
            uiStroke.Thickness = 3
        end

        local buttonTitle = arg:FindFirstChild("ButtonTitle")
        local titleDivider = arg:FindFirstChild("TitleDivider")
        local buttonIcon = arg:FindFirstChild("ButtonIcon")
        local holdHint = arg:FindFirstChild("HoldHint")

        if buttonTitle then
            buttonTitle.TextColor3 = color
        end

        if titleDivider then
            titleDivider.BackgroundColor3 = outlineColor
            titleDivider.BackgroundTransparency = 0.15
        end

        if buttonIcon then
            if buttonIcon:IsA("ImageLabel") then
                buttonIcon.ImageColor3 = outlineColor
            else
                buttonIcon.TextColor3 = outlineColor
                buttonIcon.TextStrokeColor3 = backgroundColor
            end
        end

        if holdHint then
            holdHint.TextColor3 = color
            holdHint.TextStrokeColor3 = Color3.new(0, 0, 0)
            holdHint.TextStrokeTransparency = 0.35
        end
    end

    Hub.TouchButtons.ForEachStyledButton = function(arg)
        for _, v8 in ipairs({
            Hub.XRayButtonState,
            Hub.AimlockButtonState,
            Hub.GetGunButtonState,
            Hub.BombJumpButtonState,
            Hub.ThrowKnifeButtonState,
            Hub.WallPhaseButtonState,
            Hub.FlyButtonState,
            Hub.NoclipButtonState,
        }) do
            arg(v8, v8.button)
        end

        arg(Hub.AutoShootDragState, Hub.AutoShootDragState.button or Hub.AutoShootTouchButton)
    end

    Hub.TouchButtons.SetThemeColor = function(arg, arg2)
        Hub.TouchButtons.Theme[arg == "outlineColor" and "accentColor" or arg] = arg2

        Hub.TouchButtons.ForEachStyledButton(function(arg3, arg4)
            arg3[arg] = arg2

            if arg4 and arg4.Parent then
                Hub.TouchButtons.ApplyAppearance(arg4, arg3)
            end
        end)
    end

    Hub.TouchButtons.RefreshAllHoldHints = function()
        Hub.TouchButtons.ForEachStyledButton(function(arg, arg2)
            Hub.TouchButtons.UpdateHoldHint(arg, arg2)
        end)
    end

    Hub.ESPColors = {
        Murderer = Color3.new(1, 0, 0.0156863),
        Sheriff = Color3.new(0, 0.6, 1),
        Innocent = Color3.new(0, 1, 0.0313725),
        Gun = Color3.new(0.952941, 1, 0.0745098),
        Zombie = Color3.fromRGB(0, 230, 115),
    }

    Hub.OwnerESPColors = {
        Black = Color3.fromRGB(18, 18, 22),
        Gray = Color3.fromRGB(125, 125, 135),
        White = Color3.fromRGB(245, 245, 250),
    }

    do
        local colorSequence = ColorSequence.new
        local tbl7 = {}
        local v8 = ColorSequenceKeypoint.new(0, Hub.OwnerESPColors.Black)
        local v9 = ColorSequenceKeypoint.new(0.25, Hub.OwnerESPColors.Gray)
        local v10 = ColorSequenceKeypoint.new(0.5, Hub.OwnerESPColors.White)
        local v11 = ColorSequenceKeypoint.new(0.75, Hub.OwnerESPColors.Gray)
        local new = ColorSequenceKeypoint.new
        local black = Hub.OwnerESPColors.Black
        tbl7[1] = v8
        tbl7[2] = v9
        tbl7[3] = v10
        tbl7[4] = v11

        do
            local values = table.pack(new(1, black))
            table.move(values, 1, values.n, 5, tbl7)
        end

        Hub.OwnerESPGradient = colorSequence(tbl7)
    end

    Hub.GetOwnerESPGradientColor = function(arg)
        local n2 = (math.sin((arg or os.clock()) * 1.15) + 1) * 0.5
        if n2 < 0.5 then
            return Hub.OwnerESPColors.Black:Lerp(Hub.OwnerESPColors.Gray, n2 * 2)
        end
        return Hub.OwnerESPColors.Gray:Lerp(Hub.OwnerESPColors.White, (n2 - 0.5) * 2)
    end

    Hub.WorldFeatureConfig = { safezoneModelName = "Foxname_MM2_Safezone", xrayTransparency = 0.72 }
end
