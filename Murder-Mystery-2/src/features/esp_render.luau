return function(ctx)
    local Hub = ctx.Hub
    local RunService = ctx.RunService
    local UserInputService = ctx.UserInputService
    local localPlayer = ctx.localPlayer
    local trackConn = ctx.trackConn
    Hub.ESPRenderCache = {
        nametagInterval = 0.4,
        roleInterval = UserInputService.TouchEnabled and 0.75 or 0.6,
        lineInterval = UserInputService.TouchEnabled and 0.041666666666666664 or 0.033333333333333333,
        passiveInterval = UserInputService.TouchEnabled and 0.083333333333333329 or 0.066666666666666666,
        lastFrameUpdate = 0,
        lastRoleUpdate = 0,
        wasActive = false,
        murderer = nil,
        sheriff = nil,
    }

    trackConn(RunService.RenderStepped:Connect(function()
        local playerESP = Hub.PlayerESP or Hub.LineESP or Hub.NametagESP or Hub.ESP360
        local gunESP = Hub.GunESP or Hub.ESP360
        local flag7 = not playerESP

        if flag7 and not gunESP then
            if Hub.ESPRenderCache.wasActive then
                Hub.ESPRenderCache.wasActive = false

                for _, v9 in pairs(Hub.ESPTable) do
                    if v9.Highlight then
                        v9.Highlight.Enabled = false
                    end

                    if v9.Billboard then
                        v9.Billboard.Enabled = false
                    end

                    if v9.Line then
                        v9.Line.Visible = false
                    end

                    ctx.fn13(v9.Arrow, v9.ArrowDistance)
                end

                for _, v9 in pairs(Hub.GunESPTable) do
                    if v9.Line then
                        v9.Line.Visible = false
                    end

                    if v9.Billboard then
                        v9.Billboard.Enabled = false
                    end

                    ctx.fn13(v9.Arrow, v9.ArrowDistance)
                end
            end

            return
        end

        Hub.ESPRenderCache.wasActive = true
        local now = os.clock()
        if
            now - Hub.ESPRenderCache.lastFrameUpdate
            < (
                (Hub.LineESP or Hub.GunESP) and Hub.ESPRenderCache.lineInterval
                or Hub.ESP360 and Hub.ESPRenderCache.lineInterval
                or Hub.ESPRenderCache.passiveInterval
            )
        then
            return
        end
        Hub.ESPRenderCache.lastFrameUpdate = now
        local currentCamera2 = workspace.CurrentCamera
        if not currentCamera2 then
            return
        end
        ctx.currentCamera = currentCamera2
        local viewportSize = currentCamera2.ViewportSize
        local character_ = localPlayer.Character
        character_ = character_ and character_:FindFirstChild("HumanoidRootPart")

        if playerESP then
            if Hub.ESPRenderCache.roleInterval <= now - Hub.ESPRenderCache.lastRoleUpdate then
                Hub.ESPRenderCache.lastRoleUpdate = now
                Hub.ESPRenderCache.murderer = ctx.fn30()
                Hub.ESPRenderCache.sheriff = ctx.fn31()
            end
        end

        if flag7 then
            for _, v9 in pairs(Hub.ESPTable) do
                if v9.Highlight then
                    v9.Highlight.Enabled = false
                end

                if v9.Billboard then
                    v9.Billboard.Enabled = false
                end

                if v9.Line then
                    v9.Line.Visible = false
                end
            end
        else
            for k, v9 in pairs(Hub.ESPTable) do
                local head = v9.Head
                local hrp = v9.HRP
                local v10 = ctx.fn6(k)
                local v11 = ctx.fn9(k)
                local v12 = v10 or v11

                if not head or not hrp or not hrp.Parent then
                    v9.Highlight.Enabled = false
                    v9.Billboard.Enabled = false
                    v9.Line.Visible = false
                    ctx.fn13(v9.Arrow, v9.ArrowDistance)
                elseif ctx.fn25(k) and not v12 then
                    v9.Highlight.Enabled = false
                    v9.Billboard.Enabled = false
                    v9.Line.Visible = false
                    ctx.fn13(v9.Arrow, v9.ArrowDistance)
                else
                    local role = (ctx.fn28 and ctx.fn28(k)) or (ctx.fn27 and ctx.fn27(k))
                    local lastRole

                    if role == "Zombie" then
                        lastRole = "Zombie"
                    elseif k == Hub.ESPRenderCache.murderer or role == "Murderer" then
                        lastRole = "Murderer"
                    elseif k == Hub.ESPRenderCache.sheriff or role == "Sheriff" then
                        lastRole = "Sheriff"
                    else
                        lastRole = "Innocent"
                    end

                    local color = v10 and Hub.GetOwnerESPGradientColor(now)
                        or v11 and Color3.fromRGB(180, 85, 255)
                        or Hub.ESPColors[lastRole]
                        or Hub.ESPColors.Innocent

                    if Hub.ESP360 and (lastRole == "Murderer" or lastRole == "Sheriff" or lastRole == "Zombie") then
                        ctx.fn14(
                            v9.Arrow,
                            v9.ArrowDistance,
                            hrp.Position,
                            Hub.ESPColors[lastRole],
                            viewportSize,
                            character_
                        )
                    else
                        ctx.fn13(v9.Arrow, v9.ArrowDistance)
                    end

                    if Hub.PlayerESP then
                        if v9.Highlight.Adornee ~= character then
                            v9.Highlight.Adornee = character
                        end

                        v9.Highlight.Enabled = true

                        if
                            v12
                            or v9._lastRole ~= lastRole
                            or v9._lastStyle ~= Hub.PlayerESPStyle
                            or v9.Highlight.FillColor ~= color
                        then
                            v9.Highlight.FillColor = color
                            v9.Highlight.OutlineColor = color
                            v9.Highlight.FillTransparency = Hub.PlayerESPStyle == "Outline" and 1 or 0.3
                            v9.Highlight.OutlineTransparency = 0
                            v9._lastRole = lastRole
                            v9._lastStyle = Hub.PlayerESPStyle
                        end
                    else
                        v9.Highlight.Enabled = false
                    end

                    v9.Billboard.Enabled = Hub.NametagESP

                    if Hub.NametagESP then
                        if v9.OwnerGradient then
                            v9.OwnerGradient.Enabled = v10

                            if v10 then
                                v9.OwnerGradient.Rotation = 90
                                v9.OwnerGradient.Offset = Vector2.new(0, math.sin(now * 0.7) * 0.28)
                                v9.Text.TextColor3 = Color3.new(1, 1, 1)
                            elseif v12 then
                                v9.Text.TextColor3 = color
                            end
                        elseif v12 then
                            v9.Text.TextColor3 = color
                        end

                        if Hub.ESPRenderCache.nametagInterval <= now - (v9._lastNametagUpdate or 0) then
                            v9._lastNametagUpdate = now
                            local str = ""

                            if character_ then
                                str = " | "
                                    .. tostring(math.floor((hrp.Position - character_.Position).Magnitude + 0.5))
                                    .. " studs"
                            end

                            v9.Text.TextSize = v12 and 15 or 14
                            v9.Text.Text = v10 and k.Name .. " [Owner | " .. lastRole .. "]" .. str
                                or v11 and k.Name .. " [Same Script | " .. lastRole .. "]" .. str
                                or k.Name .. " [" .. lastRole .. "]" .. str
                            v9.Text.TextColor3 = v10 and Color3.new(1, 1, 1) or color
                        end
                    end

                    if Hub.LineESP then
                        local v13 = currentCamera2:WorldToViewportPoint(head.Position)

                        if v13.Z > 0 then
                            ctx.fn16(
                                v9.Line,
                                Vector2.new(viewportSize.X * 0.5, 0),
                                Vector2.new(math.clamp(v13.X, 0, viewportSize.X), math.clamp(v13.Y, 0, viewportSize.Y)),
                                color
                            )
                        else
                            v9.Line.Visible = false
                        end
                    else
                        v9.Line.Visible = false
                    end
                end
            end
        end

        if not gunESP then
            for _, v9 in pairs(Hub.GunESPTable) do
                if v9.Line then
                    v9.Line.Visible = false
                end

                if v9.Billboard then
                    v9.Billboard.Enabled = false
                end

                ctx.fn13(v9.Arrow, v9.ArrowDistance)
            end
        else
            for k, v9 in pairs(Hub.GunESPTable) do
                v9.Billboard.Enabled = Hub.GunESP
                v9.Line.Visible = Hub.GunESP

                if Hub.ESP360 then
                    ctx.fn14(v9.Arrow, v9.ArrowDistance, k.Position, Hub.ESPColors.Gun, viewportSize, character_)
                else
                    ctx.fn13(v9.Arrow, v9.ArrowDistance)
                end

                if Hub.GunESP then
                    local v10, v11 = currentCamera2:WorldToViewportPoint(k.Position)

                    if v11 and v10.Z > 0 then
                        local gun = Hub.ESPColors.Gun
                        v9.TextLabel.TextColor3 = gun
                        local vector2 = Vector2.new
                        local clamp = math.clamp
                        local y = v10.Y
                        local y2 = viewportSize.Y
                        ctx.fn16(
                            v9.Line,
                            Vector2.new(viewportSize.X * 0.5, 0),
                            vector2(math.clamp(v10.X, 0, viewportSize.X), clamp(y, 0, y2)),
                            gun
                        )
                        v9.Billboard.StudsOffset = Vector3.new(0, 3, 0)
                    else
                        v9.Line.Visible = false
                    end
                end
            end
        end
    end))
end
