return function(ctx)
    local Hub = ctx.Hub
    local Players = ctx.Players
    local ReplicatedStorage = ctx.ReplicatedStorage
    local RunService = ctx.RunService
    local budgetYield = ctx.budgetYield
    local localPlayer = ctx.localPlayer
    do
        local SoundService = game:GetService("SoundService")
        local playSong = ReplicatedStorage:FindFirstChild("Remotes")
            and ReplicatedStorage.Remotes:FindFirstChild("Inventory")
            and ReplicatedStorage.Remotes.Inventory:FindFirstChild("PlaySong")
        local str = "Server (FE)"
        local str2 = ""
        local n2 = 50
        local looped = false
        local sound = nil
        local flag7 = false
        local obj = setmetatable({}, { __mode = "k" })
        local connection = nil
        local connection2 = nil

        local function fn38(arg)
            if not arg or not arg:IsA("Sound") or arg == sound then
                return false
            end

            for _, player in ipairs(Players:GetPlayers()) do
                local character_ = player ~= localPlayer and player.Character or nil

                if character_ and arg:IsDescendantOf(character_) then
                    while arg and arg ~= character_ do
                        local str3 = arg.Name:lower()
                        if str3:find("radio", 1, true) or str3:find("boombox", 1, true) then
                            return true
                        end
                        arg = arg.Parent
                    end

                    return false
                end
            end

            return false
        end

        local function fn39(arg)
            local v9 = obj[arg]
            if not v9 then
                return
            end

            if v9.connection then
                v9.connection:Disconnect()
            end

            if arg and arg.Parent then
                pcall(function()
                    arg.Volume = v9.volume
                end)
            end

            obj[arg] = nil
        end

        local function fn40(descendant)
            if not flag7 or not fn38(descendant) or obj[descendant] then
                return
            end

            obj[descendant] = {
                volume = descendant.Volume,
                connection = descendant:GetPropertyChangedSignal("Volume"):Connect(function()
                    if flag7 and descendant.Parent and descendant.Volume ~= 0 then
                        task.defer(function()
                            if flag7 and descendant.Parent and descendant.Volume ~= 0 then
                                descendant.Volume = 0
                            end
                        end)
                    end
                end),
            }

            descendant.Volume = 0
        end

        local function fn41(arg)
            flag7 = arg and true or false

            if not flag7 then
                if connection then
                    connection:Disconnect()
                    connection = nil
                end

                if connection2 then
                    connection2:Disconnect()
                    connection2 = nil
                end

                for k in pairs(obj) do
                    fn39(k)
                end

                return
            end

            if not connection then
                connection = workspace.DescendantAdded:Connect(fn40)
            end

            if not connection2 then
                connection2 = workspace.DescendantRemoving:Connect(function(descendant)
                    if obj[descendant] then
                        fn39(descendant)
                    end
                end)
            end

            task.spawn(function()
                for i, descendant in ipairs(workspace:GetDescendants()) do
                    if flag7 then
                        if descendant:IsA("Sound") then
                            fn40(descendant)
                        end

                        if i % 250 == 0 then
                            RunService.Heartbeat:Wait()
                        end

                        continue
                    end

                    break
                end
            end)
        end

        local function fn42()
            if sound and sound.Parent then
                return sound
            end
            local foxnameLocalRadio = SoundService:FindFirstChild("FoxnameLocalRadio")

            if foxnameLocalRadio then
                foxnameLocalRadio:Destroy()
            end

            sound = Instance.new("Sound")
            sound.Name = "FoxnameLocalRadio"
            sound.Volume = n2 / 100
            sound.Looped = looped
            sound.Parent = SoundService
            return sound
        end

        local function fn43(arg)
            local match = tostring(arg or ""):match("(%d+)")
            if not match or tonumber(match) == 0 then
                return nil
            end
            return match
        end

        local function fn44(arg)
            local v9 = fn42()
            v9:Stop()
            v9.SoundId = "rbxassetid://" .. arg
            v9.TimePosition = 0
            v9:Play()
        end

        local function fn45()
            local v9 = fn43(str2)

            if not v9 then
                ctx.WindUI:Notify({
                    Title = "Radio",
                    Content = "Enter a valid Roblox audio ID.",
                    Icon = "triangle-alert",
                    Duration = 3,
                })

                return
            end

            if str == "Server (FE)" then
                if localPlayer:GetAttribute("Radio") and playSong and playSong:IsA("RemoteEvent") then
                    playSong:FireServer("https://www.roblox.com/asset/?id=" .. v9)

                    ctx.WindUI:Notify({
                        Title = "FE Radio",
                        Content = "Playing through MM2's server radio.",
                        Icon = "radio",
                        Duration = 3,
                    })

                    return
                end

                fn44(v9)

                ctx.WindUI:Notify({
                    Title = "Radio",
                    Content = "MM2 Radio access was not detected. Playing locally instead.",
                    Icon = "headphones",
                    Duration = 4,
                })

                return
            end

            fn44(v9)
        end

        local function fn46()
            if sound then
                sound:Stop()
                sound.SoundId = ""
            end

            if
                str == "Server (FE)"
                and localPlayer:GetAttribute("Radio")
                and playSong
                and playSong:IsA("RemoteEvent")
            then
                playSong:FireServer("")
            end
        end

        budgetYield()

        ctx.Tabs.Radio:Paragraph({
            Title = "FE Radio",
            Desc = "Server (FE) uses MM2's replicated radio and requires Radio access. Local mode is heard only by you.",
            Image = "radio",
            ImageSize = 34,
        })

        ctx.Tabs.Radio:Input({
            Title = "Audio ID",
            Type = "Input",
            Placeholder = "Enter a Roblox audio ID",
            ClearTextOnFocus = false,
            Callback = function(arg)
                str2 = tostring(arg or "")
            end,
        })

        ctx.Tabs.Radio:Dropdown({
            Title = "Radio Mode",
            Flag = "Radio_Mode",
            Values = { "Server (FE)", "Local" },
            Value = "Server (FE)",
            Callback = function(arg)
                if arg == "Server (FE)" or arg == "Local" then
                    fn46()
                    str = arg
                end
            end,
        })

        budgetYield()

        ctx.Tabs.Radio:Slider({
            Title = "Local Volume",
            Flag = "Radio_LocalVolume",
            Value = { Min = 0, Max = 100, Default = 50 },
            Step = 1,
            Callback = function(arg)
                n2 = math.clamp(tonumber(arg) or 50, 0, 100)

                if sound then
                    sound.Volume = n2 / 100
                end
            end,
        })

        ctx.Tabs.Radio:Toggle({
            Title = "Loop Local Radio",
            Flag = "Radio_LocalLoop",
            Default = false,
            Callback = function(arg)
                looped = arg and true or false

                if sound then
                    sound.Looped = looped
                end
            end,
        })

        ctx.Tabs.Radio:Toggle({
            Title = "Mute Other Players' Radios",
            Flag = "Radio_MuteOthers",
            Default = false,
            Callback = fn41,
        })

        ctx.Tabs.Radio:Button({ Title = "Play Radio", Icon = "play", Callback = fn45 })
        ctx.Tabs.Radio:Button({ Title = "Stop Radio", Icon = "square", Callback = fn46 })

        Hub.CleanupRadio = function()
            fn41(false)

            if sound then
                sound:Destroy()
                sound = nil
            end
        end
    end
end
