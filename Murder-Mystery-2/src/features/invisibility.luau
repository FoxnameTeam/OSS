return function(ctx)
    local Hub = ctx.Hub
    local RunService = ctx.RunService
    local localPlayer = ctx.localPlayer
    do
        local function fn37()
            local v9 = workspace:FindFirstChild(Hub.InvisibilitySeatName)

            if v9 then
                pcall(function()
                    v9:Destroy()
                end)
            end
        end

        local function fn38()
            if Hub.InvisibilityDescAddedConn then
                pcall(function()
                    Hub.InvisibilityDescAddedConn:Disconnect()
                end)

                Hub.InvisibilityDescAddedConn = nil
            end

            if Hub.InvisibilityRefreshConn then
                pcall(function()
                    Hub.InvisibilityRefreshConn:Disconnect()
                end)

                Hub.InvisibilityRefreshConn = nil
            end
        end

        local function fn39(arg, transparency)
            if not arg then
                return
            end

            for _, descendant in ipairs(arg:GetDescendants()) do
                if descendant:IsA("BasePart") then
                    if descendant.Name ~= "HumanoidRootPart" then
                        descendant.Transparency = transparency
                    end

                    descendant.LocalTransparencyModifier = transparency
                elseif descendant:IsA("Decal") or descendant:IsA("Texture") then
                    descendant.Transparency = transparency
                end
            end
        end

        local function fn40(arg)
            if not arg or not arg.Parent then
                return false
            end
            local humanoidRootPart = arg:FindFirstChild("HumanoidRootPart") or arg:WaitForChild("HumanoidRootPart", 3)
            if not humanoidRootPart then
                return false
            end
            fn39(arg, Hub.InvisibilityTransparency)
            local cFrame = humanoidRootPart.CFrame

            pcall(function()
                arg:MoveTo(Hub.InvisibilitySeatTeleportPosition)
            end)

            task.wait(0.05)
            local humanoidRootPart2 = arg:FindFirstChild("HumanoidRootPart")

            if not humanoidRootPart2 or humanoidRootPart2.Position.Y < -50 then
                pcall(function()
                    arg:MoveTo(cFrame.Position)
                end)

                fn39(arg, 0)
                return false
            end

            fn37()
            local seat = Instance.new("Seat")
            seat.Name = Hub.InvisibilitySeatName
            seat.Transparency = 1
            seat.CanCollide = false
            seat.Anchored = false
            seat.Position = Hub.InvisibilitySeatTeleportPosition
            seat.Parent = workspace
            local torso = arg:FindFirstChild("Torso") or arg:FindFirstChild("UpperTorso")
            if not torso then
                seat:Destroy()
                return false
            end
            local weld = Instance.new("Weld")
            weld.Part0 = seat
            weld.Part1 = torso
            weld.Parent = seat
            local weld2 = Instance.new("Weld")
            weld2.Part0 = seat
            weld2.Part1 = humanoidRootPart
            weld2.Parent = seat
            task.wait()

            pcall(function()
                seat.CFrame = cFrame
            end)

            return true
        end

        local function fn41()
            Hub.InvisibilityEnabled = false
            fn38()
            fn37()
            fn39(localPlayer.Character, 0)
        end

        local function fn42(arg)
            fn38()
            if not arg or not arg.Parent then
                return
            end
            fn39(arg, Hub.InvisibilityTransparency)

            Hub.InvisibilityDescAddedConn = arg.DescendantAdded:Connect(function(descendant)
                if not Hub.InvisibilityEnabled then
                    return
                end

                if descendant:IsA("BasePart") then
                    if descendant.Name ~= "HumanoidRootPart" then
                        descendant.Transparency = Hub.InvisibilityTransparency
                    end

                    descendant.LocalTransparencyModifier = Hub.InvisibilityTransparency
                elseif descendant:IsA("Decal") or descendant:IsA("Texture") then
                    descendant.Transparency = Hub.InvisibilityTransparency
                end
            end)

            local n2 = 0

            Hub.InvisibilityRefreshConn = RunService.Heartbeat:Connect(function()
                if not Hub.InvisibilityEnabled then
                    return
                end
                local character_ = localPlayer.Character
                if not character_ or character_ ~= arg then
                    return
                end
                local now = tick()
                if now < n2 then
                    return
                end
                n2 = now + 0.2
                fn39(character_, Hub.InvisibilityTransparency)
            end)
        end

        ctx.fn35 = function()
            local character_ = localPlayer.Character or localPlayer.CharacterAdded:Wait()

            if not fn40(character_) then
                Hub.InvisibilityEnabled = false

                ctx.WindUI:Notify({
                    Title = "Invisibility",
                    Content = "Invisibility failed on this spawn.",
                    Icon = "x",
                    Duration = 2,
                })

                fn38()
                return
            end

            fn42(character_)
        end

        ctx.fn36 = function(arg)
            if arg == Hub.InvisibilityEnabled then
                return
            end
            Hub.InvisibilityEnabled = arg and true or false

            if Hub.InvisibilityEnabled then
                ctx.fn35()
            else
                fn41()
            end
        end
    end
end
