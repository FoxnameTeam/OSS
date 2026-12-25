return function(ctx)
    local GuiService = ctx.GuiService
    local Hub = ctx.Hub
    local Players = ctx.Players
    local ReplicatedStorage = ctx.ReplicatedStorage
    local RunService = ctx.RunService
    local StarterGui = ctx.StarterGui
    local UserInputService = ctx.UserInputService
    local budgetYield = ctx.budgetYield
    local canRequireAtGameIdentity = ctx.canRequireAtGameIdentity
    local ensureNamecallHook = ctx.ensureNamecallHook
    local localPlayer = ctx.localPlayer
    local namecallHandlers = ctx.namecallHandlers
    local safeRequire = ctx.safeRequire
    local tbl2 = ctx.tbl2
    local trackConn = ctx.trackConn
    local waitForGameUIReady = ctx.waitForGameUIReady
    Hub.MM2StartupDataReady = false

    local function fn37()
        local tbl7 = {
            { name = "Fake Dead 1", id = 132384701706046 },
            { name = "Fake Dead 2", id = 89258194846699 },
            { name = "Wall Phase (GLITCH)", id = 79017619155911 },
        }

        local tbl8 = {}
        local name = tbl7[1].name
        local tbl9 = {}
        local tbl10 = {}
        local tbl11 = {}
        local tbl12 = {}
        local str = ""
        local n2 = 1
        local v9 = nil
        local connection = nil
        local v10 = nil
        local flag7 = false
        local flag8 = false

        local tbl13 = {
            pages = {},
            page = 1,
            mergedEmotes = {},
            interceptedNames = {},
            interceptedIds = {},
            navigationFrame = nil,
            navigationRetryPending = false,
            navigationRetryCount = 0,
            hookInstalled = false,
            syncedToyOrder = {},
            maxSyncedToyTemplates = 48,
        }

        local tbl14 = {}
        local tbl15 = {}
        local v11 = nil
        local v12 = nil
        local v13 = nil
        local v14 = nil
        local v15 = nil

        local function fn38()
            local database = ReplicatedStorage:FindFirstChild("Database")
            local modules = ReplicatedStorage:FindFirstChild("Modules")
            database = database and database:FindFirstChild("Sync")
            modules = modules and modules:FindFirstChild("ProfileData")

            if not v14 and database then
                local result = safeRequire(database)

                if type(result) == "table" then
                    v14 = result
                end
                RunService.Heartbeat:Wait()
            end

            if not v15 and modules then
                local result = safeRequire(modules)

                if type(result) == "table" then
                    v15 = result
                end
            end

            return v14 ~= nil and v15 ~= nil
        end

        task.spawn(function()
            if not canRequireAtGameIdentity() then
                return
            end
            waitForGameUIReady(6)
            local n3 = os.clock() + 5

            while ctx.foxnameMM2Runtime.alive and not ctx.isTerminated do
                if fn38() then
                    Hub.MM2StartupDataReady = true
                    break
                end
                task.wait(os.clock() < n3 and 0.1 or 1)
            end
        end)

        local function fn39()
            table.clear(tbl9)
            table.clear(tbl10)

            for _, v16 in ipairs(tbl8) do
                tbl9[v16.name] = v16
                tbl10[tostring(v16.id)] = v16
            end
        end

        fn39()

        local function fn40(arg)
            arg = arg and arg.Animation
            arg = arg and arg.AnimationId
            return arg and arg:match("(%d+)") or nil
        end

        local function fn41(arg)
            if connection then
                connection:Disconnect()
                connection = nil
            end

            arg = arg and arg:FindFirstChildOfClass("Humanoid")

            if arg then
                arg = arg:FindFirstChildOfClass("Animator") or arg:FindFirstChild("Animator")
            end

            if not arg then
                return
            end

            connection = arg.AnimationPlayed:Connect(function(arg2)
                local v16 = fn40(arg2)

                if v16 and tbl10[v16] then
                    v9 = arg2
                    arg2:AdjustSpeed(n2)
                end
            end)
        end

        local function fn42()
            if not v10 then
                return
            end
            local tbl16 = { "None" }
            local tbl17 = {}

            for k in pairs(tbl11) do
                table.insert(tbl17, k)
            end

            table.sort(tbl17)

            for _, v16 in ipairs(tbl17) do
                table.insert(tbl16, v16)
            end

            local flag9 = false

            if v10.SetValues then
                flag9 = pcall(function()
                    v10:SetValues(tbl16)
                end)
            end

            if not flag9 and v10.Refresh then
                flag9 = pcall(function()
                    v10:Refresh(tbl16)
                end)
            end

            if not flag9 and v10.Update then
                pcall(function()
                    v10:Update(tbl16)
                end)
            end
        end

        local function fn43()
            if v9 then
                pcall(function()
                    v9:Stop(0.15)
                end)

                v9 = nil
            end
        end

        local function fn44(arg, arg2)
            fn43()
            if not arg or arg == "None" then
                return nil
            end
            local v16 = tbl12[arg]

            if v16 and not arg2 then
                local playEmote = ReplicatedStorage:FindFirstChild("Remotes")
                    and ReplicatedStorage.Remotes:FindFirstChild("Misc")
                    and ReplicatedStorage.Remotes.Misc:FindFirstChild("PlayEmote")
                if playEmote and playEmote:IsA("BindableEvent") then
                    playEmote:Fire(v16)
                    return true
                end
            end

            local v17 = tbl11[arg]
            local character_ = localPlayer.Character
            local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
            if not v17 or not humanoid then
                return nil
            end
            tbl13.humanoid = humanoid
            local v18 = nil

            local ok, result, result2 = pcall(function()
                return humanoid:PlayEmoteAndGetAnimTrackById(v17)
            end)

            if ok then
                if typeof(result) == "Instance" and result:IsA("AnimationTrack") then
                    v18 = result
                elseif result == true and typeof(result2) == "Instance" and result2:IsA("AnimationTrack") then
                    v18 = result2
                end
            end

            if not v18 then
                local animator = humanoid:FindFirstChildOfClass("Animator") or humanoid:FindFirstChild("Animator")

                if not animator then
                    animator = Instance.new("Animator")
                    animator.Parent = humanoid
                end

                local animation = Instance.new("Animation")
                animation.AnimationId = "rbxassetid://" .. tostring(v17)

                local ok2, result3 = pcall(function()
                    return animator:LoadAnimation(animation)
                end)

                animation:Destroy()

                if ok2 then
                    v18 = result3

                    pcall(function()
                        v18:Play(0.15)
                    end)
                end
            end

            if v18 then
                v9 = v18

                pcall(function()
                    v18:AdjustSpeed(n2)
                end)
            end

            return v18
        end

        Hub.TouchButtons.ToggleWallPhaseButton = function(arg)
            local wallPhaseButtonState = Hub.WallPhaseButtonState
            wallPhaseButtonState.enabled = arg and true or false

            if wallPhaseButtonState.enabled then
                Hub.TouchButtons.Create(
                    wallPhaseButtonState,
                    "Foxname_MM2_WallPhaseButton",
                    "WallPhaseButton",
                    "Wall Glitch",
                    function()
                        return false
                    end,
                    function()
                        local wallPhaseAssist = Hub.WallPhaseAssist

                        if wallPhaseAssist and type(wallPhaseAssist.Run) == "function" then
                            wallPhaseAssist.Run()
                        end
                    end,
                    true
                )
            else
                Hub.TouchButtons.Destroy(wallPhaseButtonState)
            end
        end

        Hub.WallPhaseAssist = { busy = false, emoteName = "Wall Phase (GLITCH)", maxWallDistance = 3 }

        Hub.WallPhaseAssist.Run = function()
            local wallPhaseAssist = Hub.WallPhaseAssist
            if wallPhaseAssist.busy or not ctx.foxnameMM2Runtime.alive then
                return false
            end
            wallPhaseAssist.busy = true
            local character_ = localPlayer.Character
            local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
            local humanoidRootPart = character_ and character_:FindFirstChild("HumanoidRootPart")
            local currentCamera2 = workspace.CurrentCamera

            if not character_ or not humanoid or humanoid.Health <= 0 or not humanoidRootPart or not currentCamera2 then
                wallPhaseAssist.busy = false

                ctx.WindUI:Notify({
                    Title = "Wall Glitch",
                    Content = "Character or camera is not ready.",
                    Icon = "x",
                    Duration = 2,
                })

                return false
            end

            local vector = Vector3.new(currentCamera2.CFrame.LookVector.X, 0, currentCamera2.CFrame.LookVector.Z)

            if vector.Magnitude < 0.01 then
                vector = Vector3.new(humanoidRootPart.CFrame.LookVector.X, 0, humanoidRootPart.CFrame.LookVector.Z)
            end

            local unit = vector.Unit
            local vector2 = Vector3.new(humanoidRootPart.CFrame.LookVector.X, 0, humanoidRootPart.CFrame.LookVector.Z)
            local unit2 = vector2.Magnitude > 0.01 and vector2.Unit or unit
            local tbl16 = {}
            local v16 = unit:Cross(Vector3.new(0, 1, 0))
            local n3 = -unit:Cross(Vector3.new(0, 1, 0))
            tbl16[1] = -unit
            tbl16[2] = -unit2
            tbl16[3] = unit
            tbl16[4] = unit2
            tbl16[5] = v16
            tbl16[6] = n3
            local raycastParams = RaycastParams.new()
            raycastParams.FilterType = Enum.RaycastFilterType.Exclude
            raycastParams.FilterDescendantsInstances = { character_ }
            raycastParams.IgnoreWater = true
            local hit = nil

            for _, v17 in ipairs(tbl16) do
                hit = workspace:Raycast(
                    humanoidRootPart.Position,
                    v17.Unit * wallPhaseAssist.maxWallDistance,
                    raycastParams
                )
                if
                    not (
                        hit
                        and hit.Instance
                        and hit.Instance:IsA("BasePart")
                        and hit.Instance.CanCollide
                        and math.abs(hit.Normal.Y) < 0.45
                    )
                then
                    hit = nil
                    continue
                end
                break
            end

            if not hit then
                wallPhaseAssist.busy = false

                ctx.WindUI:Notify({
                    Title = "Wall Glitch",
                    Content = "No wall found nearby. Stand within 3 studs.",
                    Icon = "scan-search",
                    Duration = 3,
                })

                return false
            end

            local n4 = humanoidRootPart.Position + Vector3.new(0, 1.5, 0)
            local n5 = currentCamera2.CFrame.Position - n4

            if Vector3.new(n5.X, 0, n5.Z).Magnitude < 0.5 then
                n5 = Vector3.new(0, 2, 8)
            end

            local vector3 = Vector3.new(-n5.X, n5.Y, -n5.Z)
            local cameraType = currentCamera2.CameraType
            currentCamera2.CameraType = Enum.CameraType.Scriptable
            currentCamera2.CFrame = CFrame.lookAt(n4 + vector3, n4, Vector3.new(0, 1, 0))
            RunService.RenderStepped:Wait()

            local ok, result, result2 = pcall(function()
                return humanoid:PlayEmoteAndGetAnimTrackById(79017619155911)
            end)

            local isAnimationTrack = typeof(result) == "Instance" and result:IsA("AnimationTrack") and result
            local isAnimationTrack2

            if isAnimationTrack then
                isAnimationTrack2 = isAnimationTrack
            else
                isAnimationTrack2 = result == true
                        and typeof(result2) == "Instance"
                        and result2:IsA("AnimationTrack")
                        and result2
                    or nil
            end

            local flag9

            if ok then
                flag9 = result == true or isAnimationTrack2 ~= nil
            else
                flag9 = ok
            end

            if not flag9 then
                currentCamera2.CameraType = cameraType
                wallPhaseAssist.busy = false

                ctx.WindUI:Notify({
                    Title = "Wall Glitch",
                    Content = "The emote failed to start. Do not move or respawn and try again.",
                    Icon = "x",
                    Duration = 3,
                })

                return false
            end

            if isAnimationTrack2 then
                v9 = isAnimationTrack2

                pcall(function()
                    isAnimationTrack2:AdjustSpeed(n2)
                end)
            end

            task.wait(0.5)
            currentCamera2.CameraType = cameraType
            RunService.RenderStepped:Wait()
            local flag10 = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
            local ok2, result3 = pcall(game.GetService, game, "VirtualInputManager")

            if not ok2 then
                result3 = nil
            end

            local ok3

            if flag10 then
                local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
                local v17 = nil

                if playerGui then
                    for _, descendant in ipairs(playerGui:GetDescendants()) do
                        if descendant:IsA("GuiButton") then
                            local v18 = string.lower(
                                tostring(descendant.Name)
                                    .. " "
                                    .. tostring(descendant:IsA("TextButton") and descendant.Text or "")
                                    .. " "
                                    .. tostring(descendant:GetAttribute("Action") or "")
                            )
                            if
                                v18:find("shiftlock", 1, true)
                                or v18:find("shift lock", 1, true)
                                or v18:find("mouselock", 1, true)
                                or v18:find("mouse lock", 1, true)
                            then
                                v17 = descendant
                                break
                            end
                        end
                    end
                end

                if v17 and type(firesignal) == "function" then
                    ok3 = pcall(function()
                        firesignal(v17.Activated)
                    end)
                else
                    local v18 = v17 and result3
                    ok3 = false

                    if v18 then
                        local n6 = v17.AbsolutePosition + v17.AbsoluteSize / 2

                        ok3 = pcall(function()
                            result3:SendMouseButtonEvent(n6.X, n6.Y, 0, true, game, 0)
                            RunService.RenderStepped:Wait()
                            result3:SendMouseButtonEvent(n6.X, n6.Y, 0, false, game, 0)
                        end)
                    end
                end
            else
                ok3 = false

                if result3 then
                    ok3 = pcall(function()
                        result3:SendKeyEvent(true, Enum.KeyCode.LeftShift, false, game)
                        RunService.RenderStepped:Wait()
                        result3:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game)
                    end)
                end
            end

            if ok3 then
                RunService.RenderStepped:Wait()

                pcall(function()
                    local cameraRelative = Enum.RotationType.CameraRelative
                    UserSettings():GetService("UserGameSettings").RotationType = cameraRelative
                end)

                pcall(function()
                    UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
                end)
            end

            local flag11

            if not ok3 then
                local lookVector = currentCamera2.CFrame.LookVector
                local vector4 = Vector3.new(lookVector.X, 0, lookVector.Z)

                if vector4.Magnitude > 0.01 then
                    humanoidRootPart.AssemblyAngularVelocity = Vector3.zero
                    humanoidRootPart.CFrame = CFrame.lookAt(
                        humanoidRootPart.Position,
                        humanoidRootPart.Position + vector4.Unit,
                        Vector3.new(0, 1, 0)
                    )
                    flag11 = true
                else
                    flag11 = ok3
                end
            else
                flag11 = ok3
            end

            wallPhaseAssist.busy = false

            if not flag11 then
                ctx.WindUI:Notify({
                    Title = "Wall Glitch",
                    Content = "Emote started, but Shift Lock or character rotation failed.",
                    Icon = "triangle-alert",
                    Duration = 3,
                })

                return false
            end

            ctx.WindUI:Notify({ Title = "Wall Glitch", Content = "Success!", Icon = "door-open", Duration = 3 })
            return true
        end

        local function fn45()
            local character_ = localPlayer.Character
            local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
            tbl13.humanoid = humanoid

            if humanoid then
                humanoid = humanoid:FindFirstChildOfClass("HumanoidDescription")
                    or humanoid:FindFirstChild("HumanoidDescription")
                    or humanoid:WaitForChild("HumanoidDescription", 3)
            end

            return humanoid, character_
        end

        local fn46 = nil

        local function fn47(arg)
            local v16, v17 = fn45()
            local n3 = #tbl13.pages
            if not v16 or n3 == 0 then
                return false
            end
            tbl13.page = math.clamp(tbl13.page, 1, n3)
            local v18 = tbl13.pages[tbl13.page]

            if
                not pcall(function()
                    v16:SetEmotes(tbl13.mergedEmotes)
                    v16:SetEquippedEmotes(v18)
                end)
            then
                return false
            end

            pcall(function()
                StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu, true)
            end)

            fn41(v17)

            task.defer(function()
                if fn46 then
                    fn46()
                end
            end)

            if arg then
                task.delay(0.12, function()
                    pcall(function()
                        GuiService:SetEmotesMenuOpen(true)
                    end)
                end)
            end

            return true
        end

        fn46 = function()
            local n3 = #tbl13.pages
            local navigationFrame = tbl13.navigationFrame

            if navigationFrame and not navigationFrame.Parent then
                tbl13.navigationFrame = nil
                navigationFrame = nil
            end

            local okGui, robloxGui = pcall(function()
                return game:GetService("CoreGui"):FindFirstChild("RobloxGui")
            end)
            if not okGui then
                robloxGui = nil
            end
            robloxGui = robloxGui and robloxGui:FindFirstChild("EmotesMenu")
            robloxGui = robloxGui and robloxGui:FindFirstChild("Children")
            local main = robloxGui and robloxGui:FindFirstChild("Main")
            local emotesWheel = main and main:FindFirstChild("EmotesWheel")

            if not emotesWheel then
                if not tbl13.navigationRetryPending and tbl13.navigationRetryCount < 12 then
                    tbl13.navigationRetryCount = tbl13.navigationRetryCount + 1
                    tbl13.navigationRetryPending = true

                    task.delay(0.25, function()
                        tbl13.navigationRetryPending = false
                        fn46()
                    end)
                end

                return
            end

            tbl13.navigationRetryCount = 0

            pcall(function()
                emotesWheel.ClipsDescendants = false
            end)

            navigationFrame = navigationFrame or emotesWheel:FindFirstChild("FoxnameEmotePages")

            if not navigationFrame then
                navigationFrame = Instance.new("Frame")
                navigationFrame.Name = "FoxnameEmotePages"
                navigationFrame.AnchorPoint = Vector2.new(0.5, 0)
                navigationFrame.Position = UDim2.new(0.5, 0, 1, 12)
                navigationFrame.Size = UDim2.fromOffset(150, 34)
                navigationFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
                navigationFrame.BackgroundTransparency = 0.15
                navigationFrame.BorderSizePixel = 0
                navigationFrame.ZIndex = 100
                navigationFrame.Parent = emotesWheel
                local uiCorner = Instance.new("UICorner")
                uiCorner.CornerRadius = UDim.new(0, 10)
                uiCorner.Parent = navigationFrame
                local textButton = Instance.new("TextButton")
                textButton.Name = "Previous"
                textButton.Size = UDim2.fromOffset(42, 34)
                textButton.BackgroundTransparency = 1
                textButton.Text = "<"
                textButton.TextColor3 = Color3.new(1, 1, 1)
                textButton.TextSize = 22
                textButton.Font = Enum.Font.GothamBold
                textButton.ZIndex = 101
                textButton.Parent = navigationFrame
                local textLabel = Instance.new("TextLabel")
                textLabel.Name = "Page"
                textLabel.Position = UDim2.fromOffset(42, 0)
                textLabel.Size = UDim2.fromOffset(66, 34)
                textLabel.BackgroundTransparency = 1
                textLabel.TextColor3 = Color3.new(1, 1, 1)
                textLabel.TextSize = 15
                textLabel.Font = Enum.Font.GothamSemibold
                textLabel.ZIndex = 101
                textLabel.Parent = navigationFrame
                local textButton2 = Instance.new("TextButton")
                textButton2.Name = "Next"
                textButton2.Position = UDim2.fromOffset(108, 0)
                textButton2.Size = UDim2.fromOffset(42, 34)
                textButton2.BackgroundTransparency = 1
                textButton2.Text = ">"
                textButton2.TextColor3 = Color3.new(1, 1, 1)
                textButton2.TextSize = 22
                textButton2.Font = Enum.Font.GothamBold
                textButton2.ZIndex = 101
                textButton2.Parent = navigationFrame

                textButton.Activated:Connect(function()
                    local n4 = #tbl13.pages
                    if n4 <= 1 then
                        return
                    end
                    tbl13.page = (tbl13.page - 2) % n4 + 1
                    fn47(false)
                end)

                textButton2.Activated:Connect(function()
                    local n4 = #tbl13.pages
                    if n4 <= 1 then
                        return
                    end
                    tbl13.page = tbl13.page % n4 + 1
                    fn47(false)
                end)
            end

            tbl13.navigationFrame = navigationFrame
            navigationFrame.Visible = n3 > 1
            local page = navigationFrame:FindFirstChild("Page")

            if page then
                page.Text = string.format("%d / %d", tbl13.page, math.max(n3, 1))
            end
        end

        local function fn48()
            if tbl13.hookInstalled or not ctx.hookSupported then
                return
            end

            namecallHandlers.emote = function(arg, method, isExecutor, value)
                if arg ~= tbl13.humanoid then
                    return false
                end

                if method == "PlayEmote" and type(value) == "string" then
                    if tbl13.interceptedNames[value] then
                        task.defer(function()
                            fn44(value, true)
                        end)
                        return true, true
                    end
                elseif method == "PlayEmoteAndGetAnimTrackById" and not isExecutor then
                    local v19 = tbl13.interceptedIds[tostring(value)]
                    if v19 then
                        local v20 = fn44(v19, true)
                        return true, v20 ~= nil, v20
                    end
                end

                return false
            end

            tbl13.hookInstalled = ensureNamecallHook()
        end

        local function fn49()
            local v16 = fn45()
            if not v16 then
                return false
            end
            local mergedEmotes = {}
            local tbl16 = {}
            local tbl17 = {}
            local tbl18 = { v16 }

            local ok, result = pcall(function()
                return Players:GetHumanoidDescriptionFromUserId(localPlayer.UserId)
            end)

            if not ok or typeof(result) ~= "Instance" or not result:IsA("HumanoidDescription") then
                result = nil
            end

            if result then
                table.insert(tbl18, result)
            end

            for _, v17 in ipairs(tbl18) do
                local ok2, result2 = pcall(function()
                    return v17:GetEmotes()
                end)

                if ok2 and type(result2) == "table" then
                    for k, v18 in pairs(result2) do
                        if
                            type(k) == "string"
                            and k ~= "Next Emote Page"
                            and k:sub(1, 6) ~= "MM2 - "
                            and type(v18) == "table"
                            and not mergedEmotes[k]
                        then
                            local tbl19 = {}

                            for _, v19 in ipairs(v18) do
                                if tonumber(v19) then
                                    table.insert(tbl19, tonumber(v19))
                                end
                            end

                            if #tbl19 > 0 then
                                mergedEmotes[k] = tbl19
                            end
                        end
                    end
                end
            end

            for _, v17 in ipairs(tbl18) do
                local ok2, result2 = pcall(function()
                    return v17:GetEquippedEmotes()
                end)

                if ok2 and type(result2) == "table" then
                    local tbl19 = {}

                    for i, v18 in ipairs(result2) do
                        if type(v18) ~= "string" then
                            local v19 = nil

                            if type(v18) == "table" then
                                local name2 = v18.Name or v18.name
                                local num = tonumber(v18.Slot or v18.slot)

                                if num then
                                    v18 = name2
                                    i = num
                                else
                                    v18 = name2
                                end
                            else
                                v18 = v19
                            end
                        end

                        if type(v18) == "string" then
                            table.insert(tbl19, { name = v18, slot = i })
                        end
                    end

                    table.sort(tbl19, function(arg, arg2)
                        return arg.slot < arg2.slot
                    end)

                    for _, v18 in ipairs(tbl19) do
                        if not (#tbl16 >= 8) then
                            local num = mergedEmotes[v18.name]
                            num = num and tonumber(num[1])
                            local flag9 = v18.name == "Next Emote Page" or v18.name:sub(1, 6) == "MM2 - "

                            if num then
                                for _, v19 in ipairs(tbl8) do
                                    if tonumber(v19.id) == num then
                                        flag9 = true
                                        break
                                    end
                                end
                            end

                            if not flag9 and mergedEmotes[v18.name] and not tbl17[v18.name] then
                                tbl17[v18.name] = true
                                table.insert(tbl16, v18.name)
                            end

                            continue
                        end

                        break
                    end
                end
            end

            table.clear(tbl11)
            table.clear(tbl10)
            table.clear(tbl12)
            table.clear(tbl13.interceptedNames)
            table.clear(tbl13.interceptedIds)

            for k, mergedEmote in pairs(mergedEmotes) do
                local num = tonumber(mergedEmote[1])

                if num then
                    tbl11[k] = num
                    tbl10[tostring(num)] = true
                end
            end

            local tbl19 = {}

            for _, v17 in ipairs(tbl8) do
                if v17.nativeSelector == false or not ctx.hookSupported then
                    tbl11[v17.name] = v17.id
                    tbl10[tostring(v17.id)] = v17

                    if v17.gameKey then
                        tbl12[v17.name] = v17.gameKey
                    end
                else
                    local name2 = v17.name
                    local n3 = 2

                    while mergedEmotes[name2] and tonumber(mergedEmotes[name2][1]) ~= tonumber(v17.id) do
                        name2 = v17.name .. " (" .. n3 .. ")"
                        n3 += 1
                    end

                    mergedEmotes[name2] = { v17.id }
                    tbl11[name2] = v17.id
                    tbl10[tostring(v17.id)] = v17

                    if v17.gameKey then
                        tbl12[name2] = v17.gameKey
                    end

                    tbl13.interceptedNames[name2] = true
                    tbl13.interceptedIds[tostring(v17.id)] = name2
                    table.insert(tbl19, name2)
                end
            end

            local tbl20 = {}
            local tbl21 = {}

            for _, v17 in ipairs(tbl16) do
                if not tbl21[v17] then
                    tbl21[v17] = true
                    table.insert(tbl20, v17)
                end
            end

            for _, v17 in ipairs(tbl19) do
                if not tbl21[v17] then
                    tbl21[v17] = true
                    table.insert(tbl20, v17)
                end
            end

            table.clear(tbl13.pages)

            for i = 1, #tbl20, 8 do
                local tbl22 = {}

                for i2 = i, math.min(i + 8 - 1, #tbl20) do
                    table.insert(tbl22, tbl20[i2])
                end

                table.insert(tbl13.pages, tbl22)
            end

            if #tbl13.pages == 0 then
                table.insert(tbl13.pages, {})
            end

            tbl13.mergedEmotes = mergedEmotes
            tbl13.page = math.clamp(tbl13.page, 1, #tbl13.pages)
            fn48()
            local v17 = fn47(false)

            pcall(function()
                GuiService:SetEmotesMenuOpen(false)
            end)

            fn42()

            if typeof(result) == "Instance" and result:IsA("HumanoidDescription") and result.Parent == nil then
                result:Destroy()
            end

            return v17
        end

        Hub.SyncReadySelectorEmote = function(arg)
            local v16 = nil

            for _, v17 in ipairs(tbl7) do
                if v17.name == arg then
                    v16 = v17
                    break
                else
                    v16 = nil
                end
            end

            if not v16 then
                ctx.WindUI:Notify({
                    Title = "Ready Animations",
                    Content = "Select an animation first.",
                    Icon = "x",
                    Duration = 2,
                })
                return false
            end

            for _, v17 in ipairs(tbl8) do
                if v17.id == v16.id then
                    ctx.WindUI:Notify({
                        Title = "Animation Already Synced",
                        Content = v16.name,
                        Icon = "info",
                        Duration = 2,
                    })
                    return true
                end
            end

            table.insert(tbl8, { name = v16.name, id = v16.id })
            fn39()
            if fn49() then
                ctx.WindUI:Notify({ Title = "Animation Synced", Content = v16.name, Icon = "check", Duration = 2 })
                return true
            end
            table.remove(tbl8, #tbl8)
            fn39()
            ctx.WindUI:Notify({
                Title = "Selector Error",
                Content = "Respawn and try syncing again.",
                Icon = "x",
                Duration = 2,
            })
            return false
        end

        local function fn50(arg)
            local match = tostring(arg or ""):match("^%s*(.-)%s*$")
            if match == "" then
                return nil
            end
            local num = tonumber(
                match:match("/catalog/(%d+)")
                    or match:match("rbxassetid://(%d+)")
                    or match:match("[?&]id=(%d+)")
                    or match:match("^%d+$")
                    or match:match("(%d%d%d%d%d+)")
            )
            if not num or num <= 0 then
                return nil
            end
            local match2 = match:match("^%s*([^:\r\n]+)%s*:%s*https?://")
            local match3 = match:match("/catalog/%d+/([^?/#]+)")
            match2 = match2 or match3
            match2 = match2 and match2:gsub("%%20", " "):gsub("[_%-]+", " "):match("^%s*(.-)%s*$")

            if not match2 or match2 == "" then
                match2 = "Custom Emote " .. tostring(num)
            end

            return num, match2
        end

        local function fn51(arg)
            local v16, v17 = fn50(arg)

            if not v16 then
                ctx.WindUI:Notify({
                    Title = "Invalid Emote",
                    Content = "Enter a Roblox catalog link or animation ID",
                    Icon = "x",
                    Duration = 2,
                })

                return
            end

            for _, v18 in ipairs(tbl8) do
                if v18.id == v16 then
                    ctx.WindUI:Notify({ Title = "Emote Exists", Content = v18.name, Icon = "info", Duration = 2 })
                    return
                end
            end

            local n3 = 2
            local str2 = v17

            while tbl9[str2] do
                str2 = v17 .. " (" .. n3 .. ")"
                n3 += 1
            end

            local tbl16 = { name = str2, id = v16 }
            table.insert(tbl8, tbl16)
            tbl9[str2] = tbl16
            tbl10[tostring(v16)] = tbl16

            if fn49() then
                ctx.WindUI:Notify({ Title = "Emote Added", Content = str2, Icon = "check", Duration = 2 })
            else
                ctx.WindUI:Notify({
                    Title = "Selector Error",
                    Content = "Respawn and try again",
                    Icon = "x",
                    Duration = 2,
                })
            end
        end

        local function fn52(arg, arg2)
            if type(arg) ~= "table" or table.find(arg, arg2) then
                return false
            end
            table.insert(arg, arg2)
            return true
        end

        local function fn53(arg, arg2)
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            remotes = remotes and remotes:FindFirstChild("Inventory")
            local inventoryDataChanged = remotes and remotes:FindFirstChild("InventoryDataChanged")

            if inventoryDataChanged and inventoryDataChanged:IsA("BindableEvent") then
                pcall(function()
                    inventoryDataChanged:Fire(arg, arg2, 1)
                end)
            end
        end

        local function fn54()
            local emotes = v14 and v14.Emotes
            local owned = v15 and v15.Emotes and v15.Emotes.Owned
            if type(emotes) ~= "table" then
                ctx.WindUI:Notify({
                    Title = "Sync Failed",
                    Content = "MM2 emote database not found",
                    Icon = "x",
                    Duration = 2,
                })
                return
            end
            local n3 = 0

            for k, emote in pairs(emotes) do
                local num = type(emote) == "table" and tonumber(emote.AnimationID)

                if num then
                    local flag9 = false

                    for _, v16 in ipairs(tbl8) do
                        if v16.id == num or v16.gameKey == k then
                            flag9 = true
                            break
                        end
                    end

                    if not flag9 then
                        table.insert(tbl8, {
                            name = "MM2 - " .. tostring(emote.Name or k),
                            id = num,
                            gameKey = k,
                            nativeSelector = false,
                        })

                        n3 += 1
                    end

                    fn52(owned, k)
                end
            end

            fn39()
            fn49()
            fn53("Emotes", "Synced")

            ctx.WindUI:Notify({
                Title = "In-Game Emotes Synced",
                Content = tostring(n3) .. " new emote(s) added",
                Icon = "check",
                Duration = 2,
            })
        end

        local function fn55()
            if not v11 then
                return
            end
            local tbl16 = {}
            table.clear(tbl15)

            for k in pairs(tbl14) do
                local toys = v14 and v14.Toys and v14.Toys[k]
                local flag9 = type(toys) == "table"

                if flag9 then
                    flag9 = tostring(toys.Name or k)
                end

                local v16 = flag9 or k

                if tbl15[v16] and tbl15[v16] ~= k then
                    v16 ..= " [" .. k .. "]"
                end

                tbl15[v16] = k
                table.insert(tbl16, v16)
            end

            table.sort(tbl16)

            if #tbl16 == 0 then
                tbl16 = { "(No synced items)" }
            end

            local str2 = table.concat(tbl16, "\0")
            if str2 == v13 then
                return
            end
            v13 = str2
            local flag9 = false

            if v11.SetValues then
                flag9 = pcall(function()
                    v11:SetValues(tbl16)
                end)
            end

            if not flag9 and v11.Refresh then
                flag9 = pcall(function()
                    v11:Refresh(tbl16)
                end)
            end

            if not flag9 and v11.Update then
                pcall(function()
                    v11:Update(tbl16)
                end)
            end
        end

        local function fn56(arg)
            if not arg or not arg:IsA("Tool") or tbl14[arg.Name] then
                return false
            end
            local clone = arg:Clone()
            clone.Parent = nil
            tbl14[arg.Name] = clone
            table.insert(tbl13.syncedToyOrder, arg.Name)

            while tbl13.maxSyncedToyTemplates < #tbl13.syncedToyOrder do
                local v16 = table.remove(tbl13.syncedToyOrder, 1)
                local v17 = tbl14[v16]

                if v17 then
                    v17:Destroy()
                    tbl14[v16] = nil
                    v13 = nil
                end
            end

            local owned = v15 and v15.Emotes and v15.Emotes.Owned
            fn52(v15 and v15.Toys and v15.Toys.Owned, arg.Name)
            fn52(owned, arg.Name)
            return true
        end

        local function fn57(arg)
            local n3 = 0

            for _, player in ipairs(Players:GetPlayers()) do
                local backpack = player:FindFirstChildOfClass("Backpack")
                backpack = backpack and backpack:FindFirstChild("Toys")

                if backpack then
                    for _, child in ipairs(backpack:GetChildren()) do
                        if fn56(child) then
                            n3 += 1
                        end
                    end
                end
            end

            if n3 > 0 then
                fn55()
                fn53("Toys", "Synced")
            end

            if not arg then
                ctx.WindUI:Notify({
                    Title = "In-Game Items Synced",
                    Content = tostring(n3) .. " new item(s) found",
                    Icon = "check",
                    Duration = 2,
                })
            end
        end

        local function fn58(arg)
            if arg then
                arg = tbl15[arg] or arg
            end

            local v16 = arg and tbl14[arg]
            local backpack = localPlayer:FindFirstChildOfClass("Backpack")
            local humanoid = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")

            if not v16 or not backpack or not humanoid then
                ctx.WindUI:Notify({
                    Title = "Item Unavailable",
                    Content = "Sync items again in a populated server",
                    Icon = "x",
                    Duration = 2,
                })

                return
            end

            local v17 = backpack:FindFirstChild(arg)

            if v17 and v17:GetAttribute("FoxnameSyncedItem") then
                v17:Destroy()
            end

            local character_ = localPlayer.Character and localPlayer.Character:FindFirstChild(arg)

            if character_ and character_:GetAttribute("FoxnameSyncedItem") then
                character_:Destroy()
            end

            local clone = v16:Clone()
            clone:SetAttribute("FoxnameSyncedItem", true)
            clone.Parent = backpack
            humanoid:EquipTool(clone)
        end

        trackConn(Players.DescendantAdded:Connect(function(descendant)
            if
                not flag8
                or not descendant:IsA("Tool")
                or not descendant.Parent
                or descendant.Parent.Name ~= "Toys"
                or not descendant:FindFirstAncestorOfClass("Player")
            then
                return
            end

            if fn56(descendant) then
                fn55()
                fn53("Toys", descendant.Name)
            end
        end))

        trackConn(localPlayer.CharacterAdded:Connect(function(character_)
            v9 = nil

            task.delay(1, function()
                fn41(character_)
                fn49()
            end)
        end))

        task.defer(function()
            fn41(localPlayer.Character)
            fn49()
        end)

        Hub.CleanupSelector = function()
            flag7 = false
            flag8 = false

            if Hub.WallPhaseAssist then
                Hub.WallPhaseAssist.busy = false
            end

            if connection then
                connection:Disconnect()
                connection = nil
            end

            fn43()

            for k, v16 in pairs(tbl14) do
                if v16 then
                    pcall(function()
                        v16:Destroy()
                    end)
                end

                tbl14[k] = nil
            end

            table.clear(tbl15)
            table.clear(tbl13.syncedToyOrder)
            v13 = nil
            local character_ = localPlayer.Character

            for _, v16 in ipairs({ localPlayer:FindFirstChildOfClass("Backpack"), character_ }) do
                if v16 then
                    for _, child in ipairs(v16:GetChildren()) do
                        if child:GetAttribute("FoxnameSyncedItem") then
                            child:Destroy()
                        end
                    end
                end
            end
        end

        budgetYield()
        Hub._uiInitYielding = true
        do
            local wrapMethods = {
                "Toggle",
                "Slider",
                "Dropdown",
                "Button",
                "Input",
                "Paragraph",
                "Keybind",
                "Colorpicker",
                "Divider",
                "Space",
                "Section",
            }
            local wrappedTargets = {}
            local function wrapUIBuilder(obj)
                if type(obj) ~= "table" or wrappedTargets[obj] then
                    return obj
                end
                wrappedTargets[obj] = true
                for _, mName in ipairs(wrapMethods) do
                    local orig = obj[mName]
                    if type(orig) == "function" then
                        obj[mName] = function(self, ...)
                            if Hub._uiInitYielding then
                                budgetYield()
                            end
                            local res = orig(self, ...)
                            if mName == "Section" and type(res) == "table" then
                                wrapUIBuilder(res)
                            end
                            if Hub._uiInitYielding then
                                budgetYield()
                            end
                            return res
                        end
                    end
                end
                return obj
            end
            for _, tabObj in pairs(ctx.Tabs) do
                wrapUIBuilder(tabObj)
            end
        end

        ctx.Tabs.Anims:Dropdown({
            Title = "Ready Animations",
            Values = { "Fake Dead 1", "Fake Dead 2", "Wall Glitch (GLITCH)" },
            Value = name,
            AllowNone = false,
            Callback = function(arg)
                name = tostring(arg or "")
            end,
        })

        ctx.Tabs.Anims:Button({
            Title = "Sync Selected Animation",
            Icon = "download",
            Callback = function()
                Hub.SyncReadySelectorEmote(name)
            end,
        })

        ctx.Tabs.Anims:Divider()

        ctx.Tabs.Anims:Input({
            Title = "Add Custom Emote",
            Type = "Input",
            Desc = "Emote catalog link or id",
            Callback = function(arg)
                str = tostring(arg or "")
            end,
        })

        ctx.Tabs.Anims:Button({
            Title = "Add Custom Emote",
            Callback = function()
                fn51(str)
            end,
        })

        Hub.AutoGunTouchControl = tbl2.General:Toggle({
            Title = "Instant Auto Take Gun (Without Teleporting)",
            Flag = "General_InstantAutoTakeGun",
            Default = false,
            Callback = function(arg)
                if Hub.AutoGunTouchForcedByCoinFarm and not arg then
                    Hub.ShowLockedDialog(
                        "Feature Locked",
                        "Automatically enabled and locked while Coin Farm is active."
                    )
                    if Hub.AutoGunTouchControl and type(Hub.AutoGunTouchControl.Set) == "function" then
                        task.defer(function()
                            Hub.AutoGunTouchControl:Set(true, false, true)
                        end)
                    end
                    return
                end
                Hub.SetAutoGunTouchSource("misc", arg)
            end,
        })

        Hub.SetCoinFarmAutoGunTouch = function(arg)
            if arg then
                if not Hub.AutoGunTouchForcedByCoinFarm then
                    Hub.AutoGunTouchBeforeCoinFarm = Hub.AutoGunTouchSources.misc == true
                end

                Hub.AutoGunTouchForcedByCoinFarm = true
                Hub.SetAutoGunTouchSource("misc", true)
                if Hub.AutoGunTouchControl and type(Hub.AutoGunTouchControl.Set) == "function" then
                    Hub.AutoGunTouchControl:Set(true, false, true)
                end
            else
                if Hub.AutoGunTouchForcedByCoinFarm then
                    Hub.AutoGunTouchForcedByCoinFarm = false
                    Hub.SetAutoGunTouchSource("misc", Hub.AutoGunTouchBeforeCoinFarm)
                    if Hub.AutoGunTouchControl and type(Hub.AutoGunTouchControl.Set) == "function" then
                        Hub.AutoGunTouchControl:Set(Hub.AutoGunTouchBeforeCoinFarm, false, true)
                    end
                end
            end
        end

        tbl2.General:Keybind({
            Title = "Wall Glitch Keybind",
            Flag = "Anims_WallPhaseKeybind",
            Value = "G",
            Callback = function()
                Hub.WallPhaseAssist.Run()
            end,
        })

        tbl2.General:Toggle({
            Title = "Wall Glitch Button",
            Flag = "Anims_WallPhaseButton",
            Default = false,
            Callback = function(arg)
                Hub.TouchButtons.ToggleWallPhaseButton(arg)
            end,
        })

        tbl2.General:Dropdown({
            Title = "Wall Glitch Button Size",
            Flag = "Anims_WallPhaseButtonSize",
            Values = { "Small", "Medium", "Large" },
            Value = Hub.WallPhaseButtonState.size,
            Callback = function(size)
                if Hub.TouchButtons.Sizes[size] then
                    Hub.WallPhaseButtonState.size = size
                    Hub.TouchButtons.ApplySize(Hub.WallPhaseButtonState.button, size, Hub.WallPhaseButtonState.shape)
                end
            end,
        })

        tbl2.General:Dropdown({
            Title = "Wall Glitch Button Shape",
            Flag = "Anims_WallPhaseButtonShape",
            Values = { "Square", "Rectangle" },
            Value = Hub.WallPhaseButtonState.shape,
            Callback = function(arg)
                Hub.WallPhaseButtonState.shape = arg == "Rectangle" and "Rectangle" or "Square"
                Hub.TouchButtons.ApplySize(
                    Hub.WallPhaseButtonState.button,
                    Hub.WallPhaseButtonState.size,
                    Hub.WallPhaseButtonState.shape
                )
                Hub.TouchButtons.UpdateHoldHint(Hub.WallPhaseButtonState, Hub.WallPhaseButtonState.button)
            end,
        })

        tbl2.General:Colorpicker({
            Title = "Wall Glitch Icon Color",
            Flag = "Anims_WallPhaseButtonColor",
            Default = Hub.WallPhaseButtonState.outlineColor,
            Callback = function(outlineColor)
                Hub.WallPhaseButtonState.outlineColor = outlineColor
                Hub.TouchButtons.ApplyAppearance(Hub.WallPhaseButtonState.button, Hub.WallPhaseButtonState)
            end,
        })

        tbl2.General:Toggle({
            Title = "Wall Glitch Button Draggable",
            Flag = "Anims_WallPhaseButtonDraggable",
            Default = Hub.WallPhaseButtonState.draggable,
            Callback = function(arg)
                Hub.WallPhaseButtonState.draggable = arg and true or false
            end,
        })

        budgetYield()

        ctx.Tabs.Anims:Button({
            Title = "Sync In-Game Emotes",
            Callback = function()
                fn54()
            end,
        })

        ctx.Tabs.Anims:Toggle({
            Title = "Auto Sync In-Game Emotes",
            Flag = "Anims_AutoSyncInGameEmotes",
            Default = false,
            Callback = function(arg)
                flag7 = arg and true or false

                if flag7 then
                    task.defer(fn54)
                end
            end,
        })

        v10 = ctx.Tabs.Anims:Dropdown({
            Title = "Play Emote",
            Values = { "None" },
            Value = "None",
            Callback = function(arg)
                fn44(arg)
            end,
        })

        ctx.Tabs.Anims:Slider({
            Title = "Animation Speed",
            Flag = "Anims_AnimationSpeed",
            Value = { Min = 0.1, Max = 3, Default = 1 },
            Step = 0.1,
            Callback = function(arg)
                n2 = tonumber(arg) or 1

                if v9 and v9.IsPlaying then
                    v9:AdjustSpeed(n2)
                end
            end,
        })

        ctx.Tabs.Anims:Divider()

        ctx.Tabs.Anims:Button({
            Title = "Sync In-Game Items",
            Callback = function()
                fn57(false)
            end,
        })

        ctx.Tabs.Anims:Toggle({
            Title = "Auto Sync In-Game Items",
            Flag = "Anims_AutoSyncInGameItems",
            Default = false,
            Callback = function(arg)
                flag8 = arg and true or false

                if flag8 then
                    task.defer(fn57, true)
                end
            end,
        })

        v11 = ctx.Tabs.Anims:Dropdown({
            Title = "In-Game Item",
            Values = { "(No synced items)" },
            Value = nil,
            Callback = function(arg)
                if arg ~= "(No synced items)" then
                    v12 = arg
                end
            end,
        })

        ctx.Tabs.Anims:Button({
            Title = "Equip Selected Item",
            Callback = function()
                fn58(v12)
            end,
        })
    end

    fn37()
end
