return function(ctx)
    local Hub = ctx.Hub
    local RunService = ctx.RunService
    local UserInputService = ctx.UserInputService
    local budgetYield = ctx.budgetYield
    local localPlayer = ctx.localPlayer
    do
        local function fn35()
            Hub.XRayScanGeneration = Hub.XRayScanGeneration + 1

            for k, v9 in pairs(Hub.XRayOriginal) do
                if k and k.Parent then
                    pcall(function()
                        k.LocalTransparencyModifier = v9
                    end)
                end

                Hub.XRayOriginal[k] = nil
            end

            Hub.XRayMap = nil
        end

        local function fn36()
            if not Hub.RoundState.active then
                return nil
            end
            local currentMapInstance = Hub.RoundState.currentMapInstance
            local lobby = workspace:FindFirstChild("Lobby")
            local flag7 = currentMapInstance
                and currentMapInstance.Parent
                and currentMapInstance:IsDescendantOf(workspace)
                and currentMapInstance ~= lobby

            if flag7 then
                flag7 = not (lobby and currentMapInstance:IsDescendantOf(lobby))
            end

            if flag7 then
                return currentMapInstance
            end
            local currentMapName = Hub.RoundState.currentMapName

            if type(currentMapName) == "string" and currentMapName ~= "" then
                local str = currentMapName:lower():gsub("[^%w]", "")

                for _, child in ipairs(workspace:GetChildren()) do
                    if
                        child ~= lobby
                        and (child:IsA("Model") or child:IsA("Folder"))
                        and child.Name:lower():gsub("[^%w]", "") == str
                    then
                        Hub.RoundState.currentMapInstance = child
                        return child
                    end
                end
            end

            for _, child in ipairs(workspace:GetChildren()) do
                if
                    child ~= lobby
                    and (child:IsA("Model") or child:IsA("Folder"))
                    and (child:FindFirstChild("CoinContainer", true) or child:FindFirstChild("Coin_Server", true))
                then
                    Hub.RoundState.currentMapInstance = child
                    Hub.RoundState.currentMapName = child.Name
                    return child
                end
            end

            return nil
        end

        local function fn37(arg)
            if
                not Hub.XRayEnabled
                or not Hub.XRayMap
                or not arg:IsA("BasePart")
                or arg.Name == "Coin_Server"
                or arg.Transparency >= 1
            then
                return
            end

            if Hub.XRayOriginal[arg] == nil then
                Hub.XRayOriginal[arg] = arg.LocalTransparencyModifier
            end

            arg.LocalTransparencyModifier =
                math.clamp((Hub.WorldFeatureConfig.xrayTransparency - arg.Transparency) / (1 - arg.Transparency), 0, 1)
        end

        local function fn38()
            if not Hub.XRayEnabled then
                return
            end
            local v9 = fn36()
            if not v9 then
                return
            end

            if Hub.XRayMap ~= v9 then
                fn35()
                if not Hub.XRayEnabled then
                    return
                end
                Hub.XRayMap = v9
            else
                Hub.XRayScanGeneration = Hub.XRayScanGeneration + 1
            end

            local xRayScanGeneration = Hub.XRayScanGeneration

            task.spawn(function()
                for i, descendant in ipairs(v9:GetDescendants()) do
                    if not Hub.XRayEnabled or Hub.XRayScanGeneration ~= xRayScanGeneration or Hub.XRayMap ~= v9 then
                        return
                    end
                    fn37(descendant)

                    if i % 300 == 0 then
                        RunService.Heartbeat:Wait()
                    end
                end
            end)
        end

        local function fn39()
            Hub.XRayEnabled = false

            if Hub.XRayConn then
                Hub.XRayConn:Disconnect()
                Hub.XRayConn = nil
            end

            if Hub.XRayRemoveConn then
                Hub.XRayRemoveConn:Disconnect()
                Hub.XRayRemoveConn = nil
            end

            if Hub.XRayRefreshConn then
                Hub.XRayRefreshConn:Disconnect()
                Hub.XRayRefreshConn = nil
            end

            fn35()
        end

        local function fn40(arg)
            Hub.XRayEnabled = arg and true or false
            if not Hub.XRayEnabled then
                fn39()
                return
            end
            fn38()

            if Hub.XRayConn then
                Hub.XRayConn:Disconnect()
            end

            Hub.XRayConn = workspace.DescendantAdded:Connect(function(descendant)
                if not Hub.XRayEnabled then
                    return
                end

                if Hub.XRayMap and descendant:IsDescendantOf(Hub.XRayMap) then
                    fn37(descendant)
                else
                    local flag7 = descendant.Parent == workspace
                    local isModel

                    if flag7 then
                        isModel = descendant:IsA("Model") or descendant:IsA("Folder")
                    else
                        isModel = flag7
                    end

                    if isModel then
                        task.delay(0.25, function()
                            if not Hub.XRayEnabled then
                                return
                            end
                            local v9 = fn36()

                            if v9 and v9 ~= Hub.XRayMap then
                                fn38()
                            end
                        end)
                    end
                end
            end)

            if Hub.XRayRemoveConn then
                Hub.XRayRemoveConn:Disconnect()
            end

            Hub.XRayRemoveConn = workspace.ChildRemoved:Connect(function(child)
                if Hub.XRayEnabled and child == Hub.XRayMap then
                    fn35()
                end
            end)

            if Hub.XRayRefreshConn then
                Hub.XRayRefreshConn:Disconnect()
            end

            local n2 = 0

            Hub.XRayRefreshConn = RunService.Heartbeat:Connect(function(deltaTime)
                if not Hub.XRayEnabled then
                    return
                end
                n2 += deltaTime
                if n2 < 0.5 then
                    return
                end
                n2 = 0
                local v9 = fn36()

                if v9 ~= Hub.XRayMap then
                    if v9 then
                        fn38()
                    elseif Hub.XRayMap then
                        fn35()
                    end
                end
            end)
        end

        Hub.TouchButtons.SetControlValue = function(arg, arg2)
            if not arg then
                return false
            end

            for _, v9 in ipairs({ "Set", "SetValue", "SetState" }) do
                local v10 = arg[v9]
                if type(v10) ~= "function" then
                    continue
                end

                if pcall(v10, arg, arg2) then
                    return true
                end
            end

            return false
        end

        Hub.TouchButtons.ApplyLucideIcon = function(arg, arg2)
            if not arg or not arg:IsA("ImageLabel") then
                return
            end
            local v9 = Hub.TouchButtons.RemoteIcons[arg2]
            local v10 = v9 and Hub.TouchButtons.remoteIconCache[v9]

            if v10 then
                arg.Image = v10
                arg.ImageRectSize = Vector2.zero
                arg.ImageRectOffset = Vector2.zero
                return
            end

            local str = Hub.TouchButtons.Icons[arg2] or "circle"
            local v11 = Hub.TouchButtons.iconCache[str]

            if not v11 then
                local v12 = Hub.TouchButtons.iconFallback[str]
                local flag7 = v12 ~= nil
                arg.Image = v12 or Hub.TouchButtons.iconFallback.default
                arg.ImageRectSize = Vector2.zero
                arg.ImageRectOffset = Vector2.zero

                if not flag7 then
                    Hub.TouchButtons.LoadLucideIcons()
                end
            else
                arg.Image = v11.image
                arg.ImageRectSize = v11.rectSize or Vector2.zero
                arg.ImageRectOffset = v11.rectPosition or Vector2.zero
            end

            if v9 and not Hub.TouchButtons.remoteIconFailed[v9] then
                Hub.TouchButtons.LoadRemoteIcon(v9)
            end
        end

        Hub.TouchButtons.LoadRemoteIcon = function(arg)
            if
                type(arg) ~= "string"
                or not arg:match("^[%w_%-]+%.png$")
                or Hub.TouchButtons.remoteIconCache[arg]
                or Hub.TouchButtons.remoteIconLoading[arg]
                or Hub.TouchButtons.remoteIconFailed[arg]
            then
                return
            end
            local flag7 = type(getcustomasset) == "function" and getcustomasset or nil
            if
                type(flag7) ~= "function"
                or type(writefile) ~= "function"
                or type(isfile) ~= "function"
                or type(makefolder) ~= "function"
                or type(isfolder) ~= "function"
            then
                Hub.TouchButtons.remoteIconFailed[arg] = true
                return
            end
            Hub.TouchButtons.remoteIconLoading[arg] = true

            task.spawn(function()
                local ok, image = pcall(function()
                    for _, v9 in ipairs({ "FoxnameMM2", "FoxnameMM2/icons_v1" }) do
                        if not isfolder(v9) then
                            makefolder(v9)
                        end
                    end

                    local function fn41(arg2)
                        return type(arg2) == "string" and #arg2 >= 8 and arg2:sub(1, 8) == "\137PNG\r\n\26\n"
                    end

                    local str = "FoxnameMM2/icons_v1/" .. arg
                    local ok = isfile(str)

                    if ok and type(readfile) == "function" then
                        local result
                        ok, result = pcall(readfile, str)
                        ok = ok and fn41(result)
                    end

                    if not ok then
                        local ok2, result = pcall(
                            game.HttpGet,
                            game,
                            "https://raw.githubusercontent.com/FoxnameTeam/OSS/main/Murder-Mystery-2/icons/" .. arg
                        )

                        if ok2 and fn41(result) then
                            writefile(str, result)
                            ok = true
                        end
                    end

                    if not ok then
                        error("PNG icon download failed")
                    end

                    return flag7(str)
                end)

                if ok and type(image) == "string" and image ~= "" then
                    local flag8 = false
                    local imageLabel = Instance.new("ImageLabel")
                    imageLabel.Name = "FoxnameRemoteIconPreload"
                    imageLabel.Size = UDim2.fromOffset(1, 1)
                    imageLabel.Position = UDim2.fromOffset(-100, -100)
                    imageLabel.BackgroundTransparency = 1
                    imageLabel.ImageTransparency = 1
                    imageLabel.Image = image
                    local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")

                    if type(gethui) == "function" then
                        pcall(function()
                            playerGui = gethui() or playerGui
                        end)
                    end

                    if not playerGui then
                        return
                    end

                    local okParent = pcall(function()
                        imageLabel.Parent = playerGui
                    end)
                    if not okParent then
                        return
                    end
                    local ContentProvider = game:GetService("ContentProvider")

                    flag8 = pcall(function()
                        ContentProvider:PreloadAsync({ imageLabel }, function(arg2, arg3)
                            if arg3 == Enum.AssetFetchStatus.Success then
                                flag8 = true
                            end
                        end)
                    end) and (flag8 or imageLabel.IsLoaded)

                    imageLabel:Destroy()

                    if not flag8 then
                        image = "PNG custom asset is unsupported by this executor"
                        ok = false
                    end
                end

                Hub.TouchButtons.remoteIconLoading[arg] = nil

                if ok and type(image) == "string" and image ~= "" then
                    Hub.TouchButtons.remoteIconCache[arg] = image
                    Hub.TouchButtons.RefreshLucideIcons()
                else
                    Hub.TouchButtons.remoteIconFailed[arg] = true
                    Hub.TouchButtons.RefreshLucideIcons()
                end
            end)
        end

        Hub.TouchButtons.RefreshLucideIcons = function()
            Hub.TouchButtons.ForEachStyledButton(function(arg, arg2)
                if not arg2 or not arg2.Parent then
                    return
                end
                local buttonTitle = arg2:FindFirstChild("ButtonTitle")
                Hub.TouchButtons.ApplyLucideIcon(
                    arg2:FindFirstChild("ButtonIcon"),
                    buttonTitle and buttonTitle.Text or ""
                )
            end)
        end

        Hub.TouchButtons.GenerateLucideIconCache = function()
            local iconModule = Hub.TouchButtons.iconModule
            if not iconModule or type(iconModule.Icon2) ~= "function" then
                return
            end
            local tbl7 = {}
            local tbl8 = {}

            for _, icon in pairs(Hub.TouchButtons.Icons) do
                if not tbl7[icon] then
                    tbl7[icon] = true
                    table.insert(tbl8, icon)
                end
            end

            if not tbl7.circle then
                table.insert(tbl8, "circle")
            end

            for _, v9 in ipairs(tbl8) do
                budgetYield()
                local ok, result = pcall(iconModule.Icon2, v9)

                if ok and type(result) == "table" and type(result[1]) == "string" then
                    local tbl9 = result[2] or {}
                    Hub.TouchButtons.iconCache[v9] =
                        { image = result[1], rectSize = tbl9.ImageRectSize, rectPosition = tbl9.ImageRectPosition }
                end
            end
        end

        Hub.TouchButtons.LoadLucideIcons = function()
            if Hub.TouchButtons.iconModule or Hub.TouchButtons.iconLoading then
                return
            end
            local iconModule = Hub.Crosshair and Hub.Crosshair.iconModule
            if not (iconModule and type(iconModule.Icon2) == "function") then
                local wuiIcons = ctx.WindUI and ctx.WindUI.Creator and ctx.WindUI.Creator.Icons
                if type(wuiIcons) == "table" and type(wuiIcons.Icon2) == "function" then
                    iconModule = wuiIcons
                end
            end

            if iconModule and type(iconModule.Icon2) == "function" then
                Hub.TouchButtons.iconModule = iconModule
                Hub.TouchButtons.iconLoading = true
                task.spawn(function()
                    Hub.TouchButtons.GenerateLucideIconCache()
                    Hub.TouchButtons.iconLoading = false
                    Hub.TouchButtons.RefreshLucideIcons()
                end)
                return
            end

            Hub.TouchButtons.iconLoading = true

            task.spawn(function()
                local ok, iconModule2 = pcall(function()
                    return loadstring(
                        game:HttpGet("https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua")
                    )()
                end)

                if ok and type(iconModule2) == "table" and type(iconModule2.Icon2) == "function" then
                    Hub.TouchButtons.iconModule = iconModule2

                    if Hub.Crosshair and not Hub.Crosshair.iconModule then
                        Hub.Crosshair.iconModule = iconModule2
                    end

                    Hub.TouchButtons.GenerateLucideIconCache()
                end

                Hub.TouchButtons.iconLoading = false

                if Hub.TouchButtons.iconModule then
                    Hub.TouchButtons.RefreshLucideIcons()
                end
            end)
        end

        for _, remoteIcon in pairs(Hub.TouchButtons.RemoteIcons) do
            Hub.TouchButtons.LoadRemoteIcon(remoteIcon)
        end

        task.spawn(function()
            local tbl7 = {}

            for k, v9 in pairs(Hub.TouchButtons.iconFallback) do
                if k ~= "default" then
                    local imageLabel = Instance.new("ImageLabel")
                    imageLabel.Image = v9
                    table.insert(tbl7, imageLabel)
                end
            end

            local ok, result = pcall(game.GetService, game, "ContentProvider")

            if ok and result then
                pcall(result.PreloadAsync, result, tbl7)
            end

            for _, v9 in ipairs(tbl7) do
                v9:Destroy()
            end

            Hub.TouchButtons.RefreshLucideIcons()
        end)

        Hub.TouchButtons.UpdateDisplay = function(arg, text, arg2)
            local button = arg.button

            if button and button.Parent then
                button.Text = ""
                local buttonTitle = button:FindFirstChild("ButtonTitle")
                local buttonIcon = button:FindFirstChild("ButtonIcon")
                local statusDot = button:FindFirstChild("StatusDot")

                if buttonTitle then
                    buttonTitle.Text = text
                end

                if buttonIcon then
                    Hub.TouchButtons.ApplyLucideIcon(buttonIcon, text)
                end

                if statusDot then
                    statusDot.Visible = false
                    statusDot.BackgroundColor3 = arg2 and Color3.fromRGB(72, 235, 145) or Color3.fromRGB(105, 101, 115)
                end
            end
        end

        Hub.TouchButtons.UpdateText = function(arg, arg2, arg3)
            Hub.TouchButtons.UpdateDisplay(arg, arg2, arg3, false)
        end

        Hub.TouchButtons.UpdateHoldHint = function(arg, arg2)
            local button = arg2 or arg.button
            button = button and button:FindFirstChild("HoldHint")
            if not button then
                return
            end
            button.Text = ""
            button.Visible = false
        end

        Hub.TouchButtons.BindHoldDrag = function(arg, arg2, arg3)
            Hub.TouchButtons.Disconnect(arg)
            arg3 = arg3 or "position"
            arg.suppressNextActivation = false

            arg.beginConn = arg2.InputBegan:Connect(function(input)
                local userInputType = input.UserInputType
                if userInputType ~= Enum.UserInputType.MouseButton1 and userInputType ~= Enum.UserInputType.Touch then
                    return
                end
                arg.dragging = arg.draggable == true
                arg.input = input
                arg.start = input.Position
                arg.startPos = arg2.Position

                if arg.endConn then
                    arg.endConn:Disconnect()
                end

                arg.endConn = input.Changed:Connect(function()
                    if input.UserInputState ~= Enum.UserInputState.End then
                        return
                    end
                    arg.dragging = false
                    arg[arg3] = arg2.Position

                    if arg.endConn then
                        arg.endConn:Disconnect()
                        arg.endConn = nil
                    end

                    task.delay(0.15, function()
                        arg.suppressNextActivation = false
                    end)
                end)
            end)

            arg.inputConn = arg2.InputChanged:Connect(function(input)
                local userInputType = input.UserInputType

                if userInputType == Enum.UserInputType.MouseMovement or userInputType == Enum.UserInputType.Touch then
                    arg.input = input
                end
            end)

            arg.globalConn = UserInputService.InputChanged:Connect(function(input)
                if not arg.dragging or input ~= arg.input then
                    return
                end

                if not arg.start or not arg.startPos then
                    return
                end
                local n2 = input.Position - arg.start

                if n2.Magnitude > 6 then
                    arg.suppressNextActivation = true
                end

                arg2.Position = UDim2.new(
                    arg.startPos.X.Scale,
                    arg.startPos.X.Offset + n2.X,
                    arg.startPos.Y.Scale,
                    arg.startPos.Y.Offset + n2.Y
                )
                arg[arg3] = arg2.Position
            end)

            Hub.TouchButtons.UpdateHoldHint(arg, arg2)
        end

        Hub.TouchButtons.ShouldSuppressActivation = function(arg)
            if not arg.suppressNextActivation then
                return false
            end
            arg.suppressNextActivation = false
            return true
        end

        Hub.TouchButtons.DecorateActionButton = function(parent, arg, text)
            if not parent then
                return
            end
            local buttonTitle = parent:FindFirstChild("ButtonTitle") or Instance.new("TextLabel")
            buttonTitle.Name = "ButtonTitle"
            buttonTitle.BackgroundTransparency = 1
            buttonTitle.Font = Enum.Font.GothamBold
            buttonTitle.Text = text
            buttonTitle.TextXAlignment = Enum.TextXAlignment.Center
            buttonTitle.TextYAlignment = Enum.TextYAlignment.Center
            buttonTitle.ZIndex = parent.ZIndex + 1
            buttonTitle.Parent = parent
            local titleDivider = parent:FindFirstChild("TitleDivider") or Instance.new("Frame")
            titleDivider.Name = "TitleDivider"
            titleDivider.BorderSizePixel = 0
            titleDivider.ZIndex = parent.ZIndex + 1
            titleDivider.Parent = parent
            local buttonIcon = parent:FindFirstChild("ButtonIcon")
            local v9

            if buttonIcon and not buttonIcon:IsA("ImageLabel") then
                buttonIcon:Destroy()
                v9 = nil
            else
                v9 = buttonIcon
            end

            local imageLabel = v9 or Instance.new("ImageLabel")
            imageLabel.Name = "ButtonIcon"
            imageLabel.BackgroundTransparency = 1
            imageLabel.ScaleType = Enum.ScaleType.Fit
            imageLabel.ZIndex = parent.ZIndex + 1
            imageLabel.Parent = parent
            Hub.TouchButtons.ApplyLucideIcon(imageLabel, text)
            local holdHint = parent:FindFirstChild("HoldHint") or Instance.new("TextLabel")
            holdHint.Name = "HoldHint"
            holdHint.BackgroundTransparency = 1
            holdHint.Font = Enum.Font.GothamMedium
            holdHint.TextXAlignment = Enum.TextXAlignment.Center
            holdHint.TextYAlignment = Enum.TextYAlignment.Center
            holdHint.TextTruncate = Enum.TextTruncate.None
            holdHint.TextWrapped = true
            holdHint.ZIndex = parent.ZIndex + 1
            holdHint.Parent = parent
            parent.Text = ""
            Hub.TouchButtons.ApplySize(parent, arg.size, arg.shape)
            Hub.TouchButtons.ApplyAppearance(parent, arg)
            Hub.TouchButtons.UpdateHoldHint(arg, parent)
        end

        Hub.TouchButtons.SetXRayEnabled = function(arg, arg2)
            local flag7 = arg and true or false

            if Hub.XRayEnabled ~= flag7 then
                fn40(flag7)
            end

            Hub.TouchButtons.UpdateText(Hub.XRayButtonState, "XRay", flag7)

            if arg2 then
                Hub.TouchButtons.SetControlValue(Hub.TouchButtons.XRayToggleControl, flag7)
            end

            if Hub.TouchButtons.RefreshQuickMenu then
                Hub.TouchButtons.RefreshQuickMenu()
            end
        end
    end
end
