return function(ctx)
    local HttpService = ctx.HttpService
    local Hub = ctx.Hub
    local RunService = ctx.RunService
    local UserInputService = ctx.UserInputService
    local localPlayer = ctx.localPlayer
    Hub.CoinFarm.FindOwnedCoinAmountLabels = function()
        local function fn12(arg)
            if not arg then
                return nil
            end
            local title = arg:FindFirstChild("Title")
            local container = title and title:FindFirstChild("Container")
            container = container and container:FindFirstChild("Coins") or title and title:FindFirstChild("Coins")
            container = container and container:FindFirstChild("Container")
            local amount = container and container:FindFirstChild("Amount")
            if amount and amount:IsA("TextLabel") and amount.Visible then
                return amount
            end
            amount = amount and amount:FindFirstChild("Amount")
            if amount and amount:IsA("TextLabel") and amount.Visible then
                return amount
            end
            return nil
        end

        local function fn13(arg)
            arg = arg and arg:FindFirstChild("CrossPlatform")
            arg = arg and arg:FindFirstChild("Shop")
            if not arg then
                return nil
            end
            local small = arg:FindFirstChild("Small")
            return fn12(small and small:FindFirstChild("Container")), (fn12(arg:FindFirstChild("Medium")))
        end

        local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
        local CoreGui = nil

        pcall(function()
            CoreGui = game:GetService("CoreGui")
        end)

        local v8, v9 = fn13(playerGui)
        if v8 or v9 then
            return v8, v9
        end
        return fn13(CoreGui)
    end

    Hub.CoinFarm.ParseOwnedCoinText = function(arg)
        if not arg or not arg.Parent or not arg:IsA("TextLabel") or not arg.Visible then
            return nil
        end
        local match = tostring(arg.Text or ""):match("%d[%d%.,]*")
        if not match then
            return nil
        end
        local v8 = tonumber
        local str = match:gsub("[^%d]", "")
        local v9 = v8(str)
        return v9 and math.max(0, math.floor(v9)) or nil
    end

    Hub.CoinFarm.FindOwnedCoinAmountLabel = function(arg)
        local v8, flag7 = Hub.CoinFarm.FindOwnedCoinAmountLabels()
        local v9 = Hub.CoinFarm.ParseOwnedCoinText(v8)
        local v10 = Hub.CoinFarm.ParseOwnedCoinText(flag7)
        if v9 == 43000 and v10 ~= nil and v10 ~= 43000 then
            return flag7
        end

        if v10 == 43000 and v9 ~= nil and v9 ~= 43000 then
            return v8
        end
        flag7 = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and (v8 or flag7) or flag7 or v8

        if v9 == 43000 and v10 == 43000 then
            local num = type(arg) == "table" and tonumber(arg.Coins) or nil
            if num and math.floor(num) ~= 43000 then
                return nil
            end
        end

        return flag7
    end

    Hub.CoinFarm.GetOwnedCoinCount = function(arg)
        local ownedCoinAmountLabel = Hub.CoinFarm.ownedCoinAmountLabel

        if
            not ownedCoinAmountLabel
            or not ownedCoinAmountLabel.Parent
            or not ownedCoinAmountLabel:IsA("TextLabel")
            or not ownedCoinAmountLabel.Visible
        then
            ownedCoinAmountLabel = Hub.CoinFarm.FindOwnedCoinAmountLabel(arg)
            Hub.CoinFarm.ownedCoinAmountLabel = ownedCoinAmountLabel
        end

        if ownedCoinAmountLabel then
            local v8 = Hub.CoinFarm.ParseOwnedCoinText(ownedCoinAmountLabel)

            if v8 == 43000 then
                local v9 = Hub.CoinFarm.FindOwnedCoinAmountLabel(arg)
                Hub.CoinFarm.ownedCoinAmountLabel = v9
                v8 = Hub.CoinFarm.ParseOwnedCoinText(v9)
            end

            if v8 then
                return math.max(0, math.floor(v8))
            end
            Hub.CoinFarm.ownedCoinAmountLabel = nil
        end

        local num = type(arg) == "table" and tonumber(arg.Coins) or nil
        return num and math.max(0, math.floor(num)) or 0
    end

    Hub.CoinFarm.RefreshBlackScreen = function(text)
        local blackScreenLabels = Hub.CoinFarm.blackScreenLabels
        local blackScreenGui = Hub.CoinFarm.blackScreenGui
        if
            not Hub.CoinFarm.blackScreenEnabled
            or not blackScreenGui
            or not blackScreenGui.Parent
            or type(blackScreenLabels) ~= "table"
            or not blackScreenLabels.status
        then
            return
        end

        if text ~= "Innocent" and text ~= "Sheriff" and text ~= "Murderer" and text ~= "Zombie" and text ~= "Hero" then
            text = type(Hub.CoinFarm.GetCachedRole) == "function" and Hub.CoinFarm.GetCachedRole(localPlayer) or nil
        end

        if text ~= "Innocent" and text ~= "Sheriff" and text ~= "Murderer" and text ~= "Zombie" and text ~= "Hero" then
            text = "Unknown"
        end

        local n2 = tonumber(Hub.CoinFarm.bagCurrentValue)
            or tonumber(Hub.CoinFarm.lastBagCount)
            or tonumber(Hub.CoinFarm.GetBagCount())
            or 0
        local n3 = tonumber(Hub.CoinFarm.bagMaximum) or 0
        local n4 = math.max(0, math.floor(n2))
        local n5 = math.max(0, math.floor(n3))
        local n6 = tonumber(Hub.CoinFarm.sessionStartedAt) or 0
        local n7 = n6 > 0 and math.max(0, os.clock() - n6) or 0
        local n8 = math.floor(n7 / 60)
        local n9 = math.floor(n7 % 60)
        local v8, v9 = Hub.AutoPrestige.GetData()
        local n10 = (type(v8) == "table" and tonumber(v8.NewXP)) or tonumber(localPlayer:GetAttribute("XP")) or 0
        local v10 = Hub.CoinFarm.GetOwnedCoinCount(v8)
        local n11 = math.max(
            tonumber(localPlayer:GetAttribute("Prestige")) or 0,
            type(v8) == "table" and tonumber(v8.Prestige) or 0
        )
        local n12 = nil

        if type(v9) == "table" and type(v9.GetLevel) == "function" then
            local ok, result = pcall(v9.GetLevel, n10)

            if ok then
                local numericResult = tonumber(result)
                if numericResult then
                    n12 = math.max(1, math.floor(numericResult))
                end
            end
        end

        n12 = n12 or Hub.AutoPrestige.GetLevelFromXP(n10)

        local num = tonumber(Hub.AutoPrestige.blackScreenPrestige)

        if num and n11 > num then
            Hub.AutoPrestige.blackScreenPrestigeResetPending = true
        end

        if Hub.AutoPrestige.blackScreenPrestigeResetPending and n12 >= 100 then
            n12 = 1
        elseif n12 < 100 then
            Hub.AutoPrestige.blackScreenPrestigeResetPending = false
        end

        Hub.AutoPrestige.blackScreenPrestige = math.max(num or 0, n11)

        local function fn12(arg)
            return tostring(math.max(0, math.floor(tonumber(arg) or 0)))
                :reverse()
                :gsub("(%d%d%d)", "%1,")
                :reverse()
                :gsub("^,", "")
        end

        local text2 = tostring(Hub.CoinFarm.phase)
        local text3 = n5 > 0 and tostring(n4) .. " / " .. tostring(n5) or tostring(n4)
        local text4 = fn12(Hub.CoinFarm.totalEarnedXP) .. " XP"
        local v11 = fn12(Hub.CoinFarm.totalCollected)
        local v12 = fn12(v10)
        local text5 = string.format("%02d:%02d", n8, n9)
        local n13 = n5 > 0 and math.clamp(n4 / n5, 0, 1) or 0

        if blackScreenLabels.status.Text ~= text2 then
            blackScreenLabels.status.Text = text2
        end

        if blackScreenLabels.role.Text ~= text then
            blackScreenLabels.role.Text = text
        end

        if blackScreenLabels.bag.Text ~= text3 then
            blackScreenLabels.bag.Text = text3
        end

        if blackScreenLabels.level.Text ~= tostring(n12) then
            blackScreenLabels.level.Text = tostring(n12)
        end

        if blackScreenLabels.prestige.Text ~= tostring(n11) then
            blackScreenLabels.prestige.Text = tostring(n11)
        end

        if blackScreenLabels.earnedXP.Text ~= text4 then
            blackScreenLabels.earnedXP.Text = text4
        end

        if blackScreenLabels.collectedCoins.Text ~= v11 then
            blackScreenLabels.collectedCoins.Text = v11
        end

        if blackScreenLabels.totalCoins.Text ~= v12 then
            blackScreenLabels.totalCoins.Text = v12
        end

        if blackScreenLabels.session.Text ~= text5 then
            blackScreenLabels.session.Text = text5
        end

        if math.abs(blackScreenLabels.progress.Size.X.Scale - n13) > 0.001 then
            blackScreenLabels.progress.Size = UDim2.fromScale(n13, 1)
        end
    end

    Hub.CoinFarm.SetBlackScreen = function(arg, arg2)
        local blackScreenEnabled = arg and true or false
        Hub.CoinFarm.blackScreenEnabled = blackScreenEnabled
        local coinFarm = Hub.CoinFarm
        coinFarm.blackScreenUpdateGeneration = coinFarm.blackScreenUpdateGeneration + 1
        local blackScreenUpdateGeneration = Hub.CoinFarm.blackScreenUpdateGeneration
        local blackScreenGui = Hub.CoinFarm.blackScreenGui

        if not blackScreenEnabled then
            if blackScreenGui and blackScreenGui.Parent then
                blackScreenGui:Destroy()
            end
            Hub.CoinFarm.blackScreenGui = nil
            table.clear(Hub.CoinFarm.blackScreenLabels)
            return true
        end

        if blackScreenGui and blackScreenGui.Parent then
            Hub.CoinFarm.RefreshBlackScreen()
            return true
        end

        Hub.CoinFarm.blackScreenGui = nil
        table.clear(Hub.CoinFarm.blackScreenLabels)

        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = "FoxnameCoinFarmBlackScreen_" .. ctx.sessionId
        screenGui.IgnoreGuiInset = true
        screenGui.ResetOnSpawn = false
        screenGui.DisplayOrder = 2147483647
        screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        local textButton = Instance.new("TextButton")
        textButton.Name = "Cover"
        textButton.Size = UDim2.fromScale(1, 1)
        textButton.BackgroundColor3 = Color3.new(0, 0, 0)
        textButton.BackgroundTransparency = 0
        textButton.BorderSizePixel = 0
        textButton.AutoButtonColor = false
        textButton.Text = ""
        textButton.ZIndex = 1000000
        textButton.Parent = screenGui
        local frame = Instance.new("Frame")
        frame.Name = "FarmCard"
        frame.AnchorPoint = Vector2.new(0.5, 0.5)
        frame.Position = UDim2.fromScale(0.5, 0.5)
        frame.Size = UDim2.new(0.88, 0, 0, 518)
        frame.BackgroundColor3 = Color3.fromRGB(10, 10, 13)
        frame.BorderSizePixel = 0
        frame.ClipsDescendants = true
        frame.ZIndex = textButton.ZIndex + 1
        frame.Parent = textButton
        local uiSizeConstraint = Instance.new("UISizeConstraint")
        uiSizeConstraint.MinSize = Vector2.new(290, 518)
        uiSizeConstraint.MaxSize = Vector2.new(430, 518)
        uiSizeConstraint.Parent = frame
        local uiScale = Instance.new("UIScale")
        uiScale.Parent = frame
        local connection = nil

        local function fn12()
            local currentCamera2 = workspace.CurrentCamera
            currentCamera2 = currentCamera2 and currentCamera2.ViewportSize
            if not currentCamera2 or currentCamera2.X <= 0 or currentCamera2.Y <= 0 then
                uiScale.Scale = 1
                return
            end
            local n2 = (currentCamera2.Y - 24) / 518
            uiScale.Scale = math.clamp(
                math.min((currentCamera2.X - 24) / math.clamp(currentCamera2.X * 0.88, 290, 430), n2),
                0.55,
                1
            )
        end

        fn12()

        if workspace.CurrentCamera then
            connection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fn12)
        end

        screenGui.Destroying:Once(function()
            if connection then
                connection:Disconnect()
                connection = nil
            end
        end)

        local uiCorner = Instance.new("UICorner")
        uiCorner.CornerRadius = UDim.new(0, 20)
        uiCorner.Parent = frame
        local uiStroke = Instance.new("UIStroke")
        uiStroke.Color = Color3.fromRGB(80, 28, 42)
        uiStroke.Transparency = 0.25
        uiStroke.Thickness = 1
        uiStroke.Parent = frame
        local frame2 = Instance.new("Frame")
        frame2.Name = "AccentClip"
        frame2.Position = UDim2.fromOffset(0, 0)
        frame2.Size = UDim2.new(1, 0, 0, 20)
        frame2.BackgroundTransparency = 1
        frame2.BorderSizePixel = 0
        frame2.ClipsDescendants = true
        frame2.ZIndex = frame.ZIndex + 1
        frame2.Parent = frame
        local frame3 = Instance.new("Frame")
        frame3.Name = "Accent"
        frame3.Position = UDim2.fromOffset(0, 0)
        frame3.Size = UDim2.new(1, 0, 0, 518)
        frame3.BackgroundTransparency = 1
        frame3.BorderSizePixel = 0
        frame3.ZIndex = frame2.ZIndex
        frame3.Parent = frame2
        local uiCorner2 = Instance.new("UICorner")
        uiCorner2.CornerRadius = UDim.new(0, 20)
        uiCorner2.Parent = frame3
        local uiStroke2 = Instance.new("UIStroke")
        uiStroke2.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        uiStroke2.Color = Color3.new(1, 1, 1)
        uiStroke2.Thickness = 3
        uiStroke2.Transparency = 0
        uiStroke2.Parent = frame3
        local uiGradient = Instance.new("UIGradient")
        local colorSequence = ColorSequence.new
        local tbl7 = {}
        local v8 = ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 35, 74))
        local v9 = ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 90, 135))
        local new = ColorSequenceKeypoint.new
        local color = Color3.fromRGB
        tbl7[1] = v8
        tbl7[2] = v9

        do
            local values = table.pack(new(1, color(255, 35, 74)))
            table.move(values, 1, values.n, 3, tbl7)
        end

        uiGradient.Color = colorSequence(tbl7)
        uiGradient.Parent = uiStroke2
        local imageLabel = Instance.new("ImageLabel")
        imageLabel.Name = "Icon"
        imageLabel.Position = UDim2.fromOffset(24, 25)
        imageLabel.Size = UDim2.fromOffset(42, 42)
        imageLabel.BackgroundColor3 = Color3.fromRGB(32, 10, 17)
        imageLabel.BorderSizePixel = 0
        imageLabel.Image = "rbxassetid://133245078123989"
        imageLabel.ScaleType = Enum.ScaleType.Fit
        imageLabel.ZIndex = frame.ZIndex + 1
        imageLabel.Parent = frame
        local uiCorner3 = Instance.new("UICorner")
        uiCorner3.CornerRadius = UDim.new(0, 12)
        uiCorner3.Parent = imageLabel

        local function createTextLabel(name, text, position, size, textSize, textColor3, font, textXAlignment)
            local textLabel = Instance.new("TextLabel")
            textLabel.Name = name
            textLabel.Position = position
            textLabel.Size = size
            textLabel.BackgroundTransparency = 1
            textLabel.Text = text
            textLabel.TextColor3 = textColor3
            textLabel.TextSize = textSize
            textLabel.Font = font
            textLabel.TextXAlignment = textXAlignment or Enum.TextXAlignment.Left
            textLabel.TextYAlignment = Enum.TextYAlignment.Center
            textLabel.ZIndex = frame.ZIndex + 1
            textLabel.Parent = frame
            return textLabel
        end

        local gothamBold = Enum.Font.GothamBold
        createTextLabel(
            "Title",
            "FOXNAME",
            UDim2.fromOffset(78, 24),
            UDim2.new(1, -102, 0, 24),
            20,
            Color3.fromRGB(255, 244, 247),
            gothamBold
        )
        local gothamBold2 = Enum.Font.GothamBold
        createTextLabel(
            "Subtitle",
            "AFK FARMING MODE",
            UDim2.fromOffset(78, 48),
            UDim2.new(1, -190, 0, 18),
            11,
            Color3.fromRGB(255, 83, 122),
            gothamBold2
        )
        local gothamBold3 = Enum.Font.GothamBold
        local right = Enum.TextXAlignment.Right
        local Session = createTextLabel(
            "Session",
            "00:00",
            UDim2.new(1, -98, 0, 48),
            UDim2.fromOffset(74, 18),
            11,
            Color3.fromRGB(166, 166, 178),
            gothamBold3,
            right
        )
        local frame4 = Instance.new("Frame")
        frame4.Position = UDim2.fromOffset(24, 82)
        frame4.Size = UDim2.new(1, -48, 0, 48)
        frame4.BackgroundColor3 = Color3.fromRGB(18, 18, 23)
        frame4.BorderSizePixel = 0
        frame4.ZIndex = frame.ZIndex + 1
        frame4.Parent = frame
        local uiCorner4 = Instance.new("UICorner")
        uiCorner4.CornerRadius = UDim.new(0, 12)
        uiCorner4.Parent = frame4
        local frame5 = Instance.new("Frame")
        frame5.AnchorPoint = Vector2.new(0, 0.5)
        frame5.Position = UDim2.new(0, 14, 0.5, 0)
        frame5.Size = UDim2.fromOffset(8, 8)
        frame5.BackgroundColor3 = Color3.fromRGB(62, 224, 138)
        frame5.BorderSizePixel = 0
        frame5.ZIndex = frame4.ZIndex + 1
        frame5.Parent = frame4
        local uiCorner5 = Instance.new("UICorner")
        uiCorner5.CornerRadius = UDim.new(1, 0)
        uiCorner5.Parent = frame5
        local textLabel = Instance.new("TextLabel")
        textLabel.Name = "Status"
        textLabel.Position = UDim2.fromOffset(32, 0)
        textLabel.Size = UDim2.new(1, -44, 1, 0)
        textLabel.BackgroundTransparency = 1
        textLabel.Text = "Waiting for round"
        textLabel.TextColor3 = Color3.fromRGB(235, 235, 240)
        textLabel.TextSize = 14
        textLabel.Font = Enum.Font.GothamMedium
        textLabel.TextXAlignment = Enum.TextXAlignment.Left
        textLabel.ZIndex = frame4.ZIndex + 1
        textLabel.Parent = frame4

        local function createTextLabel2(arg3, text, arg4, arg5)
            local frame6 = Instance.new("Frame")
            frame6.Name = arg3 .. "Card"
            frame6.Position = UDim2.new(arg4, arg4 == 0 and 24 or 4, 0, arg5)
            frame6.Size = UDim2.new(0.5, -28, 0, 62)
            frame6.BackgroundColor3 = Color3.fromRGB(15, 15, 19)
            frame6.BorderSizePixel = 0
            frame6.ZIndex = frame.ZIndex + 1
            frame6.Parent = frame
            local uiCorner6 = Instance.new("UICorner")
            uiCorner6.CornerRadius = UDim.new(0, 12)
            uiCorner6.Parent = frame6
            local textLabel2 = Instance.new("TextLabel")
            textLabel2.Position = UDim2.fromOffset(12, 7)
            textLabel2.Size = UDim2.new(1, -24, 0, 18)
            textLabel2.BackgroundTransparency = 1
            textLabel2.Text = text
            textLabel2.TextColor3 = Color3.fromRGB(126, 126, 138)
            textLabel2.TextSize = 10
            textLabel2.Font = Enum.Font.GothamBold
            textLabel2.TextXAlignment = Enum.TextXAlignment.Left
            textLabel2.ZIndex = frame6.ZIndex + 1
            textLabel2.Parent = frame6
            local textLabel3 = Instance.new("TextLabel")
            textLabel3.Position = UDim2.fromOffset(12, 25)
            textLabel3.Size = UDim2.new(1, -24, 0, 28)
            textLabel3.BackgroundTransparency = 1
            textLabel3.Text = "--"
            textLabel3.TextColor3 = Color3.fromRGB(245, 245, 248)
            textLabel3.TextSize = 17
            textLabel3.Font = Enum.Font.GothamBold
            textLabel3.TextXAlignment = Enum.TextXAlignment.Left
            textLabel3.TextScaled = true
            textLabel3.ZIndex = frame6.ZIndex + 1
            textLabel3.Parent = frame6
            local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
            uiTextSizeConstraint.MinTextSize = 10
            uiTextSizeConstraint.MaxTextSize = 17
            uiTextSizeConstraint.Parent = textLabel3
            return textLabel3
        end

        local Role = createTextLabel2("Role", "ROLE", 0, 140)
        local Bag = createTextLabel2("Bag", "COIN BAG", 0.5, 140)
        local Level = createTextLabel2("Level", "LEVEL", 0, 210)
        local Prestige = createTextLabel2("Prestige", "PRESTIGE", 0.5, 210)
        local EarnedXP = createTextLabel2("EarnedXP", "EARNED XP", 0, 280)
        local CollectedCoins = createTextLabel2("CollectedCoins", "COLLECTED COINS", 0.5, 280)
        local TotalCoins = createTextLabel2("TotalCoins", "OWNED COINS", 0, 350)
        TotalCoins.Parent.Size = UDim2.new(1, -48, 0, 62)
        local frame6 = Instance.new("Frame")
        frame6.Name = "ProgressTrack"
        frame6.Position = UDim2.new(0, 24, 0, 426)
        frame6.Size = UDim2.new(1, -48, 0, 5)
        frame6.BackgroundColor3 = Color3.fromRGB(29, 29, 35)
        frame6.BorderSizePixel = 0
        frame6.ZIndex = frame.ZIndex + 1
        frame6.Parent = frame
        local uiCorner6 = Instance.new("UICorner")
        uiCorner6.CornerRadius = UDim.new(1, 0)
        uiCorner6.Parent = frame6
        local frame7 = Instance.new("Frame")
        frame7.Name = "Progress"
        frame7.Size = UDim2.fromScale(0, 1)
        frame7.BackgroundColor3 = Color3.fromRGB(255, 55, 98)
        frame7.BorderSizePixel = 0
        frame7.ZIndex = frame6.ZIndex + 1
        frame7.Parent = frame6
        local uiCorner7 = Instance.new("UICorner")
        uiCorner7.CornerRadius = UDim.new(1, 0)
        uiCorner7.Parent = frame7

        local function createTextButton(name, text, position, backgroundColor3)
            local textButton2 = Instance.new("TextButton")
            textButton2.Name = name
            textButton2.Position = position
            textButton2.Size = UDim2.new(0.5, -30, 0, 42)
            textButton2.BackgroundColor3 = backgroundColor3
            textButton2.BorderSizePixel = 0
            textButton2.AutoButtonColor = true
            textButton2.Text = text
            textButton2.TextColor3 = Color3.fromRGB(248, 248, 251)
            textButton2.TextSize = 13
            textButton2.Font = Enum.Font.GothamBold
            textButton2.ZIndex = frame.ZIndex + 3
            textButton2.Parent = frame
            local uiCorner8 = Instance.new("UICorner")
            uiCorner8.CornerRadius = UDim.new(0, 12)
            uiCorner8.Parent = textButton2
            return textButton2
        end

        local color2 = Color3.fromRGB
        local ExitBlackScreen =
            createTextButton("ExitBlackScreen", "Exit Black Screen", UDim2.new(0, 24, 0, 452), color2(119, 27, 48))
        local color3 = Color3.fromRGB
        local HideBlackScreen =
            createTextButton("HideBlackScreen", "Hide Black Screen", UDim2.new(0.5, 6, 0, 452), color3(28, 28, 35))
        local textButton2 = Instance.new("TextButton")
        textButton2.Name = "ShowBlackScreen"
        textButton2.AnchorPoint = Vector2.new(0.5, 0)
        textButton2.Position = UDim2.new(0.5, 0, 0, 54)
        textButton2.Size = UDim2.fromOffset(190, 44)
        textButton2.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
        textButton2.BorderSizePixel = 0
        textButton2.AutoButtonColor = true
        textButton2.Text = "Show Black Screen"
        textButton2.TextColor3 = Color3.fromRGB(255, 235, 241)
        textButton2.TextSize = 13
        textButton2.Font = Enum.Font.GothamBold
        textButton2.Visible = false
        textButton2.ZIndex = textButton.ZIndex + 10
        textButton2.Parent = screenGui
        local uiCorner8 = Instance.new("UICorner")
        uiCorner8.CornerRadius = UDim.new(0, 12)
        uiCorner8.Parent = textButton2
        local uiStroke3 = Instance.new("UIStroke")
        uiStroke3.Color = Color3.fromRGB(255, 55, 98)
        uiStroke3.Transparency = 0.2
        uiStroke3.Thickness = 1
        uiStroke3.Parent = textButton2

        ExitBlackScreen.Activated:Connect(function()
            local blackScreenControl = Hub.CoinFarm.blackScreenControl

            if blackScreenControl and type(blackScreenControl.Set) == "function" then
                pcall(function()
                    blackScreenControl:Set(false)
                end)
            end

            Hub.CoinFarm.SetBlackScreen(false, true)

            if Hub.CoinFarm.disable3DRendering then
                local renderingControl = Hub.CoinFarm.renderingControl
                if renderingControl and type(renderingControl.Set) == "function" then
                    pcall(function()
                        renderingControl:Set(false)
                    end)
                end
                Hub.CoinFarm.Set3DRenderingDisabled(false, true)
            end
        end)

        HideBlackScreen.Activated:Connect(function()
            textButton.Visible = false
            textButton2.Visible = true
        end)

        textButton2.Activated:Connect(function()
            textButton2.Visible = false
            textButton.Visible = true
            Hub.CoinFarm.RefreshBlackScreen()
        end)

        local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")

        if type(gethui) == "function" then
            local ok, result = pcall(gethui)

            if ok and result then
                playerGui = result
            end
        end

        if not playerGui then
            if not arg2 then
                ctx.WindUI:Notify({
                    Title = "Black Screen",
                    Content = "UI parent is unavailable",
                    Icon = "x",
                    Duration = 2,
                })
            end

            screenGui:Destroy()
            Hub.CoinFarm.blackScreenEnabled = false
            return false
        end

        screenGui.Parent = playerGui
        screenGui.AncestryChanged:Connect(function(_, parent)
            if
                not parent
                and Hub.CoinFarm.blackScreenEnabled
                and ctx.foxnameMM2Runtime.alive
                and not ctx.isTerminated
            then
                Hub.CoinFarm.blackScreenGui = nil
                task.defer(function()
                    if Hub.CoinFarm.blackScreenEnabled then
                        Hub.CoinFarm.SetBlackScreen(true, true)
                    end
                end)
            end
        end)
        Hub.CoinFarm.blackScreenGui = screenGui
        Hub.CoinFarm.blackScreenStartedAt = os.clock()

        Hub.CoinFarm.blackScreenLabels = {
            status = textLabel,
            role = Role,
            bag = Bag,
            level = Level,
            prestige = Prestige,
            earnedXP = EarnedXP,
            collectedCoins = CollectedCoins,
            totalCoins = TotalCoins,
            session = Session,
            progress = frame7,
        }

        Hub.CoinFarm.RefreshBlackScreen()

        task.spawn(function()
            while
                ctx.foxnameMM2Runtime.alive
                and not ctx.isTerminated
                and Hub.CoinFarm.blackScreenEnabled
                and Hub.CoinFarm.blackScreenUpdateGeneration == blackScreenUpdateGeneration
                and screenGui.Parent
            do
                task.wait(1)
                Hub.CoinFarm.RefreshBlackScreen()
            end
        end)

        return true
    end

    Hub.CoinFarm.Set3DRenderingDisabled = function(arg, arg2)
        local disable3DRendering = arg and true or false

        if not pcall(function()
            RunService:Set3dRenderingEnabled(not disable3DRendering)
        end) then
            Hub.CoinFarm.disable3DRendering = false

            if not arg2 then
                ctx.WindUI:Notify({
                    Title = "Disable 3D Rendering",
                    Content = "This executor does not support changing 3D rendering.",
                    Icon = "triangle-alert",
                    Duration = 3,
                })
            end

            return false
        end

        Hub.CoinFarm.disable3DRendering = disable3DRendering
        return true
    end

    Hub.CoinFarm.SetEnabled = function(arg)
        local enabled = Hub.CoinFarm.enabled
        local indexedMap = Hub.CoinFarm.indexedMap or Hub.RoundState.currentMapInstance

        if enabled and not arg then
            Hub.CoinFarm.SyncEarnedXP()
        end

        Hub.CoinFarm.enabled = arg and true or false

        if Hub.CoinFarm.enabled and not enabled then
            Hub.CoinFarm.sessionStartedAt = os.clock() - math.max(0, tonumber(Hub.CoinFarm.resumedSessionElapsed) or 0)
            Hub.CoinFarm.serverHopTimerStartedAt = Hub.CoinFarm.serverHopTimerEnabled and os.clock() or 0
            Hub.CoinFarm.resumedSessionElapsed = 0
            Hub.CoinFarm.resetRequestedForBag = false
            Hub.CoinFarm.bagCurrentValue = nil
            Hub.CoinFarm.lastBagCount = nil
            Hub.CoinFarm.lastObservedXP = Hub.CoinFarm.GetCurrentXP()
            local v8 = Hub.CoinFarm.GetBagCount()

            if type(v8) == "number" then
                Hub.CoinFarm.lastBagCount = math.max(0, math.floor(v8))
            end

            Hub.CoinFarm.bagWebhookSent = false
            local coinFarm = Hub.CoinFarm
            coinFarm.webhookGeneration = coinFarm.webhookGeneration + 1
            local webhookGeneration = Hub.CoinFarm.webhookGeneration

            if type(Hub.CoinFarm.SendWebhook) == "function" then
                Hub.CoinFarm.SendWebhook("Started")
            end

            task.spawn(function()
                while
                    ctx.foxnameMM2Runtime.alive
                    and not ctx.isTerminated
                    and Hub.CoinFarm.enabled
                    and Hub.CoinFarm.webhookGeneration == webhookGeneration
                do
                    task.wait(900)

                    if
                        ctx.foxnameMM2Runtime.alive
                        and not ctx.isTerminated
                        and Hub.CoinFarm.enabled
                        and Hub.CoinFarm.webhookGeneration == webhookGeneration
                    then
                        if type(Hub.CoinFarm.SendWebhook) == "function" then
                            Hub.CoinFarm.SendWebhook("15 Minute Update")
                        end
                    end
                end
            end)
        elseif not Hub.CoinFarm.enabled then
            if enabled then
                if type(Hub.CoinFarm.SendWebhook) == "function" then
                    Hub.CoinFarm.SendWebhook("Stopped")
                end
            end

            local coinFarm = Hub.CoinFarm
            coinFarm.webhookGeneration = coinFarm.webhookGeneration + 1
            Hub.CoinFarm.sessionStartedAt = 0
            Hub.CoinFarm.serverHopTimerStartedAt = 0
            Hub.CoinFarm.lastObservedXP = nil
        end

        Hub.CoinFarm.RefreshBlackScreen()

        if Hub.SetCoinFarmAutoGunTouch then
            Hub.SetCoinFarmAutoGunTouch(Hub.CoinFarm.enabled)
        end

        if Hub.SetXPFarmTimerForced then
            Hub.SetXPFarmTimerForced(Hub.CoinFarm.enabled)
        end

        if type(Hub.SetCoinFarmAntiFling) == "function" then
            Hub.SetCoinFarmAntiFling(Hub.CoinFarm.enabled)
        end

        local coinFarm = Hub.CoinFarm
        coinFarm.generation = coinFarm.generation + 1
        Hub.CoinFarm.CancelXPFarmWait()
        Hub.CoinFarm.CancelEndRoundRespawnRetry()
        Hub.CoinFarm.CancelTween()
        Hub.CoinFarm.currentCoin = nil
        Hub.CoinFarm.escapeCoin = nil
        Hub.CoinFarm.escapeUnderActive = false

        if not Hub.CoinFarm.enabled then
            if not Hub.CoinFarm.blackScreenEnabled then
                local blackScreenGui = Hub.CoinFarm.blackScreenGui
                local coinFarm2 = Hub.CoinFarm
                coinFarm2.blackScreenUpdateGeneration = coinFarm2.blackScreenUpdateGeneration + 1

                if blackScreenGui and blackScreenGui.Parent then
                    pcall(function()
                        blackScreenGui:Destroy()
                    end)
                end

                Hub.CoinFarm.blackScreenGui = nil
                table.clear(Hub.CoinFarm.blackScreenLabels)
            end
            Hub.CoinFarm.RestoreCoinVisuals()
            Hub.CoinFarm.serverHopRunning = false
            local coinFarm3 = Hub.CoinFarm
            coinFarm3.endRoundGeneration = coinFarm3.endRoundGeneration + 1
            Hub.CoinFarm.endRoundRunning = false
            Hub.CoinFarm.sheriffFlingRunning = false
            Hub.CoinFarm.sheriffFlingBlocking = false
            Hub.CoinFarm.sheriffFlingCompleted = false

            if enabled then
                if Hub.RoundState.active and Hub.CoinFarm.IsLocalPlayerInRound() then
                    if not Hub.CoinFarm.LeaveUnderSafely(indexedMap, true) then
                        Hub.CoinFarm.TeleportToMapSpawn(indexedMap)
                    end
                else
                    Hub.CoinFarm.LeaveUnderSafely(indexedMap, false)
                end
                Hub.CoinFarm.ReleaseTravelNoclip(true)
            else
                Hub.CoinFarm.ReleaseTravelNoclip(false)
                Hub.CoinFarm.DisableUnder()
            end

            Hub.CoinFarm.DisconnectMap()
            Hub.CoinFarm.SetPhase("Disabled")
            return
        end

        Hub.CoinFarm.UnequipWeapons()

        if Hub.RoundState.active then
            Hub.CoinFarm.IndexMap()
            if not Hub.RoundState.coinsReady then
                for k in pairs(Hub.CoinFarm.coins) do
                    if Hub.CoinFarm.IsCoinAvailable(k) then
                        Hub.RoundState.coinsReady = true
                        break
                    end
                end
            end
        end

        if not Hub.RoundState.active or not Hub.RoundState.coinsReady then
            Hub.CoinFarm.SetPhase(Hub.RoundState.active and "Waiting for coins" or "Waiting for round")
        end

        Hub.CoinFarm.SetBlackScreen(Hub.CoinFarm.blackScreenEnabled, true)

        if Hub.RoundState.active then
            Hub.CoinFarm.StartRoundSheriffFling()
        end

        task.spawn(Hub.CoinFarm.Worker)
    end

    Hub.CoinFarm.Destroy = function()
        Hub.CoinFarm.enabled = false
        Hub.CoinFarm.sessionStartedAt = 0
        Hub.CoinFarm.serverHopTimerStartedAt = 0
        Hub.CoinFarm.serverHopRunning = false
        Hub.CoinFarm.CancelXPFarmWait()
        Hub.CoinFarm.CancelEndRoundRespawnRetry()

        if Hub.SetCoinFarmAutoGunTouch then
            Hub.SetCoinFarmAutoGunTouch(false)
        end

        if Hub.SetXPFarmTimerForced then
            Hub.SetXPFarmTimerForced(false)
        end

        if type(Hub.SetCoinFarmAntiFling) == "function" then
            Hub.SetCoinFarmAntiFling(false)
        end

        local coinFarm = Hub.CoinFarm
        coinFarm.generation = coinFarm.generation + 1
        local coinFarm2 = Hub.CoinFarm
        coinFarm2.endRoundGeneration = coinFarm2.endRoundGeneration + 1
        Hub.CoinFarm.endRoundRunning = false
        Hub.CoinFarm.sheriffFlingRunning = false
        Hub.CoinFarm.sheriffFlingBlocking = false
        Hub.CoinFarm.sheriffFlingCompleted = false
        Hub.CoinFarm.CancelTween()
        Hub.CoinFarm.ReleaseTravelNoclip(false)
        Hub.CoinFarm.DisableUnder()
        Hub.CoinFarm.RestoreCoinVisuals()
        if not Hub.CoinFarm.blackScreenEnabled then
            Hub.CoinFarm.SetBlackScreen(false, true)
        end
        Hub.CoinFarm.Set3DRenderingDisabled(false, true)
        Hub.CoinFarm.DisconnectMap()
        Hub.CoinFarm.SetPhase("Disabled")
    end

    Hub.CoinFarm.ApplyResume = function()
        local genv2 = type(getgenv) == "function" and getgenv() or _G
        local foxnameCoinFarmResume = genv2.__FoxnameCoinFarmResume
        genv2.__FoxnameCoinFarmResume = nil
        local v8

        if type(foxnameCoinFarmResume) ~= "table" and type(isfile) == "function" and type(readfile) == "function" then
            local ok, result = pcall(isfile, "Foxname_MM2/coin_farm_resume.json")

            if ok and result then
                local ok2, result2 = pcall(readfile, "Foxname_MM2/coin_farm_resume.json")
                local ok3, result3 = pcall(HttpService.JSONDecode, HttpService, ok2 and result2 or "")

                if ok3 and type(result3) == "table" then
                    local n2 = tonumber(result3.savedAt) or 0

                    if n2 <= 0 or math.abs(os.time() - n2) <= 1800 then
                        v8 = result3
                    else
                        v8 = foxnameCoinFarmResume
                    end
                else
                    v8 = foxnameCoinFarmResume
                end
            else
                v8 = foxnameCoinFarmResume
            end
        else
            v8 = foxnameCoinFarmResume
        end

        if type(v8) ~= "table" then
            return false
        end
        Hub.CoinFarm.resumedFromServerHop = true
        Hub.CoinFarm.totalCollected = math.max(0, math.floor(tonumber(v8.total) or 0))
        Hub.CoinFarm.totalEarnedXP = math.max(0, math.floor(tonumber(v8.totalXP) or 0))
        Hub.CoinFarm.resumedSessionElapsed = math.max(0, tonumber(v8.sessionElapsed) or 0)
        Hub.CoinFarm.serverHopCount = math.max(0, math.floor(tonumber(v8.serverHopCount) or 0))
        Hub.CoinFarm.mode = v8.mode == "Tween" and "Tween"
            or (v8.mode == "Stealth" and "Stealth")
            or ((v8.mode == "Lobby" or v8.lobbyFarm == true) and "Lobby" or "CFrame")
        Hub.CoinFarm.position = v8.position == "Under" and "Under" or "Normal"
        if type(v8.movementMode) == "string" then
            Hub.CoinFarm.movementMode = v8.movementMode == "Continuous" and "Continuous" or "Stop and Go"
        end
        if v8.speed ~= nil then
            Hub.CoinFarm.speed = math.clamp(math.floor(tonumber(v8.speed) or 28), 10, 60)
        end
        Hub.CoinFarm.lobbyFarmEnabled = v8.lobbyFarm == true
        if type(v8.targetingMethod) == "string" then
            Hub.CoinFarm.targetingMethod = v8.targetingMethod == "Simple method" and "Simple method"
                or "Advanced method"
        end
        if v8.autoExecute ~= nil then
            Hub.AutoExecuteOnTeleport = v8.autoExecute == true
        end
        if v8.autoSaveConfig ~= nil then
            Hub.AutoSaveConfig = v8.autoSaveConfig == true
        end
        Hub.CoinFarm.endRoundEnabled = v8.endRound == true
        if type(v8.endRoundMode) == "string" then
            Hub.CoinFarm.endRoundMode = v8.endRoundMode
        end
        Hub.CoinFarm.xpFarmEnabled = v8.xpFarm == true and Hub.CoinFarm.endRoundEnabled
        Hub.CoinFarm.serverHopLowPlayers = v8.serverHopLowPlayers == true
        Hub.CoinFarm.serverHopPlayerThreshold = math.clamp(math.floor(tonumber(v8.serverHopThreshold) or 4), 1, 6)
        Hub.CoinFarm.serverHopTimerEnabled = v8.serverHopTimerEnabled == true
        Hub.CoinFarm.serverHopTimerMinutes = math.clamp(math.floor(tonumber(v8.serverHopTimerMinutes) or 15), 10, 30)
        Hub.CoinFarm.antiBotEnabled = v8.antiBot == true
        Hub.CoinFarm.blackScreenEnabled = v8.blackScreen == true
        Hub.CoinFarm.disable3DRendering = v8.disable3D == true
        Hub.AutoPrestige.SetEnabled(v8.autoPrestige == true)
        Hub.AutoClaimReward.SetEnabled(v8.autoClaimRewards ~= false)
        Hub.CoinFarm.RefreshStats()

        local function fn12(arg, arg2)
            if arg and type(arg.Set) == "function" then
                pcall(function()
                    arg:Set(arg2)
                end)
            end
        end

        local function fn13(arg, arg2)
            if arg and type(arg.Select) == "function" then
                pcall(function()
                    arg:Select(arg2)
                end)
            else
                fn12(arg, arg2)
            end
        end

        fn12(Hub.AutoPrestige.control, Hub.AutoPrestige.enabled)
        fn12(Hub.AutoClaimReward.control, Hub.AutoClaimReward.enabled)
        fn13(Hub.CoinFarm.modeControl, Hub.CoinFarm.lobbyFarmEnabled and "Lobby" or Hub.CoinFarm.mode)
        fn13(Hub.CoinFarm.positionControl, Hub.CoinFarm.position)
        fn13(Hub.CoinFarm.movementModeControl, Hub.CoinFarm.movementMode)
        fn13(Hub.CoinFarm.targetingMethodControl, Hub.CoinFarm.targetingMethod)
        if Hub.AutoExecuteControl then
            fn12(Hub.AutoExecuteControl, Hub.AutoExecuteOnTeleport)
        end
        if Hub.AutoSaveConfigControl then
            fn12(Hub.AutoSaveConfigControl, Hub.AutoSaveConfig)
        end
        if v8.speed ~= nil then
            fn12(Hub.CoinFarm.speedControl, Hub.CoinFarm.speed)
        end
        fn12(Hub.CoinFarm.lobbyFarmControl, Hub.CoinFarm.lobbyFarmEnabled)
        fn12(Hub.CoinFarm.endRoundControl, Hub.CoinFarm.endRoundEnabled)
        fn13(Hub.CoinFarm.endRoundModeControl, Hub.CoinFarm.endRoundMode)

        if type(Hub.CoinFarm.UpdateXPFarmLock) == "function" then
            Hub.CoinFarm.UpdateXPFarmLock()
        end

        fn12(Hub.CoinFarm.xpFarmControl, Hub.CoinFarm.xpFarmEnabled)
        fn12(Hub.CoinFarm.serverHopControl, Hub.CoinFarm.serverHopLowPlayers)
        fn12(Hub.CoinFarm.serverHopThresholdControl, Hub.CoinFarm.serverHopPlayerThreshold)
        fn12(Hub.CoinFarm.serverHopTimerToggle, Hub.CoinFarm.serverHopTimerEnabled)
        fn12(Hub.CoinFarm.serverHopTimerControl, Hub.CoinFarm.serverHopTimerMinutes)
        fn12(Hub.CoinFarm.antiBotControl, Hub.CoinFarm.antiBotEnabled)
        fn12(Hub.CoinFarm.blackScreenControl, Hub.CoinFarm.blackScreenEnabled)
        fn12(Hub.CoinFarm.renderingControl, Hub.CoinFarm.disable3DRendering)
        fn12(Hub.CoinFarm.toggleControl, v8.enabled == true)
        Hub.CoinFarm.SetBlackScreen(Hub.CoinFarm.blackScreenEnabled, true)
        Hub.CoinFarm.Set3DRenderingDisabled(Hub.CoinFarm.disable3DRendering, true)
        local eventBox = Hub.EventBox

        if type(eventBox) == "table" then
            if type(v8.eventBox) == "string" and eventBox.boxes[v8.eventBox] then
                eventBox.selectedBox = v8.eventBox
                fn13(eventBox.boxDropdown, v8.eventBox)
            end

            if type(v8.eventCurrency) == "string" then
                eventBox.selectedCurrency = v8.eventCurrency
                fn13(eventBox.currencyDropdown, v8.eventCurrency)
            end

            fn12(eventBox.autoBuyControl, v8.autoBuyBoxes == true)
        end

        if v8.enabled == true and not Hub.CoinFarm.enabled then
            Hub.CoinFarm.SetEnabled(true)
        end

        if type(isfile) == "function" and type(delfile) == "function" then
            local ok, result = pcall(isfile, "Foxname_MM2/coin_farm_resume.json")

            if ok and result then
                pcall(delfile, "Foxname_MM2/coin_farm_resume.json")
            end
        end

        return true
    end
end
