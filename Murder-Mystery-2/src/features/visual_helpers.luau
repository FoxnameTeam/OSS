return function(ctx)
    ctx.v8 = nil
    local Hub = ctx.Hub
    local Players = ctx.Players
    local RunService = ctx.RunService
    local UserInputService = ctx.UserInputService
    local localPlayer = ctx.localPlayer
    local trackConn = ctx.trackConn
    ctx.getSafeGuiParent = function()
        if gethui then
            local ok, result = pcall(function()
                return gethui()
            end)

            if ok and result then
                return result
            end
        end

        local ok, result = pcall(function()
            return game:GetService("CoreGui")
        end)

        if ok and result then
            return result
        end
        return localPlayer:WaitForChild("PlayerGui")
    end

    ctx.createScreenGui = function()
        if ctx.v8 and ctx.v8.Parent then
            return ctx.v8
        end
        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = "Foxname_MM2_Overlay"
        screenGui.ResetOnSpawn = false
        screenGui.IgnoreGuiInset = true
        screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        screenGui.DisplayOrder = 999999

        if
            not pcall(function()
                screenGui.Parent = ctx.getSafeGuiParent()
            end) or not screenGui.Parent
        then
            screenGui.Parent = localPlayer:FindFirstChildOfClass("PlayerGui") or localPlayer:WaitForChild("PlayerGui")
        end
        ctx.v8 = screenGui
        return screenGui
    end

    ctx.espEnsure360Arrow = function()
        local v9 = ctx.createScreenGui()
        local imageLabel = Instance.new("ImageLabel")
        imageLabel.Name = "ESP360Arrow"
        imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
        imageLabel.Size = UDim2.fromOffset(34, 34)
        imageLabel.BackgroundTransparency = 1
        imageLabel.Image = "rbxassetid://97136202386756"
        imageLabel.Visible = false
        imageLabel.ZIndex = 20
        imageLabel.Parent = v9
        local textLabel = Instance.new("TextLabel")
        textLabel.Name = "ESP360Distance"
        textLabel.AnchorPoint = Vector2.new(0.5, 0)
        textLabel.Size = UDim2.fromOffset(90, 22)
        textLabel.BackgroundTransparency = 1
        textLabel.Font = Enum.Font.GothamBold
        textLabel.TextSize = 17
        textLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
        textLabel.TextStrokeTransparency = 0.25
        textLabel.Visible = false
        textLabel.ZIndex = 21
        textLabel.Parent = v9
        return imageLabel, textLabel
    end

    ctx.fn13 = function(arg, arg2)
        if arg then
            arg.Visible = false
        end

        if arg2 then
            arg2.Visible = false
        end
    end

    ctx.fn14 = function(arg, arg2, arg3, imageColor3, arg4, arg5)
        if not arg or not arg2 or not arg3 then
            ctx.fn13(arg, arg2)
            return
        end
        local v9, v10 = ctx.currentCamera:WorldToViewportPoint(arg3)
        if v10 and v9.Z > 0 and v9.X >= 48 and v9.X <= arg4.X - 48 and v9.Y >= 48 and v9.Y <= arg4.Y - 48 then
            ctx.fn13(arg, arg2)
            return
        end
        local cFrame = ctx.currentCamera.CFrame
        local v11 = cFrame:VectorToObjectSpace(arg3 - cFrame.Position)
        local vector2 = Vector2.new(v11.X, v11.Y)
        local vector22

        if vector2.Magnitude < 0.001 then
            vector22 = Vector2.new(0, -1)
        else
            vector22 = vector2.Unit
        end

        local n2 = math.max(1, arg4.X * 0.5 - 48)
        local n3 = math.max(1, arg4.Y * 0.5 - 48)
        local n4 = vector22
            * math.min(
                math.abs(vector22.X) > 0.001 and n2 / math.abs(vector22.X) or math.huge,
                math.abs(vector22.Y) > 0.001 and n3 / math.abs(vector22.Y) or math.huge
            )
        local vector23 = Vector2.new(arg4.X * 0.5 + n4.X, arg4.Y * 0.5 - n4.Y)
        arg.Position = UDim2.fromOffset(vector23.X, vector23.Y)
        arg.Rotation = math.deg(math.atan2(vector22.X, vector22.Y))
        arg.ImageColor3 = imageColor3
        arg.Visible = true
        arg5 = arg5 and arg5.Position or cFrame.Position
        arg2.Position = UDim2.fromOffset(vector23.X, vector23.Y + 18)
        arg2.Text = tostring(math.floor((arg3 - arg5).Magnitude + 0.5))
        arg2.TextColor3 = imageColor3
        arg2.Visible = true
    end

    Hub.Crosshair.RestoreCursor = function()
        local crosshair = Hub.Crosshair
        crosshair.suppressCursor = false

        if crosshair.cursorHidden then
            if crosshair.originalMouseIconEnabled ~= nil then
                UserInputService.MouseIconEnabled = crosshair.originalMouseIconEnabled
            end
        end

        crosshair.cursorHidden = false
        crosshair.originalMouseIconEnabled = nil
    end

    Hub.Crosshair.HideCursor = function()
        local crosshair = Hub.Crosshair

        if not crosshair.cursorHidden then
            crosshair.originalMouseIconEnabled = UserInputService.MouseIconEnabled
            crosshair.cursorHidden = true
        end

        crosshair.suppressCursor = true
        UserInputService.MouseIconEnabled = false
    end

    Hub.Crosshair.Destroy = function()
        local crosshair = Hub.Crosshair

        if crosshair.connection then
            crosshair.connection:Disconnect()
            crosshair.connection = nil
        end

        if crosshair.cursorConnection then
            crosshair.cursorConnection:Disconnect()
            crosshair.cursorConnection = nil
        end

        if crosshair.root then
            crosshair.root:Destroy()
            crosshair.root = nil
        end

        table.clear(crosshair.parts)
        crosshair.angle = 0
        crosshair.lastUpdate = 0
        Hub.Crosshair.RestoreCursor()
    end

    Hub.Crosshair.ApplyAppearance = function()
        local crosshair = Hub.Crosshair
        local color = crosshair.rgb and Color3.fromHSV(os.clock() * 0.16 % 1, 0.9, 1) or crosshair.color

        for _, part in ipairs(crosshair.parts) do
            if part and part.Parent then
                part.ImageColor3 = color
            end
        end
    end

    Hub.Crosshair.Rebuild = function()
        local crosshair = Hub.Crosshair
        Hub.Crosshair.Destroy()
        if not crosshair.enabled then
            return
        end
        local frame = Instance.new("Frame")
        frame.Name = "CustomCrosshair"
        frame.AnchorPoint = Vector2.new(0.5, 0.5)
        frame.Position = UDim2.fromScale(0.5, 0.5)
        frame.Size = UDim2.fromOffset(crosshair.size, crosshair.size)
        frame.BackgroundTransparency = 1
        frame.BorderSizePixel = 0
        frame.ZIndex = 100
        frame.Parent = ctx.createScreenGui()
        crosshair.root = frame
        local v9 = crosshair.icons[crosshair.style]

        if not v9 then
            frame:Destroy()
            crosshair.root = nil
            return
        end

        local image = type(v9) == "table" and v9.image or v9
        local imageLabel = Instance.new("ImageLabel")
        imageLabel.Name = "Lucide_" .. crosshair.style
        imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
        imageLabel.Position = UDim2.fromScale(0.5, 0.5)
        imageLabel.Size = UDim2.fromScale(1, 1)
        imageLabel.BackgroundTransparency = 1
        imageLabel.Image = image

        if type(v9) == "table" then
            imageLabel.ImageRectSize = v9.rectSize or Vector2.zero
            imageLabel.ImageRectOffset = v9.rectPosition or Vector2.zero
        end

        imageLabel.ImageColor3 = crosshair.color
        imageLabel.ScaleType = Enum.ScaleType.Fit
        imageLabel.ZIndex = 101
        imageLabel.Parent = frame
        table.insert(crosshair.parts, imageLabel)
        Hub.Crosshair.ApplyAppearance()
        crosshair.lastUpdate = os.clock()

        local suppressingCursor = false
        crosshair.cursorConnection = UserInputService:GetPropertyChangedSignal("MouseIconEnabled"):Connect(function()
            if suppressingCursor then
                return
            end
            if crosshair.enabled and crosshair.suppressCursor and UserInputService.MouseIconEnabled then
                suppressingCursor = true
                UserInputService.MouseIconEnabled = false
                suppressingCursor = false
            end
        end)

        crosshair.connection = RunService.RenderStepped:Connect(function(deltaTime)
            if not crosshair.enabled or not crosshair.root or not crosshair.root.Parent then
                return
            end
            local now = os.clock()
            local n2 = now - crosshair.lastUpdate
            if n2 < crosshair.frameInterval then
                return
            end
            crosshair.lastUpdate = now
            local character_ = localPlayer.Character
            character_ = character_ and character_:FindFirstChild("Head")
            local flag7 = localPlayer.CameraMode == Enum.CameraMode.LockFirstPerson
                or character_ and (ctx.currentCamera.CFrame.Position - character_.Position).Magnitude <= 1.25
                or false
            local icon = localPlayer:GetMouse().Icon
            local flag8 = type(icon) == "string"
                and string.find(string.lower(icon), "mouselockedcursor", 1, true) ~= nil
            flag7 = flag7 or flag8 or crosshair.userGameSettings.RotationType == Enum.RotationType.CameraRelative
            crosshair.root.Visible = crosshair.mode == "Always" or flag7

            if flag7 then
                Hub.Crosshair.HideCursor()
            else
                Hub.Crosshair.RestoreCursor()
            end

            crosshair.angle = (crosshair.angle + crosshair.speed * math.max(n2, deltaTime)) % 360
            crosshair.root.Rotation = crosshair.angle

            if crosshair.rgb then
                Hub.Crosshair.ApplyAppearance()
            end
        end)
    end

    Hub.Crosshair.SetEnabled = function(arg)
        Hub.Crosshair.enabled = arg and true or false
        Hub.Crosshair.Rebuild()
    end

    Hub.Crosshair.SetCustomIcon = function(arg)
        local crosshair = Hub.Crosshair
        local v9 =
            string.gsub(string.gsub(string.gsub(string.lower(tostring(arg or "")), "^%s+", ""), "%s+$", ""), "%s+", "-")
        if v9 == "" then
            return
        end

        if not string.match(v9, "^[a-z0-9%-]+$") then
            ctx.WindUI:Notify({
                Title = "Invalid Cursor Name",
                Content = "Use a Lucide icon name such as sparkles",
                Icon = "x",
                Duration = 2.5,
            })

            return
        end

        if crosshair.icons[v9] then
            crosshair.style = v9

            if crosshair.enabled then
                crosshair.Rebuild()
            end

            return
        end

        if crosshair.iconLoading then
            ctx.WindUI:Notify({
                Title = "Cursor Loading",
                Content = "Please wait for the current icon",
                Icon = "loader",
                Duration = 2,
            })

            return
        end

        crosshair.iconLoading = true

        task.spawn(function()
            local ok, result = pcall(function()
                if not crosshair.iconModule then
                    crosshair.iconModule = Hub.TouchButtons and Hub.TouchButtons.iconModule
                end

                if not crosshair.iconModule then
                    local wuiIcons = ctx.WindUI and ctx.WindUI.Creator and ctx.WindUI.Creator.Icons
                    if type(wuiIcons) == "table" and type(wuiIcons.Icon2) == "function" then
                        crosshair.iconModule = wuiIcons
                    end
                end

                if not crosshair.iconModule then
                    crosshair.iconModule = loadstring(
                        game:HttpGet("https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua")
                    )()
                end

                return crosshair.iconModule.Icon2(v9)
            end)

            crosshair.iconLoading = false

            if not ok or type(result) ~= "table" or type(result[1]) ~= "string" then
                ctx.WindUI:Notify({
                    Title = "Cursor Not Found",
                    Content = v9 .. " is not a valid Lucide icon",
                    Icon = "search-x",
                    Duration = 3,
                })

                return
            end

            local tbl7 = result[2] or {}
            crosshair.icons[v9] =
                { image = result[1], rectSize = tbl7.ImageRectSize, rectPosition = tbl7.ImageRectPosition }
            crosshair.style = v9

            if crosshair.enabled then
                crosshair.Rebuild()
            end

            ctx.WindUI:Notify({ Title = "Crosshair Updated", Content = v9, Icon = "check", Duration = 2 })
        end)
    end

    Hub.Spinbot.RestoreHumanoid = function()
        local spinbot = Hub.Spinbot

        if spinbot.humanoid and spinbot.humanoid.Parent and spinbot.originalAutoRotate ~= nil then
            spinbot.humanoid.AutoRotate = spinbot.originalAutoRotate
        end

        spinbot.humanoid = nil
        spinbot.originalAutoRotate = nil
    end

    Hub.Spinbot.SetEnabled = function(arg)
        local spinbot = Hub.Spinbot
        spinbot.enabled = arg and true or false

        if spinbot.connection then
            spinbot.connection:Disconnect()
            spinbot.connection = nil
        end

        Hub.Spinbot.RestoreHumanoid()
        if not spinbot.enabled then
            return
        end

        spinbot.connection = RunService.Heartbeat:Connect(function(deltaTime)
            if not spinbot.enabled then
                return
            end
            local character_ = localPlayer.Character
            local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
            character_ = character_ and character_:FindFirstChild("HumanoidRootPart")
            if not humanoid or not character_ or humanoid.Health <= 0 then
                return
            end

            if spinbot.humanoid ~= humanoid then
                Hub.Spinbot.RestoreHumanoid()
                spinbot.humanoid = humanoid
                spinbot.originalAutoRotate = humanoid.AutoRotate
                humanoid.AutoRotate = false
            elseif humanoid.AutoRotate then
                humanoid.AutoRotate = false
            end

            character_.CFrame = character_.CFrame * CFrame.Angles(0, math.rad(spinbot.speed * 1440 * deltaTime), 0)
        end)
    end

    Hub.HitboxExpander.RestorePart = function(arg)
        local hitboxExpander = Hub.HitboxExpander
        local v9 = hitboxExpander.originals[arg]
        if not v9 then
            return
        end
        local v10 = hitboxExpander.partConnections[arg]

        if v10 then
            if type(v10) == "table" then
                for _, v11 in pairs(v10) do
                    if v11 and v11.Connected then
                        v11:Disconnect()
                    end
                end
            elseif v10.Connected then
                v10:Disconnect()
            end

            hitboxExpander.partConnections[arg] = nil
        end

        hitboxExpander.originals[arg] = nil
        if not arg.Parent then
            return
        end

        pcall(function()
            arg.Size = v9.Size
            arg.CanCollide = v9.CanCollide
            arg.CanQuery = v9.CanQuery
            arg.CanTouch = v9.CanTouch
            arg.Massless = v9.Massless
            arg.Transparency = v9.Transparency
            arg.LocalTransparencyModifier = v9.LocalTransparencyModifier
            arg.Color = v9.Color
            arg.Material = v9.Material
        end)
    end

    Hub.HitboxExpander.ApplyCharacter = function(arg, arg2)
        local hitboxExpander = Hub.HitboxExpander
        if
            not hitboxExpander.enabled
            or not hitboxExpander.stabActive
            or arg == localPlayer
            or ctx.fn6(arg) and not ctx.isOwner
            or not arg2
        then
            return
        end
        local humanoidRootPart = arg2:FindFirstChild("HumanoidRootPart") or arg2:WaitForChild("HumanoidRootPart", 5)
        if
            not hitboxExpander.enabled
            or not hitboxExpander.stabActive
            or not humanoidRootPart
            or not humanoidRootPart:IsA("BasePart")
        then
            return
        end

        if not hitboxExpander.originals[humanoidRootPart] then
            hitboxExpander.originals[humanoidRootPart] = {
                Size = humanoidRootPart.Size,
                CanCollide = humanoidRootPart.CanCollide,
                CanQuery = humanoidRootPart.CanQuery,
                CanTouch = humanoidRootPart.CanTouch,
                Massless = humanoidRootPart.Massless,
                Transparency = humanoidRootPart.Transparency,
                LocalTransparencyModifier = humanoidRootPart.LocalTransparencyModifier,
                Color = humanoidRootPart.Color,
                Material = humanoidRootPart.Material,
            }
        end

        local n2 = math.clamp(tonumber(hitboxExpander.size) or 6, 2, 50)

        if not hitboxExpander.partConnections[humanoidRootPart] then
            hitboxExpander.partConnections[humanoidRootPart] = {
                Size = humanoidRootPart:GetPropertyChangedSignal("Size"):Connect(function()
                    if not hitboxExpander.enabled or not hitboxExpander.stabActive or not humanoidRootPart.Parent then
                        return
                    end
                    local n3 = math.clamp(tonumber(hitboxExpander.size) or 6, 2, 50)
                    if (humanoidRootPart.Size - Vector3.new(n3, n3, n3)).Magnitude <= 0.01 then
                        return
                    end
                    local v9 = hitboxExpander.originals[humanoidRootPart]

                    if v9 then
                        v9.Size = humanoidRootPart.Size
                    end

                    task.defer(Hub.HitboxExpander.ApplyCharacter, arg, arg2)
                end),
                CanCollide = humanoidRootPart:GetPropertyChangedSignal("CanCollide"):Connect(function()
                    if
                        hitboxExpander.enabled
                        and hitboxExpander.stabActive
                        and humanoidRootPart.Parent
                        and humanoidRootPart.CanCollide
                    then
                        task.defer(function()
                            if
                                hitboxExpander.enabled
                                and hitboxExpander.stabActive
                                and humanoidRootPart.Parent
                                and humanoidRootPart.CanCollide
                            then
                                humanoidRootPart.CanCollide = false
                            end
                        end)
                    end
                end),
                Massless = humanoidRootPart:GetPropertyChangedSignal("Massless"):Connect(function()
                    if
                        hitboxExpander.enabled
                        and hitboxExpander.stabActive
                        and humanoidRootPart.Parent
                        and not humanoidRootPart.Massless
                    then
                        task.defer(function()
                            if
                                hitboxExpander.enabled
                                and hitboxExpander.stabActive
                                and humanoidRootPart.Parent
                                and not humanoidRootPart.Massless
                            then
                                humanoidRootPart.Massless = true
                            end
                        end)
                    end
                end),
            }
        end

        pcall(function()
            humanoidRootPart.Size = Vector3.new(n2, n2, n2)
            humanoidRootPart.CanCollide = false
            humanoidRootPart.Massless = true
            humanoidRootPart.CanQuery = true
            humanoidRootPart.CanTouch = true
            humanoidRootPart.Transparency = hitboxExpander.visible and 0.55 or 0.99
            humanoidRootPart.LocalTransparencyModifier = hitboxExpander.visible and 0 or 1

            if hitboxExpander.visible then
                humanoidRootPart.Color = Color3.fromRGB(255, 70, 70)
                humanoidRootPart.Material = Enum.Material.Neon
            end
        end)
    end

    Hub.HitboxExpander.ApplyAll = function()
        if not Hub.HitboxExpander.enabled then
            return
        end

        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= localPlayer and player.Character then
                task.spawn(Hub.HitboxExpander.ApplyCharacter, player, player.Character)
            end
        end
    end

    Hub.HitboxExpander.RestoreAll = function()
        local tbl7 = {}

        for k in pairs(Hub.HitboxExpander.originals) do
            tbl7[#tbl7 + 1] = k
        end

        for _, v9 in ipairs(tbl7) do
            Hub.HitboxExpander.RestorePart(v9)
        end
    end

    Hub.HitboxExpander.TrackPlayer = function(arg)
        local hitboxExpander = Hub.HitboxExpander
        if arg == localPlayer or hitboxExpander.playerConnections[arg] then
            return
        end

        hitboxExpander.playerConnections[arg] = arg.CharacterAdded:Connect(function(character_)
            if hitboxExpander.enabled then
                task.spawn(Hub.HitboxExpander.ApplyCharacter, arg, character_)
            end
        end)

        if hitboxExpander.enabled and arg.Character then
            task.spawn(Hub.HitboxExpander.ApplyCharacter, arg, arg.Character)
        end
    end

    Hub.HitboxExpander.DisconnectKnifeTracking = function()
        local hitboxExpander = Hub.HitboxExpander

        if hitboxExpander.localCharacterConnection then
            hitboxExpander.localCharacterConnection:Disconnect()
            hitboxExpander.localCharacterConnection = nil
        end

        for k, localToolConnection in pairs(hitboxExpander.localToolConnections) do
            if localToolConnection and localToolConnection.Connected then
                localToolConnection:Disconnect()
            end

            hitboxExpander.localToolConnections[k] = nil
        end
    end

    Hub.HitboxExpander.EndActionWindow = function(arg)
        local hitboxExpander = Hub.HitboxExpander
        if arg and hitboxExpander.stabGeneration ~= arg then
            return false
        end
        hitboxExpander.stabGeneration = hitboxExpander.stabGeneration + 1
        hitboxExpander.stabActive = false
        Hub.HitboxExpander.RestoreAll()
        return true
    end

    Hub.HitboxExpander.BeginStabWindow = function()
        local hitboxExpander = Hub.HitboxExpander
        if not hitboxExpander.enabled then
            return nil
        end
        local character_ = localPlayer.Character
        character_ = character_ and character_:FindFirstChild("Knife")
        if not character_ or not character_:IsA("Tool") then
            return nil
        end
        hitboxExpander.stabGeneration = hitboxExpander.stabGeneration + 1
        local stabGeneration = hitboxExpander.stabGeneration
        hitboxExpander.stabActive = true
        Hub.HitboxExpander.ApplyAll()

        task.delay(0.55, function()
            Hub.HitboxExpander.EndActionWindow(stabGeneration)
        end)

        return stabGeneration
    end

    Hub.HitboxExpander.TrackKnife = function(arg)
        local hitboxExpander = Hub.HitboxExpander
        if
            not hitboxExpander.enabled
            or not arg
            or not arg:IsA("Tool")
            or arg.Name ~= "Knife"
            or hitboxExpander.localToolConnections[arg]
        then
            return
        end

        hitboxExpander.localToolConnections[arg] = arg.Activated:Connect(function()
            Hub.HitboxExpander.BeginStabWindow()
        end)
    end

    Hub.HitboxExpander.StartKnifeTracking = function()
        local hitboxExpander = Hub.HitboxExpander
        Hub.HitboxExpander.DisconnectKnifeTracking()
        local character_ = localPlayer.Character
        if not character_ then
            return
        end

        for _, child in ipairs(character_:GetChildren()) do
            Hub.HitboxExpander.TrackKnife(child)
        end

        hitboxExpander.localCharacterConnection = character_.ChildAdded:Connect(function(child)
            Hub.HitboxExpander.TrackKnife(child)
        end)
    end

    Hub.HitboxExpander.SetEnabled = function(arg)
        local hitboxExpander = Hub.HitboxExpander
        hitboxExpander.enabled = arg and true or false

        if hitboxExpander.enabled then
            Hub.HitboxExpander.StartKnifeTracking()

            if hitboxExpander.localPlayerConnection then
                hitboxExpander.localPlayerConnection:Disconnect()
            end

            hitboxExpander.localPlayerConnection = localPlayer.CharacterAdded:Connect(function()
                task.defer(Hub.HitboxExpander.StartKnifeTracking)
            end)
        else
            hitboxExpander.stabGeneration = hitboxExpander.stabGeneration + 1
            hitboxExpander.stabActive = false
            Hub.HitboxExpander.DisconnectKnifeTracking()

            if hitboxExpander.localPlayerConnection then
                hitboxExpander.localPlayerConnection:Disconnect()
                hitboxExpander.localPlayerConnection = nil
            end

            Hub.HitboxExpander.RestoreAll()
        end
    end

    Hub.HitboxExpander.Destroy = function()
        local hitboxExpander = Hub.HitboxExpander
        hitboxExpander.enabled = false
        hitboxExpander.stabGeneration = hitboxExpander.stabGeneration + 1
        hitboxExpander.stabActive = false
        Hub.HitboxExpander.DisconnectKnifeTracking()

        if hitboxExpander.localPlayerConnection then
            hitboxExpander.localPlayerConnection:Disconnect()
            hitboxExpander.localPlayerConnection = nil
        end

        Hub.HitboxExpander.RestoreAll()

        for k, playerConnection in pairs(hitboxExpander.playerConnections) do
            if playerConnection and playerConnection.Connected then
                playerConnection:Disconnect()
            end

            hitboxExpander.playerConnections[k] = nil
        end
    end

    for _, player in ipairs(Players:GetPlayers()) do
        Hub.HitboxExpander.TrackPlayer(player)
    end

    trackConn(Players.PlayerAdded:Connect(function(player)
        Hub.HitboxExpander.TrackPlayer(player)
    end))

    trackConn(Players.PlayerRemoving:Connect(function(player)
        local hitboxExpander = Hub.HitboxExpander
        local v9 = hitboxExpander.playerConnections[player]

        if v9 then
            v9:Disconnect()
            hitboxExpander.playerConnections[player] = nil
        end

        if player.Character then
            local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")

            if humanoidRootPart then
                Hub.HitboxExpander.RestorePart(humanoidRootPart)
            end
        end
    end))
end
