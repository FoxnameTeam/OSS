return function(ctx)
    local Hub = ctx.Hub
    local ReplicatedStorage = ctx.ReplicatedStorage
    local TweenService = ctx.TweenService
    local budgetYield = ctx.budgetYield
    local localPlayer = ctx.localPlayer
    local safeRequire = ctx.safeRequire
    do
        local function fn38()
            local folder = Hub.BulletTracer.folder
            Hub.BulletTracer.folder = nil

            if folder and folder.Parent then
                folder:Destroy()
            end
        end

        local function fn39(arg, arg2)
            local bulletTracer = Hub.BulletTracer
            if not bulletTracer.enabled or not ctx.foxnameMM2Runtime.alive then
                return
            end
            local position = typeof(arg) == "CFrame" and arg.Position
                or typeof(arg) == "Vector3" and arg
                or typeof(arg) == "Instance" and arg:IsA("Attachment") and arg.WorldPosition

            if not position then
                position = typeof(arg) == "Instance" and arg:IsA("BasePart") and arg.Position
            end

            position = position or nil
            local position2 = typeof(arg2) == "CFrame" and arg2.Position
                or typeof(arg2) == "Vector3" and arg2
                or typeof(arg2) == "Instance" and arg2:IsA("BasePart") and arg2.Position
                or nil
            if not position or not position2 then
                return
            end
            local n2 = position2 - position
            if n2.Magnitude < 0.05 then
                return
            end
            local raycastParams = RaycastParams.new()
            raycastParams.FilterType = Enum.RaycastFilterType.Exclude
            raycastParams.FilterDescendantsInstances = localPlayer.Character and { localPlayer.Character } or {}
            local hit = workspace:Raycast(position, n2, raycastParams)

            if hit then
                position2 = hit.Position
            end

            local magnitude = (position2 - position).Magnitude
            if magnitude < 0.05 then
                return
            end
            local folder = bulletTracer.folder

            if not folder or not folder.Parent then
                folder = Instance.new("Folder")
                folder.Name = "FoxnameLocalBulletTracers_" .. ctx.sessionId
                folder.Parent = workspace
                bulletTracer.folder = folder
            end

            local part = Instance.new("Part")
            part.Name = "LocalShotTracer"
            part.Anchored = true
            part.CanCollide = false
            part.CanTouch = false
            part.CanQuery = false
            part.CastShadow = false
            part.Material = Enum.Material.Neon
            part.Color = bulletTracer.color
            part.Transparency = 0.05
            part.Size = Vector3.new(0.35, 0.35, magnitude)
            part.CFrame = CFrame.lookAt(position:Lerp(position2, 0.5), position2)
            part.Parent = folder
            local n3 = math.clamp(tonumber(bulletTracer.duration) or 0.35, 0.05, 3)
            local tween = TweenService:Create(
                part,
                TweenInfo.new(n3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { Transparency = 1 }
            )
            tween:Play()

            task.delay(n3 + 0.05, function()
                pcall(function()
                    tween:Destroy()
                end)

                if part.Parent then
                    part:Destroy()
                end
            end)
        end

        local function fn40(arg, arg2, arg3)
            local character_ = localPlayer.Character
            if not character_ or not Hub.BulletTracer.enabled then
                return
            end

            if not (arg and arg:IsDescendantOf(character_) or character_:FindFirstChild("Gun") ~= nil) then
                return
            end
            local now = os.clock()
            local bulletTracer = Hub.BulletTracer
            if now - bulletTracer.lastDrawAt < bulletTracer.shotCooldown then
                return
            end
            bulletTracer.lastDrawAt = now
            fn39(arg2, arg3)
        end

        pcall(function()
            local weaponEvents = ReplicatedStorage:WaitForChild("WeaponEvents", 3)
            weaponEvents = weaponEvents and weaponEvents:WaitForChild("GunBeam", 3)

            if weaponEvents and weaponEvents:IsA("RemoteEvent") then
                weaponEvents.OnClientEvent:Connect(function(arg, arg2, arg3)
                    fn40(arg, arg2, arg3)
                end)
            end
        end)

        pcall(function()
            local clientServices = ReplicatedStorage:WaitForChild("ClientServices", 3)
            clientServices = clientServices and clientServices:WaitForChild("WeaponService", 3)

            if clientServices then
                local gunFired = clientServices:FindFirstChild("GunFired") or clientServices:WaitForChild("GunFired", 1)
                if not gunFired then
                    local module = safeRequire(clientServices)
                    gunFired = type(module) == "table" and module.GunFired or nil
                end

                if gunFired and gunFired.OnClientEvent then
                    gunFired.OnClientEvent:Connect(function(arg, arg2, arg3)
                        fn40(arg, arg2, arg3)
                    end)
                end
            end
        end)

        budgetYield()

        ctx.Tabs.ESP:Toggle({
            Title = "Player ESP",
            Flag = "ESP_Player",
            Callback = function(playerESP)
                Hub.PlayerESP = playerESP
            end,
        })

        ctx.Tabs.ESP:Dropdown({
            Title = "Player ESP Style",
            Flag = "ESP_PlayerStyle",
            Values = { "Filled", "Outline" },
            Value = "Filled",
            Callback = function(playerESPStyle)
                if playerESPStyle == "Filled" or playerESPStyle == "Outline" then
                    Hub.PlayerESPStyle = playerESPStyle
                end
            end,
        })

        ctx.Tabs.ESP:Colorpicker({
            Title = "Player ESP Color",
            Flag = "ESP_PlayerColor",
            Default = Hub.ESPColors.Innocent,
            Callback = function(color)
                if typeof(color) == "Color3" then
                    Hub.ESPColors.Innocent = color
                    Hub.PlayerESPColor = color
                end
            end,
        })

        ctx.Tabs.ESP:Colorpicker({
            Title = "Murderer ESP Color",
            Flag = "ESP_MurdererColor",
            Default = Hub.ESPColors.Murderer,
            Callback = function(color)
                if typeof(color) == "Color3" then
                    Hub.ESPColors.Murderer = color
                end
            end,
        })

        ctx.Tabs.ESP:Colorpicker({
            Title = "Sheriff ESP Color",
            Flag = "ESP_SheriffColor",
            Default = Hub.ESPColors.Sheriff,
            Callback = function(color)
                if typeof(color) == "Color3" then
                    Hub.ESPColors.Sheriff = color
                end
            end,
        })

        ctx.Tabs.ESP:Colorpicker({
            Title = "Zombie ESP Color",
            Flag = "ESP_ZombieColor",
            Default = Hub.ESPColors.Zombie,
            Callback = function(color)
                if typeof(color) == "Color3" then
                    Hub.ESPColors.Zombie = color
                end
            end,
        })

        ctx.Tabs.ESP:Toggle({
            Title = "Line ESP",
            Flag = "ESP_Line",
            Callback = function(lineESP)
                Hub.LineESP = lineESP
            end,
        })

        ctx.Tabs.ESP:Toggle({
            Title = "Nametag ESP",
            Flag = "ESP_Nametag",
            Callback = function(nametagESP)
                Hub.NametagESP = nametagESP
            end,
        })

        ctx.Tabs.ESP:Toggle({
            Title = "Gun ESP",
            Flag = "ESP_Gun",
            Callback = function(gunESP)
                Hub.GunESP = gunESP
            end,
        })

        ctx.Tabs.ESP:Toggle({
            Title = "Bullet Tracer",
            Desc = "Draws a neon line for your own Sheriff/Hero shots only.",
            Flag = "ESP_BulletTracer",
            Default = false,
            Callback = function(arg)
                Hub.BulletTracer.enabled = arg and true or false

                if not Hub.BulletTracer.enabled then
                    fn38()
                end
            end,
        })
    end

    ctx.Tabs.ESP:Colorpicker({
        Title = "Bullet Tracer Color",
        Flag = "ESP_BulletTracerColor",
        Default = Hub.BulletTracer.color,
        Callback = function(color)
            if typeof(color) == "Color3" then
                Hub.BulletTracer.color = color
            end
        end,
    })

    ctx.Tabs.ESP:Slider({
        Title = "Bullet Tracer Duration",
        Flag = "ESP_BulletTracerDuration",
        Value = { Min = 1, Max = 5, Default = Hub.BulletTracer.duration },
        Step = 0.5,
        Callback = function(arg)
            Hub.BulletTracer.duration = math.clamp(tonumber(arg) or 1, 1, 5)
        end,
    })

    budgetYield()

    ctx.Tabs.ESP:Toggle({ Title = "Coin ESP", Flag = "ESP_Coin", Default = false, Callback = ctx.fn34 })

    ctx.Tabs.ESP:Toggle({
        Title = "360 ESP",
        Desc = "Shows off-screen arrows for the Murderer, Sheriff and dropped gun.",
        Flag = "ESP_360",
        Callback = function(arg)
            Hub.ESP360 = arg and true or false
        end,
    })

    ctx.Tabs.ESP:Toggle({
        Title = "Dropped Gun Notify",
        Flag = "ESP_DroppedGunNotify",
        Callback = function(arg)
            Hub.DroppedGunNotify = arg and true or false

            if Hub.DroppedGunNotify then
                for k in pairs(Hub.GunESPTable) do
                    ctx.fn33(k)
                end
            end
        end,
    })

    Hub.TouchButtons.XRayToggleControl = ctx.Tabs.ESP:Toggle({
        Title = "XRay",
        Flag = "ESP_XRay",
        Callback = function(arg)
            Hub.TouchButtons.SetXRayEnabled(arg, false)
        end,
    })

    Hub.TouchButtons.XRayKeybindControl = ctx.Tabs.ESP:Keybind({
        Title = "XRay Keybind",
        Flag = "ESP_XRayKeybind",
        Value = "V",
        Callback = function()
            Hub.TouchButtons.SetXRayEnabled(not Hub.XRayEnabled, true)
        end,
    })

    ctx.Tabs.ESP:Toggle({
        Title = "XRay Button",
        Flag = "ESP_XRayButton",
        Default = false,
        Callback = function(arg)
            Hub.TouchButtons.ToggleXRayButton(arg)
        end,
    })

    ctx.Tabs.ESP:Dropdown({
        Title = "XRay Button Size",
        Flag = "ESP_XRayButtonSize",
        Values = { "Small", "Medium", "Large" },
        Value = Hub.XRayButtonState.size,
        Callback = function(size)
            if Hub.TouchButtons.Sizes[size] then
                Hub.XRayButtonState.size = size
                Hub.TouchButtons.ApplySize(Hub.XRayButtonState.button, size, Hub.XRayButtonState.shape)
            end
        end,
    })

    ctx.Tabs.ESP:Dropdown({
        Title = "XRay Button Shape",
        Flag = "ESP_XRayButtonShape",
        Values = { "Square", "Rectangle" },
        Value = Hub.XRayButtonState.shape,
        Callback = function(arg)
            Hub.XRayButtonState.shape = arg == "Rectangle" and "Rectangle" or "Square"
            Hub.TouchButtons.ApplySize(Hub.XRayButtonState.button, Hub.XRayButtonState.size, Hub.XRayButtonState.shape)
            Hub.TouchButtons.UpdateHoldHint(Hub.XRayButtonState, Hub.XRayButtonState.button)
        end,
    })

    ctx.Tabs.ESP:Colorpicker({
        Title = "XRay Icon Color",
        Flag = "ESP_XRayButtonColor",
        Default = Hub.XRayButtonState.outlineColor or Hub.TouchButtons.Theme.accentColor,
        Callback = function(outlineColor)
            Hub.XRayButtonState.outlineColor = outlineColor
            Hub.TouchButtons.ApplyAppearance(Hub.XRayButtonState.button, Hub.XRayButtonState)
        end,
    })

    ctx.Tabs.ESP:Toggle({
        Title = "XRay Button Draggable",
        Flag = "ESP_XRayButtonDraggable",
        Default = Hub.XRayButtonState.draggable,
        Callback = function(arg)
            Hub.XRayButtonState.draggable = arg and true or false
        end,
    })
end
