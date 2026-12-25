return function(ctx)
    local Hub = ctx.Hub
    local RunService = ctx.RunService
    local UserInputService = ctx.UserInputService
    local localChar = ctx.localChar
    local localPlayer = ctx.localPlayer
    local trackConn = ctx.trackConn
    do
        local function fn39(arg)
            local humanoid = arg:WaitForChild("Humanoid")
            humanoid.WalkSpeed = Hub.WalkSpeed
            humanoid.JumpPower = Hub.JumpPower
        end

        local function fn40(arg)
            if not arg then
                return
            end
            return arg:FindFirstChild("HumanoidRootPart")
                or arg:FindFirstChild("Torso")
                or arg:FindFirstChild("UpperTorso")
        end

        local function fn41(arg)
            for k, v9 in pairs(arg) do
                if v9 and typeof(v9.Disconnect) == "function" then
                    pcall(function()
                        v9:Disconnect()
                    end)
                end

                arg[k] = nil
            end
        end

        local tbl7 = {
            flying = false,
            conns = {},
            objects = {},
            gamepadAxis = Vector2.new(0, 0),
            control = { F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0 },
        }

        Hub.StopFly = function()
            if not tbl7.flying then
                return
            end
            tbl7.flying = false
            fn41(tbl7.conns)

            pcall(function()
                if tbl7.objects.bv then
                    tbl7.objects.bv:Destroy()
                end

                if tbl7.objects.bg then
                    tbl7.objects.bg:Destroy()
                end
            end)

            tbl7.objects = {}
            tbl7.gamepadAxis = Vector2.new(0, 0)
            tbl7.control = { F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0 }
            local character_ = localPlayer.Character
            character_ = character_ and character_:FindFirstChildOfClass("Humanoid")

            if character_ then
                character_.PlatformStand = false
            end
        end

        Hub.StartFly = function()
            if tbl7.flying then
                return
            end
            local character_ = localPlayer.Character or localPlayer.CharacterAdded:Wait()
            local v9 = fn40(character_)
            if not v9 then
                return
            end
            tbl7.flying = true
            tbl7.control = { F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0 }
            local humanoid = character_:FindFirstChildOfClass("Humanoid")

            if humanoid then
                humanoid.PlatformStand = true
            end

            local bodyGyro = Instance.new("BodyGyro")
            local bodyVelocity = Instance.new("BodyVelocity")
            bodyGyro.Name = "FlyBodyGyro"
            bodyGyro.P = 90000
            bodyGyro.D = 1000
            bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
            bodyGyro.CFrame = v9.CFrame
            bodyGyro.Parent = v9
            bodyVelocity.Name = "FlyBodyVelocity"
            bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            bodyVelocity.Velocity = Vector3.zero
            bodyVelocity.Parent = v9
            tbl7.objects.bg = bodyGyro
            tbl7.objects.bv = bodyVelocity

            tbl7.conns.inputBegan = UserInputService.InputBegan:Connect(function(input, gameProcessed)
                if gameProcessed or input.UserInputType ~= Enum.UserInputType.Keyboard then
                    return
                end
                local keyCode = input.KeyCode

                if keyCode == Enum.KeyCode.W then
                    tbl7.control.F = 1
                end

                if keyCode == Enum.KeyCode.S then
                    tbl7.control.B = 1
                end

                if keyCode == Enum.KeyCode.A then
                    tbl7.control.L = -1
                end

                if keyCode == Enum.KeyCode.D then
                    tbl7.control.R = 1
                end

                if keyCode == Enum.KeyCode.E then
                    tbl7.control.E = 1
                end

                if keyCode == Enum.KeyCode.Q then
                    tbl7.control.Q = -1
                end
            end)

            tbl7.conns.inputEnded = UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType ~= Enum.UserInputType.Keyboard then
                    return
                end
                local keyCode = input.KeyCode

                if keyCode == Enum.KeyCode.W then
                    tbl7.control.F = 0
                end

                if keyCode == Enum.KeyCode.S then
                    tbl7.control.B = 0
                end

                if keyCode == Enum.KeyCode.A then
                    tbl7.control.L = 0
                end

                if keyCode == Enum.KeyCode.D then
                    tbl7.control.R = 0
                end

                if keyCode == Enum.KeyCode.E then
                    tbl7.control.E = 0
                end

                if keyCode == Enum.KeyCode.Q then
                    tbl7.control.Q = 0
                end
            end)

            tbl7.conns.inputChanged = UserInputService.InputChanged:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.Thumbstick1 then
                    tbl7.gamepadAxis = input.Position or Vector2.new(0, 0)
                end
            end)

            tbl7.conns.heartbeat = RunService.Heartbeat:Connect(function()
                if not tbl7.flying then
                    return
                end

                if not v9 or not v9.Parent then
                    Hub.StopFly()
                    return
                end
                local n2 = tonumber(Hub.FlySpeed) or 50
                local currentCamera2 = workspace.CurrentCamera
                local lookVector = currentCamera2 and currentCamera2.CFrame.LookVector or v9.CFrame.LookVector
                local vector = Vector3.new(lookVector.X, 0, lookVector.Z)

                if vector.Magnitude <= 0.001 then
                    vector = Vector3.new(v9.CFrame.LookVector.X, 0, v9.CFrame.LookVector.Z)
                end

                local unit = vector.Unit
                local vector2 = Vector3.new(-unit.Z, 0, unit.X)
                local n3

                if humanoid and humanoid.MoveDirection and humanoid.MoveDirection.Magnitude > 0.001 then
                    n3 = humanoid.MoveDirection.Unit * n2
                elseif tbl7.gamepadAxis.Magnitude > 0.01 then
                    n3 = (unit * -tbl7.gamepadAxis.Y + vector2 * tbl7.gamepadAxis.X) * n2
                else
                    local n4 = unit * (tbl7.control.F - tbl7.control.B) + vector2 * (tbl7.control.R + tbl7.control.L)
                    n3 = Vector3.zero

                    if n4.Magnitude > 0 then
                        n3 = n4.Unit * n2 * 0.6
                    end
                end

                local n4 = 0

                if n3.Magnitude > 0.05 then
                    local vector3 = Vector3.new(n3.X, 0, n3.Z)
                    local n5 = 0

                    if vector3.Magnitude > 0.001 then
                        n5 = vector3.Unit:Dot(unit)
                    end

                    n4 = lookVector.Y * n2 * n5
                end

                local n5 = 0

                if n3.Magnitude > 0.05 then
                    n5 = (tbl7.control.E + tbl7.control.Q) * n2 * 0.5
                end

                local vector3 = Vector3.new(n3.X, n4 + n5, n3.Z)
                local n6 = math.max(n2 * 1.2, 50)

                if vector3.Y > n6 then
                    vector3 = Vector3.new(vector3.X, n6, vector3.Z)
                end

                if vector3.Y < -n6 then
                    vector3 = Vector3.new(vector3.X, -n6, vector3.Z)
                end

                tbl7.objects.bv.Velocity = vector3

                if currentCamera2 then
                    bodyGyro.CFrame = CFrame.new(v9.Position, v9.Position + lookVector)
                else
                    bodyGyro.CFrame = v9.CFrame
                end
            end)
        end

        local function fn42(character_)
            if not Hub.CoinFarm.blackScreenEnabled then
                local blackScreenGui = Hub.CoinFarm.blackScreenGui

                if blackScreenGui and blackScreenGui.Parent then
                    local coinFarm = Hub.CoinFarm
                    coinFarm.blackScreenUpdateGeneration = coinFarm.blackScreenUpdateGeneration + 1

                    pcall(function()
                        blackScreenGui:Destroy()
                    end)

                    Hub.CoinFarm.blackScreenGui = nil
                    table.clear(Hub.CoinFarm.blackScreenLabels)
                end
            elseif not Hub.CoinFarm.blackScreenGui or not Hub.CoinFarm.blackScreenGui.Parent then
                Hub.CoinFarm.SetBlackScreen(true, true)
            end

            localChar.character = character_
            localChar.humanoid = character_:WaitForChild("Humanoid")
            localChar.rootPart = character_:WaitForChild("HumanoidRootPart")
            fn39(character_)
            ctx.fn22()

            if Hub.CoinFarm.enabled and not Hub.CoinFarm.endRoundRunning then
                task.defer(Hub.CoinFarm.UnequipWeapons)
            end

            character_.ChildAdded:Connect(function(child)
                if Hub.CoinFarm.enabled and not Hub.CoinFarm.endRoundRunning and child:IsA("Tool") then
                    task.defer(Hub.CoinFarm.UnequipWeapons)
                end
            end)

            if Hub.FlyEnabled then
                Hub.StopFly()
                Hub.StartFly()
            end

            if Hub.NoclipEnabled then
                ctx.fn18()
                ctx.fn17()
            end

            if Hub.InvisibilityEnabled then
                task.defer(ctx.fn35)
            end

            if Hub.WalkSpeedConn then
                Hub.WalkSpeedConn:Disconnect()
                Hub.WalkSpeedConn = nil
            end

            local enforcingWalkSpeed = false
            Hub.WalkSpeedConn = localChar.humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
                if enforcingWalkSpeed or not localChar.humanoid then
                    return
                end
                local target = tonumber(Hub.WalkSpeed)
                if target and math.abs(localChar.humanoid.WalkSpeed - target) > 0.01 then
                    enforcingWalkSpeed = true
                    localChar.humanoid.WalkSpeed = target
                    enforcingWalkSpeed = false
                end
            end)
        end

        trackConn(localPlayer.CharacterAdded:Connect(fn42))

        if localPlayer.Character then
            task.spawn(function()
                fn42(localPlayer.Character)
            end)
        end
    end
end
