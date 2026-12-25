return function(ctx)
    local Hub = ctx.Hub
    local Players = ctx.Players
    local RunService = ctx.RunService
    local localChar = ctx.localChar
    local localPlayer = ctx.localPlayer
    local trackConn = ctx.trackConn
    local hasDrawingImmediate = type(DrawingImmediate) == "table"
        and type(DrawingImmediate.GetPaint) == "function"
        and type(DrawingImmediate.Line) == "function"
    local hasDrawing = type(Drawing) == "table" and type(Drawing.new) == "function"

    local immediateLines = {}
    if hasDrawingImmediate then
        local okPaint = pcall(function()
            local paintSignal = DrawingImmediate.GetPaint(15)
            assert(paintSignal and type(paintSignal.Connect) == "function")
            local conn = paintSignal:Connect(function()
                if not ctx.foxnameMM2Runtime.alive or ctx.isTerminated then
                    return
                end
                for lineData in pairs(immediateLines) do
                    if lineData.Visible then
                        DrawingImmediate.Line(lineData.From, lineData.To, lineData.Color, 1, lineData.Thickness)
                    end
                end
            end)
            if conn then
                trackConn(conn)
            end
        end)
        if not okPaint then
            hasDrawingImmediate = false
        end
    end

    ctx.espCreateFrame = function(arg)
        if hasDrawingImmediate then
            local lineData = {
                IsImmediate = true,
                From = Vector2.zero,
                To = Vector2.zero,
                Color = Color3.new(1, 1, 1),
                Thickness = arg or 2,
                Visible = false,
            }
            immediateLines[lineData] = true
            return lineData
        elseif hasDrawing then
            local ok, line = pcall(function()
                local l = Drawing.new("Line")
                l.Thickness = arg or 2
                l.Color = Color3.new(1, 1, 1)
                l.Visible = false
                return l
            end)
            if ok and line then
                return line
            end
        end

        local frame = Instance.new("Frame")
        frame.Name = "ESPLine"
        frame.BorderSizePixel = 0
        frame.BackgroundColor3 = Color3.new(1, 1, 1)
        frame.BackgroundTransparency = 0
        frame.Size = UDim2.new(0, 0, 0, arg or 2)
        frame.AnchorPoint = Vector2.new(0.5, 0.5)
        frame.Visible = false
        frame.ZIndex = 10
        frame.Parent = ctx.createScreenGui()
        return frame
    end

    ctx.fn15 = function(arg)
        if not arg then
            return
        end

        if type(arg) == "table" and rawget(arg, "IsImmediate") then
            arg.Visible = false
            immediateLines[arg] = nil
        elseif typeof(arg) == "Instance" then
            arg:Destroy()
        elseif type(arg.Remove) == "function" then
            arg:Remove()
        elseif type(arg.Destroy) == "function" then
            arg:Destroy()
        end
    end

    ctx.fn16 = function(arg, arg2, arg3, backgroundColor3)
        if not arg then
            return
        end
        local n2 = arg3 - arg2
        local magnitude = n2.Magnitude
        if magnitude < 1 then
            arg.Visible = false
            return
        end

        if type(arg) == "table" and rawget(arg, "IsImmediate") then
            if backgroundColor3 then
                arg.Color = backgroundColor3
            end
            arg.From = arg2
            arg.To = arg3
            arg.Visible = true
            return
        elseif typeof(arg) ~= "Instance" then
            if backgroundColor3 then
                arg.Color = backgroundColor3
            end
            arg.From = arg2
            arg.To = arg3
            arg.Visible = true
            return
        end

        if backgroundColor3 then
            arg.BackgroundColor3 = backgroundColor3
        end

        local n3 = (arg2 + arg3) * 0.5
        arg.Size = UDim2.new(0, magnitude, 0, arg.Size.Y.Offset)
        arg.Position = UDim2.new(0, n3.X, 0, n3.Y)
        arg.Rotation = math.deg(math.atan2(n2.Y, n2.X))
        arg.Visible = true
    end

    local function fn36(arg)
        if not arg:IsA("BasePart") then
            return
        end

        if Hub.NoclipParts[arg] == nil then
            Hub.NoclipParts[arg] = arg.CanCollide
        end

        if arg.CanCollide then
            arg.CanCollide = false
        end
    end

    ctx.fn17 = function()
        local character_ = localPlayer.Character

        if character_ then
            for _, descendant in ipairs(character_:GetDescendants()) do
                fn36(descendant)
            end
        end

        if Hub.NoclipConn then
            Hub.NoclipConn:Disconnect()
            Hub.NoclipConn = nil
        end

        if Hub.NoclipStepConn then
            Hub.NoclipStepConn:Disconnect()
            Hub.NoclipStepConn = nil
        end

        if character_ then
            Hub.NoclipConn = character_.DescendantAdded:Connect(function(descendant)
                if Hub.NoclipEnabled then
                    fn36(descendant)
                end
            end)
        end

        Hub.NoclipNextRefresh = 0

        Hub.NoclipStepConn = RunService.Stepped:Connect(function()
            if not Hub.NoclipEnabled then
                return
            end
            local character_2 = localPlayer.Character
            if not character_2 then
                return
            end

            for _, descendant in ipairs(character_2:GetDescendants()) do
                if descendant:IsA("BasePart") and descendant.CanCollide then
                    fn36(descendant)
                end
            end
        end)
    end

    ctx.fn18 = function()
        if Hub.NoclipConn then
            Hub.NoclipConn:Disconnect()
            Hub.NoclipConn = nil
        end

        if Hub.NoclipStepConn then
            Hub.NoclipStepConn:Disconnect()
            Hub.NoclipStepConn = nil
        end

        for k, noclipPart in pairs(Hub.NoclipParts) do
            if k and k.Parent then
                k.CanCollide = noclipPart
            end
        end

        Hub.NoclipNextRefresh = 0
        table.clear(Hub.NoclipParts)
    end

    Hub.SpeedGlitchConn = RunService.Heartbeat:Connect(function(deltaTime)
        if not Hub.SpeedGlitchEnabled then
            return
        end
        local character_ = localPlayer.Character
        if not character_ then
            return
        end
        local humanoid = character_:FindFirstChildOfClass("Humanoid")
        local humanoidRootPart = character_:FindFirstChild("HumanoidRootPart")
        if not humanoid or not humanoidRootPart then
            return
        end

        if humanoid.MoveDirection.Magnitude > 0 and humanoid.FloorMaterial == Enum.Material.Air then
            humanoidRootPart.CFrame = humanoidRootPart.CFrame
                + humanoid.MoveDirection * Hub.SpeedGlitchPower * 15 * deltaTime
            local assemblyLinearVelocity = humanoidRootPart.AssemblyLinearVelocity

            if assemblyLinearVelocity.Y < 0 then
                humanoidRootPart.AssemblyLinearVelocity =
                    Vector3.new(assemblyLinearVelocity.X, assemblyLinearVelocity.Y * 0.97, assemblyLinearVelocity.Z)
            end
        end
    end)

    local fn37 = nil

    local function fn38()
        ctx.WindUI:Notify({ Title = "Done", Content = "Fling complete", Icon = "check", Duration = 1.5 })
    end

    ctx.fn19 = function(arg)
        ctx.WindUI:Notify({ Title = "Error", Content = arg or "Not found", Icon = "x", Duration = 1.5 })
    end

    local function fn39(arg)
        local character_ = localPlayer.Character
        local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
        local rootPart = humanoid and humanoid.RootPart
        arg = arg and arg.Character
        if not arg then
            return
        end
        local humanoid2 = arg:FindFirstChildOfClass("Humanoid")
        local rootPart2 = humanoid2 and humanoid2.RootPart
        local head = arg:FindFirstChild("Head")
        local accessory = arg:FindFirstChildOfClass("Accessory")
        accessory = accessory and accessory:FindFirstChild("Handle")
        if not (character_ and humanoid and rootPart) then
            return
        end

        if rootPart.Velocity.Magnitude < 50 then
            Hub.FlingOldPos = rootPart.CFrame
        end

        if humanoid2 and humanoid2.Sit then
            return
        end
        local currentCamera2 = workspace.CurrentCamera

        if currentCamera2 then
            if head then
                currentCamera2.CameraSubject = head
            elseif accessory then
                currentCamera2.CameraSubject = accessory
            elseif humanoid2 then
                currentCamera2.CameraSubject = humanoid2
            end
        end

        if not arg:FindFirstChildWhichIsA("BasePart") then
            return
        end

        local function fn40(arg2, arg3, arg4)
            rootPart.CFrame = CFrame.new(arg2.Position) * arg3 * arg4

            if character_.PrimaryPart then
                character_:SetPrimaryPartCFrame(CFrame.new(arg2.Position) * arg3 * arg4)
            end

            rootPart.Velocity = Vector3.new(90000000, -900000000, 90000000)
            rootPart.RotVelocity = Vector3.new(900000000, 900000000, 900000000)
        end

        local function fn41(arg2)
            local now = tick()
            local n2 = 0

            while true do
                if rootPart and humanoid2 then
                    if arg2.Velocity.Magnitude < 50 then
                        n2 += 100
                        local n3 = humanoid2.MoveDirection * arg2.Velocity.Magnitude / 1.25
                        local cframe = CFrame.Angles
                        fn40(arg2, CFrame.new(0, 1.5, 0) + n3, cframe(math.rad(n2), 0, 0))
                        task.wait()
                        local cframe2 = CFrame.Angles
                        fn40(arg2, CFrame.new(0, -1.5, 0) + n3, cframe2(math.rad(n2), 0, 0))
                        task.wait()
                        local cframe3 = CFrame.Angles
                        fn40(arg2, CFrame.new(0, 1.5, 0) + n3, cframe3(math.rad(n2), 0, 0))
                        task.wait()
                        local cframe4 = CFrame.Angles
                        fn40(arg2, CFrame.new(0, -1.5, 0) + n3, cframe4(math.rad(n2), 0, 0))
                        task.wait()
                        local moveDirection = humanoid2.MoveDirection
                        local cframe5 = CFrame.Angles
                        fn40(arg2, CFrame.new(0, 1.5, 0) + moveDirection, cframe5(math.rad(n2), 0, 0))
                        task.wait()
                        local moveDirection2 = humanoid2.MoveDirection
                        local cframe6 = CFrame.Angles
                        fn40(arg2, CFrame.new(0, -1.5, 0) + moveDirection2, cframe6(math.rad(n2), 0, 0))
                        task.wait()
                    else
                        local cframe = CFrame.Angles
                        fn40(arg2, CFrame.new(0, 1.5, humanoid2.WalkSpeed), cframe(1.5707963267948966, 0, 0))
                        task.wait()
                        local cframe2 = CFrame.Angles
                        fn40(arg2, CFrame.new(0, -1.5, -humanoid2.WalkSpeed), cframe2(0, 0, 0))
                        task.wait()
                        local cframe3 = CFrame.Angles
                        fn40(arg2, CFrame.new(0, 1.5, humanoid2.WalkSpeed), cframe3(1.5707963267948966, 0, 0))
                        task.wait()
                        local cframe4 = CFrame.Angles
                        fn40(arg2, CFrame.new(0, -1.5, 0), cframe4(1.5707963267948966, 0, 0))
                        task.wait()
                        local cframe5 = CFrame.Angles
                        fn40(arg2, CFrame.new(0, -1.5, 0), cframe5(0, 0, 0))
                        task.wait()
                        local cframe6 = CFrame.Angles
                        fn40(arg2, CFrame.new(0, -1.5, 0), cframe6(1.5707963267948966, 0, 0))
                        task.wait()
                        local cframe7 = CFrame.Angles
                        fn40(arg2, CFrame.new(0, -1.5, 0), cframe7(0, 0, 0))
                        task.wait()
                    end
                end

                if not (now + 2 < tick() or not Hub.FlingActive or humanoid.Health <= 0) then
                    continue
                end
                break
            end
        end

        local fallenPartsDestroyHeight = workspace.FallenPartsDestroyHeight
        pcall(function()
            workspace.FallenPartsDestroyHeight = (0 / 0)
        end)
        local savedParts = {}
        for _, child in ipairs(character_:GetDescendants()) do
            if child:IsA("BasePart") then
                table.insert(savedParts, { part = child, cc = child.CanCollide, cg = child.CollisionGroup })
                pcall(function()
                    child.CollisionGroup = "Default"
                end)
                if
                    child == rootPart
                    or child.Name == "UpperTorso"
                    or child.Name == "LowerTorso"
                    or child.Name == "Torso"
                    or child.Name == "Head"
                then
                    child.CanCollide = true
                end
            end
        end
        local function restoreFlingParts()
            for _, entry in ipairs(savedParts) do
                if entry.part and entry.part.Parent then
                    entry.part.CanCollide = entry.cc
                    pcall(function()
                        entry.part.CollisionGroup = entry.cg
                    end)
                end
            end
        end
        local bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.Parent = rootPart
        bodyVelocity.Velocity = Vector3.zero
        bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)

        if rootPart2 then
            fn41(rootPart2)
        elseif head then
            fn41(head)
        else
            if not accessory then
                bodyVelocity:Destroy()
                restoreFlingParts()
                humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
                pcall(function()
                    workspace.FallenPartsDestroyHeight = fallenPartsDestroyHeight
                end)
                return
            end

            fn41(accessory)
        end

        bodyVelocity:Destroy()
        restoreFlingParts()
        humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)

        if currentCamera2 then
            currentCamera2.CameraSubject = humanoid
        end

        if Hub.FlingOldPos and humanoid.Health > 0 then
            while true do
                rootPart.CFrame = Hub.FlingOldPos * CFrame.new(0, 0.5, 0)

                if character_.PrimaryPart then
                    character_:SetPrimaryPartCFrame(Hub.FlingOldPos * CFrame.new(0, 0.5, 0))
                end

                humanoid:ChangeState("GettingUp")

                for _, child in pairs(character_:GetChildren()) do
                    if child:IsA("BasePart") then
                        local vector = Vector3.new()
                        local vector2 = Vector3.new()
                        child.Velocity = vector
                        child.RotVelocity = vector2
                    end
                end

                task.wait()
                if
                    not (
                        (rootPart.Position - Hub.FlingOldPos.p).Magnitude < 25
                        or not Hub.FlingActive
                        or humanoid.Health <= 0
                    )
                then
                    continue
                end
                break
            end
        end

        pcall(function()
            workspace.FallenPartsDestroyHeight = fallenPartsDestroyHeight
        end)
    end

    local function fn40(arg)
        arg = arg and arg.Character
        if not arg then
            return nil
        end
        local humanoid = arg:FindFirstChildOfClass("Humanoid")
        humanoid = humanoid and humanoid.RootPart
        if humanoid then
            return humanoid
        end
        local head = arg:FindFirstChild("Head")
        if head then
            return head
        end
        local accessory = arg:FindFirstChildOfClass("Accessory")
        return accessory and accessory:FindFirstChild("Handle")
    end

    ctx.fn20 = function(arg, arg2, arg3, arg4)
        if Hub.FlingActive then
            return false
        end

        if not arg then
            return false
        end
        local v9 = Players:FindFirstChild(arg)
        if not v9 then
            ctx.fn19("Player not found")
            return false
        end

        local function fn41()
            local character_ = localPlayer.Character
            local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
            return humanoid ~= nil and humanoid.Health > 0
        end

        local function fn42()
            if type(arg2) ~= "function" then
                return true
            end
            local ok, result = pcall(arg2)
            return ok and result == true
        end

        local function fn43(arg5, arg6)
            local n2 = tick() + 0.8
            local n3 = 0
            local maxSpeed = 0

            while true do
                if not fn41() then
                    return false, true
                else
                    if not v9.Parent or v9.Character ~= arg5 then
                        return true, false
                    end
                    local character_ = v9.Character
                    local humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
                    if
                        not character_
                        or not character_:IsDescendantOf(workspace)
                        or not humanoid
                        or humanoid.Health <= 0
                    then
                        return true, false
                    end

                    if not fn42() then
                        return false, true
                    end
                    local v10 = fn40(v9)

                    if v10 and arg6 then
                        n3 = (v10.Position - arg6).Magnitude
                        local vel = v10.AssemblyLinearVelocity
                        if vel and vel.Magnitude > maxSpeed then
                            maxSpeed = vel.Magnitude
                        end
                    end

                    task.wait(0.1)
                    if not (n2 <= tick()) then
                        continue
                    end
                    break
                end
            end

            return n3 >= 65 or maxSpeed >= 80, false
        end

        local flag7 = Hub.AntiFlingEnabled == true
        local wasNoclip = Hub.NoclipEnabled == true
        if wasNoclip and type(ctx.fn18) == "function" then
            Hub.NoclipEnabled = false
            ctx.fn18()
        end

        if flag7 then
            fn37(false)
            RunService.Heartbeat:Wait()
            RunService.Heartbeat:Wait()

            if not fn42() or not fn41() then
                if Hub.AntiFlingEnabled then
                    fn37(true)
                end
                if wasNoclip and type(ctx.fn17) == "function" then
                    Hub.NoclipEnabled = true
                    ctx.fn17()
                end

                return false
            end
        end

        Hub.FlingActive = true

        if type(arg2) == "function" then
            task.spawn(function()
                while Hub.FlingActive do
                    if not fn42() then
                        Hub.FlingActive = false
                        break
                    else
                        task.wait(0.05)
                    end
                end
            end)
        end

        local n2 = math.clamp(tonumber(arg3) or 3, 1, 3)
        local flag8 = false

        for i = 1, n2 do
            if not (not Hub.FlingActive or not fn42()) then
                if not (not v9 or not v9.Parent) then
                    local position = fn40(v9)
                    position = position and position.Position
                    local character_ = v9.Character

                    local ok = pcall(function()
                        fn39(v9)
                    end)

                    if fn41() then
                        local flag9 = false
                        local flag10 = false

                        if ok then
                            flag9, flag10 = fn43(character_, position)
                        end

                        if flag9 then
                            flag8 = true
                            break
                        elseif not (flag10 or not fn41()) then
                            if i < n2 then
                                task.wait(0.25)
                            end

                            continue
                        end
                    end
                end
            end

            break
        end

        Hub.FlingActive = false

        if flag7 and Hub.AntiFlingEnabled then
            fn37(true)
        end

        if wasNoclip and type(ctx.fn17) == "function" then
            Hub.NoclipEnabled = true
            ctx.fn17()
        end

        local character_ = localPlayer.Character
        character_ = character_ and character_:FindFirstChildOfClass("Humanoid")
        local currentCamera2 = workspace.CurrentCamera

        if currentCamera2 and character_ then
            currentCamera2.CameraSubject = character_
        end

        if flag8 and not arg4 then
            fn38()
        end

        return flag8
    end

    ctx.fn21 = function()
        if not Hub.FlingActive then
            return
        end
        Hub.FlingActive = false
        local character_ = localPlayer.Character
        character_ = character_ and character_:FindFirstChildOfClass("Humanoid")
        local currentCamera2 = workspace.CurrentCamera

        if currentCamera2 and character_ then
            currentCamera2.CameraSubject = character_
        end
    end

    local tbl7 = { antiFlingController = nil }

    local function fn41()
        local tbl8 = {
            enabled = false,
            connections = {},
            playerConnections = {},
            characterConnections = {},
            parts = {},
            originalCollision = {},
            lastSafeCFrame = nil,
            lastRoot = nil,
            motionAccumulator = 0,
            motionRefreshRate = 0.033333333333333333,
            collisionAccumulator = 0,
            collisionRefreshRate = 0.1,
            horizontalLimit = 120,
            verticalLimit = 500,
            angularLimit = 45,
        }

        local function fn42(arg)
            if arg then
                arg:Disconnect()
            end
        end

        local function fn43(arg, arg2)
            if not arg2:IsA("BasePart") then
                return
            end
            local v9 = tbl8.parts[arg]
            if not v9 or v9[arg2] then
                return
            end
            v9[arg2] = true
            tbl8.originalCollision[arg2] = arg2.CanCollide

            if tbl8.enabled then
                arg2.CanCollide = false
            end
        end

        local function fn44(arg)
            local v9 = tbl8.parts[arg]
            if not v9 then
                return
            end

            for k in pairs(v9) do
                if k.Parent then
                    local v10 = tbl8.originalCollision[k]

                    if v10 ~= nil then
                        k.CanCollide = v10
                    end
                end

                tbl8.originalCollision[k] = nil
            end
        end

        local function fn45(arg)
            fn44(arg)
            local v9 = tbl8.characterConnections[arg]

            if v9 then
                for _, v10 in ipairs(v9) do
                    fn42(v10)
                end
            end

            tbl8.characterConnections[arg] = nil
            tbl8.parts[arg] = nil
        end

        local function fn46(character_)
            if not tbl8.enabled or not character_ or character_ == localPlayer.Character then
                return
            end
            fn45(character_)
            tbl8.parts[character_] = {}
            tbl8.characterConnections[character_] = {}

            for _, descendant in ipairs(character_:GetDescendants()) do
                fn43(character_, descendant)
            end

            table.insert(
                tbl8.characterConnections[character_],
                character_.DescendantAdded:Connect(function(descendant)
                    fn43(character_, descendant)
                end)
            )

            table.insert(
                tbl8.characterConnections[character_],
                character_.DescendantRemoving:Connect(function(descendant)
                    local v9 = tbl8.parts[character_]

                    if v9 then
                        v9[descendant] = nil
                    end

                    tbl8.originalCollision[descendant] = nil
                end)
            )
        end

        local function fn47(player)
            local v9 = tbl8.playerConnections[player]

            if v9 then
                for _, v10 in ipairs(v9) do
                    fn42(v10)
                end
            end

            tbl8.playerConnections[player] = nil

            if player.Character then
                fn45(player.Character)
            end
        end

        local function fn48(player)
            if not tbl8.enabled or player == localPlayer then
                return
            end
            fn47(player)
            local characterRemoving = player.CharacterRemoving
            local connect = characterRemoving.Connect
            tbl8.playerConnections[player] = { player.CharacterAdded:Connect(fn46), connect(characterRemoving, fn45) }

            if player.Character then
                fn46(player.Character)
            end
        end

        local function fn49()
            tbl8.enabled = false
            local tbl9 = {}

            for k in pairs(tbl8.parts) do
                table.insert(tbl9, k)
            end

            for _, v9 in ipairs(tbl9) do
                fn45(v9)
            end

            for _, playerConnection in pairs(tbl8.playerConnections) do
                for _, v9 in ipairs(playerConnection) do
                    fn42(v9)
                end
            end

            for _, connection in ipairs(tbl8.connections) do
                fn42(connection)
            end

            table.clear(tbl8.connections)
            table.clear(tbl8.playerConnections)
            table.clear(tbl8.characterConnections)
            table.clear(tbl8.parts)
            table.clear(tbl8.originalCollision)
            tbl8.lastSafeCFrame = nil
            tbl8.lastRoot = nil
            tbl8.motionAccumulator = 0
            tbl8.collisionAccumulator = 0
        end

        local function fn50()
            if tbl8.enabled then
                return
            end
            tbl8.enabled = true

            for _, player in ipairs(Players:GetPlayers()) do
                fn48(player)
            end

            table.insert(tbl8.connections, Players.PlayerAdded:Connect(fn48))
            table.insert(tbl8.connections, Players.PlayerRemoving:Connect(fn47))

            table.insert(
                tbl8.connections,
                RunService.Heartbeat:Connect(function(deltaTime)
                    if not tbl8.enabled then
                        return
                    end
                    tbl8.motionAccumulator = tbl8.motionAccumulator + deltaTime
                    if tbl8.motionAccumulator < tbl8.motionRefreshRate then
                        return
                    end
                    local motionAccumulator = tbl8.motionAccumulator
                    tbl8.motionAccumulator = 0
                    local character_ = localPlayer.Character
                    local humanoidRootPart = character_ and character_:FindFirstChild("HumanoidRootPart")
                    character_ = character_ and character_:FindFirstChildOfClass("Humanoid")

                    if not humanoidRootPart or not character_ then
                        tbl8.lastSafeCFrame = nil
                        tbl8.lastRoot = nil
                        return
                    end

                    if tbl8.lastRoot ~= humanoidRootPart then
                        tbl8.lastRoot = humanoidRootPart
                        tbl8.lastSafeCFrame = nil
                    end

                    local assemblyLinearVelocity = humanoidRootPart.AssemblyLinearVelocity
                    local magnitude = Vector3.new(assemblyLinearVelocity.X, 0, assemblyLinearVelocity.Z).Magnitude
                    local n2 = math.abs(assemblyLinearVelocity.Y)
                    local magnitude2 = assemblyLinearVelocity.Magnitude
                    local magnitude3 = humanoidRootPart.AssemblyAngularVelocity.Magnitude
                    local flag7 = Hub.CoinFarm.enabled
                        and Hub.CoinFarm.currentCoin ~= nil
                        and (Hub.CoinFarm.phase == "Farming" or Hub.CoinFarm.phase == "Avoiding Murderer")

                    if
                        not (Hub.FlingActive or Hub.FlyEnabled or flag7)
                        and character_.FloorMaterial ~= Enum.Material.Air
                        and magnitude2 < 45
                        and magnitude3 < 15
                    then
                        tbl8.lastSafeCFrame = humanoidRootPart.CFrame
                    end

                    local flag8 = not Hub.FlingActive and not Hub.FlyEnabled

                    if flag8 then
                        flag8 = magnitude > tbl8.horizontalLimit
                            or n2 > tbl8.verticalLimit
                            or magnitude3 > tbl8.angularLimit
                    end

                    if flag8 then
                        humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
                        humanoidRootPart.AssemblyAngularVelocity = Vector3.zero

                        if not flag7 and tbl8.lastSafeCFrame then
                            humanoidRootPart.CFrame = tbl8.lastSafeCFrame + Vector3.new(0, 2, 0)
                        end

                        character_:ChangeState(Enum.HumanoidStateType.GettingUp)
                    end

                    tbl8.collisionAccumulator = tbl8.collisionAccumulator + motionAccumulator
                    if tbl8.collisionAccumulator < tbl8.collisionRefreshRate then
                        return
                    end
                    tbl8.collisionAccumulator = 0

                    for _, part in pairs(tbl8.parts) do
                        for k in pairs(part) do
                            if k.Parent and k.CanCollide then
                                k.CanCollide = false
                            end
                        end
                    end
                end)
            )
        end

        tbl8.SetEnabled = function(arg, arg2)
            if arg2 then
                fn50()
            else
                fn49()
            end

            return arg.enabled
        end

        tbl8.Destroy = function()
            fn49()
        end

        return tbl8
    end

    fn37 = function(arg)
        if arg and not tbl7.antiFlingController then
            tbl7.antiFlingController = fn41()
        end

        local antiFlingController = tbl7.antiFlingController

        if antiFlingController then
            local ok, result = pcall(antiFlingController.SetEnabled, antiFlingController, arg and true or false)
            if not ok then
                warn("[ANTI FLING ERROR] " .. tostring(result))
                return false
            end
        end

        return true
    end

    Hub.SetAntiFlingSource = function(arg, arg2)
        if arg ~= "manual" then
            return false
        end
        Hub.AntiFlingSources[arg] = arg2 and true or false
        local manual = Hub.AntiFlingSources.manual

        if manual and not Hub.AntiFlingEnabled then
            Hub.AntiFlingEnabled = fn37(true) == true
        elseif not manual and Hub.AntiFlingEnabled then
            fn37(false)
            Hub.AntiFlingEnabled = false
        end

        return Hub.AntiFlingEnabled
    end

    ctx.fn22 = function()
        local currentCamera2 = workspace.CurrentCamera

        if currentCamera2 and localChar.humanoid then
            currentCamera2.CameraType = Enum.CameraType.Custom
            currentCamera2.CameraSubject = localChar.humanoid
        end
    end

    local function fn42()
        local humanoidRootPart = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
        return humanoidRootPart and humanoidRootPart.Position or Vector3.new(0, 200, 0)
    end

    local function createPart()
        if Hub.SafezonePart and Hub.SafezonePart.Parent then
            return Hub.SafezonePart
        end
        local v9 = workspace:FindFirstChild(Hub.WorldFeatureConfig.safezoneModelName)

        if v9 and v9:IsA("Model") then
            local base = v9:FindFirstChild("Base") or v9:FindFirstChildWhichIsA("BasePart")
            if base then
                Hub.SafezonePart = base
                return base
            end
        end

        local model = Instance.new("Model")
        model.Name = Hub.WorldFeatureConfig.safezoneModelName
        model.Parent = workspace
        local part = Instance.new("Part")
        part.Name = "Base"
        part.Size = Vector3.new(40, 1, 40)
        part.Anchored = true
        part.CanCollide = true
        part.Material = Enum.Material.Neon
        part.Color = Color3.fromRGB(0, 170, 255)
        part.Transparency = 0.2
        part.TopSurface = Enum.SurfaceType.Smooth
        part.BottomSurface = Enum.SurfaceType.Smooth
        part.Parent = model
        part.CFrame = CFrame.new(fn42() + Vector3.new(10000, 150, 0))
        Hub.SafezonePart = part
        return part
    end

    local function placeAtSafezone(char, root, targetCF)
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        if char then
            char:PivotTo(targetCF)
        end
        root.CFrame = targetCF
    end

    Hub.CoinFarm.TeleportToSafezone = function(waitForChar, snapBack)
        local character = localPlayer.Character
        if not character and waitForChar then
            character = localPlayer.CharacterAdded:Wait()
        end
        local hrp = character
            and (
                character:FindFirstChild("HumanoidRootPart")
                or (waitForChar and character:WaitForChild("HumanoidRootPart", 5))
            )
        if not hrp then
            return false
        end
        local safePart = createPart()
        if not safePart then
            return false
        end
        local targetCF = safePart.CFrame + Vector3.new(0, 3, 0)
        placeAtSafezone(character, hrp, targetCF)

        if snapBack then
            task.delay(0.15, function()
                local charNow = localPlayer.Character
                local hrpNow = charNow and charNow:FindFirstChild("HumanoidRootPart")
                if hrpNow and (hrpNow.Position - targetCF.Position).Magnitude > 4 then
                    placeAtSafezone(charNow, hrpNow, targetCF)
                end
            end)
        end

        return true
    end
end
