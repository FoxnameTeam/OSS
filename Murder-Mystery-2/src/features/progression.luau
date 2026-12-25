return function(ctx)
    local Hub = ctx.Hub
    local ReplicatedStorage = ctx.ReplicatedStorage
    local RunService = ctx.RunService
    local fireConnectionsSafely = ctx.fireConnectionsSafely
    local localPlayer = ctx.localPlayer
    local safeRequire = ctx.safeRequire
    Hub.AutoPrestige.GetData = function(arg)
        local now = os.clock()
        local flag7 = arg or not Hub.AutoPrestige.profile
        local flag8

        if flag7 then
            flag8 = flag7
        else
            flag8 = now - (Hub.AutoPrestige.profileRefreshedAt or 0) >= 1
        end

        if flag8 then
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            remotes = remotes and remotes:FindFirstChild("Inventory")
            local getProfileData = remotes and remotes:FindFirstChild("GetProfileData")

            if getProfileData and getProfileData:IsA("RemoteFunction") then
                local ok, profile = pcall(function()
                    return getProfileData:InvokeServer(localPlayer.Name)
                end)

                if ok and type(profile) == "table" then
                    Hub.AutoPrestige.profile = profile
                    Hub.AutoPrestige.profileRefreshedAt = now
                end
            end
        end

        if not Hub.AutoPrestige.profile then
            local profile = safeRequire(ReplicatedStorage.Modules.ProfileData)

            if type(profile) == "table" then
                Hub.AutoPrestige.profile = profile
                Hub.AutoPrestige.profileRefreshedAt = now
            end
        end

        if not Hub.AutoPrestige.levelModule then
            local levelModule = safeRequire(ReplicatedStorage.Modules.LevelModule)

            if type(levelModule) == "table" then
                Hub.AutoPrestige.levelModule = levelModule
            end
        end

        return Hub.AutoPrestige.profile, Hub.AutoPrestige.levelModule
    end

    Hub.AutoPrestige.SetControl = function(arg)
        local control = Hub.AutoPrestige.control

        if control and type(control.Set) == "function" then
            pcall(function()
                control:Set(arg)
            end)
        end
    end

    Hub.AutoPrestige.GetLevelFromXP = function(xp)
        local totalXP = tonumber(xp) or 0
        if totalXP >= 1237500 then
            return 100
        end
        if totalXP < 2450 then
            return 1
        end
        local level = 1
        for i = 2, 100 do
            local req = (1000 + 225 * i) * i - 225 * (i * (0.5 * (i - 1)))
            if totalXP < req then
                break
            end
            level = i
        end
        return level
    end

    Hub.AutoPrestige.Request = function()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        remotes = remotes and remotes:FindFirstChild("Inventory")
        remotes = remotes and remotes:FindFirstChild("Prestige")
        if remotes and remotes:IsA("RemoteEvent") then
            remotes:FireServer()
            local playerGui = localPlayer:FindFirstChild("PlayerGui")
            local mainGui = playerGui and playerGui:FindFirstChild("MainGUI")
            local gameGui = mainGui and mainGui:FindFirstChild("Game")
            local prestigeGui = gameGui and gameGui:FindFirstChild("Prestige")
            if prestigeGui and prestigeGui:IsA("GuiObject") then
                prestigeGui.Visible = false
            end
            return true
        end
        return false
    end

    Hub.AutoPrestige.Check = function()
        if not Hub.AutoPrestige.enabled then
            return false
        end
        local profile, levelMod = Hub.AutoPrestige.GetData(true)
        local attrPrestige = tonumber(localPlayer:GetAttribute("Prestige"))
        local profPrestige = type(profile) == "table" and tonumber(profile.Prestige) or nil
        local lastKnownPrestige = math.max(attrPrestige or 0, profPrestige or 0)

        local xp = (type(profile) == "table" and tonumber(profile.NewXP)) or tonumber(localPlayer:GetAttribute("XP"))
        local level = nil
        if xp ~= nil then
            if type(levelMod) == "table" and type(levelMod.GetLevel) == "function" then
                local okLvl, resLvl = pcall(levelMod.GetLevel, xp)
                if okLvl then
                    level = tonumber(resLvl)
                end
            end
            level = level or Hub.AutoPrestige.GetLevelFromXP(xp)
        end
        if not level then
            local pg = localPlayer:FindFirstChildOfClass("PlayerGui")
            local gameGui = pg and pg:FindFirstChild("MainGUI")
            gameGui = gameGui and gameGui:FindFirstChild("Game")
            local lvlFrame = gameGui and (gameGui:FindFirstChild("TabletLevel") or gameGui:FindFirstChild("Level"))
            local lvlText = lvlFrame and lvlFrame:FindFirstChild("LevelText")
            if lvlText and lvlText:IsA("TextLabel") then
                level = tonumber(tostring(lvlText.Text):match("%d+"))
            end
        end
        level = level or tonumber(localPlayer:GetAttribute("Level")) or 1

        local prevPrestige = tonumber(Hub.AutoPrestige.lastKnownPrestige)
        Hub.AutoPrestige.lastKnownPrestige = lastKnownPrestige

        if prevPrestige and lastKnownPrestige > prevPrestige then
            Hub.AutoPrestige.waitingForServer = false
            Hub.AutoPrestige.requestedPrestige = nil
        end

        if lastKnownPrestige >= 10 then
            Hub.AutoPrestige.enabled = false
            Hub.AutoPrestige.waitingForServer = false
            Hub.AutoPrestige.requestedPrestige = nil
            Hub.AutoPrestige.SetControl(false)

            ctx.WindUI:Notify({
                Title = "Auto Prestige",
                Content = "Maximum prestige reached (X)",
                Icon = "crown",
                Duration = 3,
            })

            return false
        end

        if Hub.AutoPrestige.waitingForServer then
            local timedOut = os.clock() - (Hub.AutoPrestige.lastRequestAt or 0) >= 15
            if
                not (
                    timedOut
                    or lastKnownPrestige > (tonumber(Hub.AutoPrestige.requestedPrestige) or lastKnownPrestige)
                    or level < 100
                )
            then
                return false
            end
            Hub.AutoPrestige.waitingForServer = false
            Hub.AutoPrestige.requestedPrestige = nil
        end

        if level < 100 or os.clock() - (Hub.AutoPrestige.lastRequestAt or 0) < 15 then
            return false
        end
        Hub.AutoPrestige.waitingForServer = true
        Hub.AutoPrestige.requestedPrestige = lastKnownPrestige
        Hub.AutoPrestige.lastRequestAt = os.clock()

        if not Hub.AutoPrestige.Request() then
            Hub.AutoPrestige.waitingForServer = false
            Hub.AutoPrestige.requestedPrestige = nil
            return false
        end

        ctx.WindUI:Notify({
            Title = "Auto Prestige",
            Content = "Prestige " .. tostring(lastKnownPrestige + 1) .. " requested",
            Icon = "crown",
            Duration = 2.5,
        })

        return true
    end

    Hub.AutoPrestige.SetEnabled = function(arg)
        Hub.AutoPrestige.enabled = arg and true or false

        if not Hub.AutoPrestige.enabled then
            Hub.AutoPrestige.waitingForServer = false
            Hub.AutoPrestige.requestedPrestige = nil
            return
        end

        task.defer(Hub.AutoPrestige.Check)
    end

    Hub.AutoPrestige.Init = function()
        if Hub.AutoPrestige.connection then
            return
        end
        local updateData2 = ReplicatedStorage:FindFirstChild("UpdateData2")

        if updateData2 and updateData2:IsA("RemoteEvent") then
            Hub.AutoPrestige.connection = updateData2.OnClientEvent:Connect(function()
                task.defer(function()
                    RunService.Heartbeat:Wait()
                    Hub.AutoPrestige.GetData(true)

                    if Hub.CoinFarm.enabled and type(Hub.CoinFarm.SyncEarnedXP) == "function" then
                        Hub.CoinFarm.SyncEarnedXP()
                    end

                    if Hub.AutoPrestige.enabled then
                        Hub.AutoPrestige.Check()
                    end
                end)
            end)
        end
    end

    Hub.AutoPrestige.Destroy = function()
        Hub.AutoPrestige.enabled = false
        Hub.AutoPrestige.waitingForServer = false
        Hub.AutoPrestige.requestedPrestige = nil

        if Hub.AutoPrestige.connection then
            Hub.AutoPrestige.connection:Disconnect()
            Hub.AutoPrestige.connection = nil
        end
    end

    Hub.AutoPrestige.Init()

    task.spawn(function()
        while ctx.foxnameMM2Runtime.alive and not ctx.isTerminated do
            if Hub.AutoPrestige.enabled then
                pcall(Hub.AutoPrestige.Check)
            end

            task.wait(2)
        end
    end)

    Hub.AutoClaimReward.FireButton = function(btn)
        if not btn or not btn:IsA("GuiButton") then
            return false
        end
        return fireConnectionsSafely(btn, { btn.Activated, btn.MouseButton1Click })
    end

    Hub.AutoClaimReward.Check = function()
        if not Hub.AutoClaimReward.enabled then
            return false
        end

        local playerGui = localPlayer:FindFirstChild("PlayerGui")
        if not playerGui then
            return false
        end

        local claimed = false
        local crossPlatform = playerGui:FindFirstChild("CrossPlatform")
        local newItem = crossPlatform and crossPlatform:FindFirstChild("NewItem")
        local medium = newItem and newItem:FindFirstChild("Medium")

        if medium and medium.Visible then
            local container = medium:FindFirstChild("Container")
            local claimBtn = container and container:FindFirstChild("Claim")
            local attempts = 0

            while medium.Visible and claimBtn and attempts < 10 do
                attempts += 1
                if Hub.AutoClaimReward.FireButton(claimBtn) then
                    claimed = true
                end
                task.wait(0.1)
            end
        end

        local mainGui = playerGui:FindFirstChild("MainGUI")
        local gameFrame = mainGui and mainGui:FindFirstChild("Game")
        local legacyNewItem = gameFrame and gameFrame:FindFirstChild("NewItem")

        if legacyNewItem and legacyNewItem.Visible then
            local container = legacyNewItem:FindFirstChild("Container")
            local claimBtn = container and container:FindFirstChild("Claim")

            if claimBtn and Hub.AutoClaimReward.FireButton(claimBtn) then
                claimed = true
            end
        end

        return claimed
    end

    Hub.AutoClaimReward.SetEnabled = function(enabled)
        Hub.AutoClaimReward.enabled = enabled and true or false

        if Hub.AutoClaimReward.enabled then
            task.defer(Hub.AutoClaimReward.Check)
        end
    end

    Hub.AutoClaimReward.Init = function()
        if Hub.AutoClaimReward.connection then
            return
        end

        local playerGui = localPlayer:FindFirstChild("PlayerGui")
        local crossPlatform = playerGui and playerGui:FindFirstChild("CrossPlatform")
        local newItem = crossPlatform and crossPlatform:FindFirstChild("NewItem")
        local medium = newItem and newItem:FindFirstChild("Medium")

        if medium then
            Hub.AutoClaimReward.connection = medium:GetPropertyChangedSignal("Visible"):Connect(function()
                if medium.Visible and Hub.AutoClaimReward.enabled then
                    task.defer(Hub.AutoClaimReward.Check)
                end
            end)
        end
    end

    Hub.AutoClaimReward.Destroy = function()
        Hub.AutoClaimReward.enabled = false

        if Hub.AutoClaimReward.connection then
            Hub.AutoClaimReward.connection:Disconnect()
            Hub.AutoClaimReward.connection = nil
        end
    end

    Hub.AutoClaimReward.Init()

    task.spawn(function()
        while ctx.foxnameMM2Runtime.alive and not ctx.isTerminated do
            if Hub.AutoClaimReward.enabled then
                if not Hub.AutoClaimReward.connection then
                    pcall(Hub.AutoClaimReward.Init)
                end

                pcall(Hub.AutoClaimReward.Check)
            end

            task.wait(0.5)
        end
    end)
end
