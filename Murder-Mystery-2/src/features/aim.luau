return function(ctx)
    local Hub = ctx.Hub
    local RunService = ctx.RunService
    local UserInputService = ctx.UserInputService
    local budgetYield = ctx.budgetYield
    local ensureNamecallHook = ctx.ensureNamecallHook
    local localPlayer = ctx.localPlayer
    local namecallHandlers = ctx.namecallHandlers
    local function fn40()
        local v9 = nil
        local v10 = nil

        local tbl7 = {
            target = nil,
            player = nil,
            character = nil,
            lastFOV = nil,
            lastFOVColorAt = 0,
            rayParams = RaycastParams.new(),
            rayFilterCharacter = nil,
        }

        local str = "Foxname_MM2_Aim_" .. ctx.sessionId
        local flag7 = false

        local fovDrawingImmediate = type(DrawingImmediate) == "table"
            and type(DrawingImmediate.GetPaint) == "function"
            and type(DrawingImmediate.Circle) == "function"
        local fovDrawingCircle = nil

        if fovDrawingImmediate then
            local okPaint = pcall(function()
                local paintSignal = DrawingImmediate.GetPaint(20)
                assert(paintSignal and type(paintSignal.Connect) == "function", "missing GetPaint.Connect")
                paintSignal:Connect(function()
                    if not ctx.foxnameMM2Runtime.alive or ctx.isTerminated then
                        return
                    end
                    if Hub.AimEnabled and not Hub.HideFOV then
                        local center = ctx.currentCamera.ViewportSize / 2
                        local color = Color3.fromHSV(os.clock() * 0.35 % 1, 1, 1)
                        DrawingImmediate.Circle(center, Hub.FOV, color, 1, 64, 2)
                    end
                end)
            end)
            if not okPaint then
                fovDrawingImmediate = false
            end
        end

        if not fovDrawingImmediate and type(Drawing) == "table" and type(Drawing.new) == "function" then
            local ok, circle = pcall(function()
                local c = Drawing.new("Circle")
                c.Thickness = 2
                c.NumSides = 64
                c.Filled = false
                c.Visible = false
                return c
            end)
            if ok and circle then
                fovDrawingCircle = circle
            end
        end

        local function fn41()
            if fovDrawingImmediate or fovDrawingCircle or (v9 and v9.Parent) then
                return
            end
            local frame = Instance.new("Frame")
            frame.Name = "FOVCircle"
            frame.BackgroundTransparency = 1
            frame.BorderSizePixel = 0
            frame.AnchorPoint = Vector2.new(0.5, 0.5)
            frame.Position = UDim2.fromScale(0.5, 0.5)
            frame.Visible = false
            frame.ZIndex = 20
            frame.Parent = ctx.createScreenGui()
            local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
            uiAspectRatioConstraint.AspectRatio = 1
            uiAspectRatioConstraint.Parent = frame
            local uiCorner = Instance.new("UICorner")
            uiCorner.CornerRadius = UDim.new(1, 0)
            uiCorner.Parent = frame
            local uiStroke = Instance.new("UIStroke")
            uiStroke.Thickness = 2
            uiStroke.Color = Color3.fromRGB(255, 255, 255)
            uiStroke.Parent = frame
            v9 = frame
            v10 = uiStroke
        end

        local function fn42()
            if not Hub.AimEnabled then
                return false
            end
            local character_ = localPlayer.Character
            local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
            local humanoidRootPart = character_ and character_:FindFirstChild("HumanoidRootPart")
            if
                not (character_ and humanoid and humanoid.Health > 0 and humanoidRootPart and humanoidRootPart.Parent)
            then
                return false
            end

            if Hub.OnlyAimWhileSheriff then
                local backpack = localPlayer:FindFirstChildOfClass("Backpack")
                if
                    not (character_:FindFirstChild("Gun") ~= nil or backpack and backpack:FindFirstChild("Gun") ~= nil)
                    and ctx.fn27(localPlayer) ~= "Sheriff"
                then
                    return false
                end
            end

            return true
        end

        local function fn43(arg)
            if not arg then
                return nil
            end
            local aimlockPart = Hub.AimlockPart or "Head"
            if aimlockPart == "HumanoidRootPart" then
                return arg:FindFirstChild("HumanoidRootPart")
                    or arg:FindFirstChild("UpperTorso")
                    or arg:FindFirstChild("Torso")
                    or arg:FindFirstChild("Head")
            end

            if aimlockPart == "Torso" then
                return arg:FindFirstChild("UpperTorso")
                    or arg:FindFirstChild("Torso")
                    or arg:FindFirstChild("HumanoidRootPart")
                    or arg:FindFirstChild("Head")
            end
            return arg:FindFirstChild("Head")
                or arg:FindFirstChild("UpperTorso")
                or arg:FindFirstChild("HumanoidRootPart")
        end

        local function fn44(rayFilterCharacter, arg, arg2)
            if Hub.IgnoreWalls then
                return true
            end
            local position = ctx.currentCamera.CFrame.Position
            local rayParams = tbl7.rayParams

            if tbl7.rayFilterCharacter ~= rayFilterCharacter then
                tbl7.rayFilterCharacter = rayFilterCharacter
                rayParams.FilterDescendantsInstances = { rayFilterCharacter }
                rayParams.FilterType = Enum.RaycastFilterType.Exclude
            end

            local hit = workspace:Raycast(position, arg2 - position, rayParams)
            return not hit or hit.Instance:IsDescendantOf(arg)
        end

        local function fn45()
            tbl7.target = nil
            tbl7.player = nil
            tbl7.character = nil
        end

        local function fn46()
            if not fn42() then
                fn45()
                return nil
            end
            local v11 = ctx.fn30()
            if not v11 or v11 == localPlayer then
                fn45()
                return nil
            end
            local character_ = v11.Character
            local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
            local humanoidRootPart = character_ and character_:FindFirstChild("HumanoidRootPart")
            if
                not (character_ and humanoid and humanoid.Health > 0 and humanoidRootPart and humanoidRootPart.Parent)
            then
                fn45()
                return nil
            end
            local v12 = fn43(character_)
            if not (v12 and v12:IsA("BasePart")) then
                fn45()
                return nil
            end
            local v13, v14 = ctx.currentCamera:WorldToViewportPoint(v12.Position)
            if not v14 or v13.Z <= 0 then
                fn45()
                return nil
            end
            local n2 = ctx.currentCamera.ViewportSize / 2
            local n3 = tonumber(Hub.FOV) or 100

            if tbl7.target == v12 then
                n3 *= 1.7
            end

            if n3 < (Vector2.new(v13.X, v13.Y) - n2).Magnitude then
                fn45()
                return nil
            end
            local character_2 = localPlayer.Character
            if not (character_2 and fn44(character_2, character_, v12.Position)) then
                fn45()
                return nil
            end
            tbl7.target = v12
            tbl7.player = v11
            tbl7.character = character_
            return v12
        end

        local function fn47()
            local visible = Hub.AimEnabled and not Hub.HideFOV

            if fovDrawingImmediate then
            elseif fovDrawingCircle then
                fovDrawingCircle.Visible = visible
                if visible then
                    local now = os.clock()
                    fovDrawingCircle.Color = Color3.fromHSV(now * 0.35 % 1, 1, 1)
                    fovDrawingCircle.Radius = Hub.FOV
                    fovDrawingCircle.Position = ctx.currentCamera.ViewportSize / 2
                end
            else
                fn41()
                if v9 then
                    v9.Visible = visible

                    if visible then
                        local now = os.clock()

                        if
                            (UserInputService.TouchEnabled and 0.05 or 0.033333333333333333)
                            <= now - tbl7.lastFOVColorAt
                        then
                            tbl7.lastFOVColorAt = now
                            if v10 then
                                v10.Color = Color3.fromHSV(now * 0.35 % 1, 1, 1)
                            end
                        end

                        if Hub.FOV ~= tbl7.lastFOV then
                            tbl7.lastFOV = Hub.FOV
                            v9.Size = UDim2.new(0, Hub.FOV * 2, 0, Hub.FOV * 2)
                            v9.Position = UDim2.fromScale(0.5, 0.5)
                        end
                    end
                end
            end

            if Hub.AimEnabled then
                local v11 = fn46()

                if v11 and v11:IsA("BasePart") then
                    if Hub.AimStyle == "Aimlock" then
                        ctx.currentCamera.CFrame =
                            CFrame.lookAt(ctx.currentCamera.CFrame.Position, v11.Position, Vector3.new(0, 1, 0))
                    end
                end
            else
                fn45()
            end
        end

        Hub.UpdateAimBinding = function()
            if Hub.AimEnabled then
                if flag7 then
                    return
                end

                pcall(function()
                    RunService:UnbindFromRenderStep(str)
                end)

                RunService:BindToRenderStep(str, Enum.RenderPriority.Camera.Value + 1, fn47)
                flag7 = true
                return
            end

            if flag7 then
                pcall(function()
                    RunService:UnbindFromRenderStep(str)
                end)

                flag7 = false
            end

            fn45()

            if v9 then
                v9.Visible = false
            end
            if fovDrawingCircle then
                fovDrawingCircle.Visible = false
            end
        end

        if ctx.silentAimSupported then
            namecallHandlers.shoot = function(_, ...)
                if not (Hub.AimEnabled and (Hub.AimStyle == "Silent Aim" or Hub.AimStyle == "Aimlock")) then
                    return nil
                end

                local v14 = fn46()
                if not (v14 and v14:IsA("BasePart")) then
                    return nil
                end

                local tbl8 = table.pack(...)
                local parent = v14.Parent
                local humanoid = parent and parent:FindFirstChildOfClass("Humanoid")
                parent = parent and (parent:FindFirstChild("HumanoidRootPart") or v14)
                local okPing, rawPing = pcall(localPlayer.GetNetworkPing, localPlayer)
                local n2 = math.clamp(okPing and tonumber(rawPing) or 0.05, 0.02, 0.22)
                parent = parent and parent.AssemblyLinearVelocity or v14.AssemblyLinearVelocity or Vector3.zero

                if parent.Magnitude > 65 then
                    parent = parent.Unit * 65
                end

                local moveDirection = humanoid and humanoid.MoveDirection or Vector3.zero
                local walkSpeed = (humanoid and humanoid.WalkSpeed > 0) and humanoid.WalkSpeed or 16

                if moveDirection.Magnitude > 0.1 then
                    parent = Vector3.new(moveDirection.X * walkSpeed, parent.Y * 0.65, moveDirection.Z * walkSpeed)
                end

                local n3 = v14.Position + parent * (n2 * 0.9 + (Hub.PredictionStrength or 5) * 10 / 1000)

                if Hub.AutoShootState.mode == "Behind Walls" or Hub.AutoShootState.mode == "Wallbang" then
                    tbl8[1] = CFrame.lookAt(n3 + Vector3.new(2, 0.35, 0), n3)
                elseif typeof(tbl8[1]) == "CFrame" and (n3 - tbl8[1].Position).Magnitude > 0.01 then
                    tbl8[1] = CFrame.lookAt(tbl8[1].Position, n3)
                end

                tbl8[2] = CFrame.new(n3)
                if tbl8.n < 2 then
                    tbl8.n = 2
                end
                return tbl8
            end

            if not ensureNamecallHook() then
                ctx.silentAimSupported = false
            end
        end

        local n2 = 0

        local function fn48(child)
            if child:IsA("Tool") and child.Name == "Gun" then
                child.Activated:Connect(function()
                    if Hub.AimEnabled then
                        local now = os.clock()

                        if now - n2 > 0.25 then
                            n2 = now

                            if Hub.TriggerAutoShootInput then
                                Hub.TriggerAutoShootInput()
                            elseif Hub.UpdateAutoShoot then
                                Hub.UpdateAutoShoot()
                            end
                        end
                    end
                end)
            end
        end

        localPlayer.CharacterAdded:Connect(function(character_)
            character_.ChildAdded:Connect(fn48)
            local backpack = localPlayer:FindFirstChildOfClass("Backpack")

            if backpack then
                for _, v12 in backpack:GetChildren() do
                    fn48(v12)
                end

                backpack.ChildAdded:Connect(fn48)
            end
        end)

        if localPlayer.Character then
            localPlayer.Character.ChildAdded:Connect(fn48)
        end

        local backpack = localPlayer:FindFirstChildOfClass("Backpack")

        if backpack then
            for _, v12 in backpack:GetChildren() do
                fn48(v12)
            end

            backpack.ChildAdded:Connect(fn48)
        end

        budgetYield()
        Hub.UpdateAimBinding()
    end

    fn40()
    budgetYield()
end
