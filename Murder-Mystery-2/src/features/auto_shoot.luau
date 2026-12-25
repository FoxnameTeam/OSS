return function(ctx)
    local Hub = ctx.Hub
    local RunService = ctx.RunService
    local localPlayer = ctx.localPlayer
    do
        local CollectionService = game:GetService("CollectionService")

        local function raycastWeapon(origin, direction, extraIgnore)
            if typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" or direction.Magnitude < 1e-4 then
                return nil
            end
            local ignore = {}
            if localPlayer.Character then
                table.insert(ignore, localPlayer.Character)
            end
            if type(extraIgnore) == "table" then
                for _, inst in ipairs(extraIgnore) do
                    if inst then
                        table.insert(ignore, inst)
                    end
                end
            end
            local okTag, tagged = pcall(CollectionService.GetTagged, CollectionService, "WeaponPassthrough")
            if okTag and type(tagged) == "table" then
                for _, inst in ipairs(tagged) do
                    table.insert(ignore, inst)
                end
            end
            local rp = RaycastParams.new()
            rp.FilterType = Enum.RaycastFilterType.Exclude
            rp.FilterDescendantsInstances = ignore
            rp.IgnoreWater = true
            for _ = 1, 6 do
                local hit = workspace:Raycast(origin, direction, rp)
                if hit and hit.Instance and hit.Instance.Transparency >= 0.99 then
                    table.insert(ignore, hit.Instance)
                    rp.FilterDescendantsInstances = ignore
                    continue
                end
                return hit
            end
            return nil
        end

        Hub.CoinFarm.RaycastWeapon = raycastWeapon

        local function fn41()
            local character_ = localPlayer.Character
            if not character_ then
                return nil, false
            end
            local gun = character_:FindFirstChild("Gun")
            if gun and gun:IsA("Tool") then
                return gun, false
            end
            local humanoid = character_:FindFirstChildOfClass("Humanoid")
            local backpack = localPlayer:FindFirstChildOfClass("Backpack")
            local gun2 = backpack and backpack:FindFirstChild("Gun")
            if not (humanoid and gun2 and gun2:IsA("Tool")) then
                return nil, false
            end

            pcall(function()
                humanoid:EquipTool(gun2)
            end)

            for _ = 1, 15 do
                local gun3 = character_:FindFirstChild("Gun")
                if gun3 and gun3:IsA("Tool") then
                    return gun3, true
                end
                task.wait(0.02)
            end

            local equipped = character_:FindFirstChild("Gun")
            return equipped or gun2, equipped ~= nil
        end

        local function fn42(character_, hrp, gun, targetPos)
            local head = character_:FindFirstChild("Head")
            local gunRaycastAttachment = (
                gun and (gun:FindFirstChild("GunRaycastAttachment") or gun:FindFirstChild("GunRaycastAttachment", true))
            )
                or hrp:FindFirstChild("GunRaycastAttachment")
                or hrp:FindFirstChild("GunRaycastAttachment", true)
            local originPos = nil
            if gunRaycastAttachment and gunRaycastAttachment:IsA("Attachment") then
                local attPos = gunRaycastAttachment.WorldPosition
                if
                    not (head and head:IsA("BasePart"))
                    or not raycastWeapon(head.Position, attPos - head.Position, { gun })
                then
                    originPos = attPos
                end
            end
            if not originPos then
                local rightHand = character_:FindFirstChild("RightHand") or character_:FindFirstChild("Right Arm")
                if
                    rightHand
                    and rightHand:IsA("BasePart")
                    and (
                        not (head and head:IsA("BasePart"))
                        or not raycastWeapon(head.Position, rightHand.Position - head.Position, { gun })
                    )
                then
                    originPos = rightHand.Position
                else
                    originPos = (head and head:IsA("BasePart") and head.Position)
                        or (hrp.Position + Vector3.new(0, 1.5, 0))
                end
            end
            if typeof(targetPos) == "Vector3" and (targetPos - originPos).Magnitude > 0.01 then
                return CFrame.lookAt(originPos, targetPos)
            end
            return CFrame.new(originPos)
        end

        local function fn43(arg, arg2, ignoreCooldown, gun, targetCharacter)
            local character_ = localPlayer.Character
            if not character_ or typeof(arg) ~= "Vector3" then
                return false
            end
            if not gun or gun.Parent ~= character_ then
                local resolvedGun, justEquipped = fn41()
                gun = resolvedGun
                if justEquipped then
                    RunService.Heartbeat:Wait()
                    task.wait(0.05)
                end
            end
            if not gun then
                return false
            end

            local shoot = gun:FindFirstChild("Shoot") or gun:FindFirstChild("Shoot", true)
            if not shoot or not shoot:IsA("RemoteEvent") then
                return false
            end
            local lastShotAt = Hub.AutoShootState.lastShotAt
            if not ignoreCooldown and os.clock() - lastShotAt < Hub.AutoShootState.cooldown then
                return false
            end
            local humanoidRootPart = character_:FindFirstChild("HumanoidRootPart")
            if not humanoidRootPart then
                return false
            end
            arg2 = arg2 or Hub.AutoShootState.mode
            local cframe

            if arg2 == "Behind Walls" or arg2 == "Wallbang" or arg2 == "Behind Walls(inaccurate)" then
                local extraIgnore = { targetCharacter, gun }
                local chosenOrigin = arg + Vector3.new(2, 0.35, 0)
                local offsets = {
                    Vector3.new(2, 0.35, 0),
                    Vector3.new(-2, 0.35, 0),
                    Vector3.new(0, 0.35, 2),
                    Vector3.new(0, 0.35, -2),
                    Vector3.new(1.5, 1.5, 1.5),
                    Vector3.new(-1.5, 1.5, -1.5),
                    Vector3.new(0, 2.2, 0),
                }
                for _, off in ipairs(offsets) do
                    local cand = arg + off
                    if
                        not raycastWeapon(arg, off, extraIgnore) and not raycastWeapon(cand, arg - cand, extraIgnore)
                    then
                        chosenOrigin = cand
                        break
                    end
                end
                cframe = (arg - chosenOrigin).Magnitude > 0.01 and CFrame.lookAt(chosenOrigin, arg)
                    or CFrame.new(chosenOrigin)
            else
                cframe = fn42(character_, humanoidRootPart, gun, arg)
            end

            local cframe2 = CFrame.new(arg)
            if not pcall(function()
                shoot:FireServer(cframe, cframe2)
            end) then
                return false
            end
            Hub.AutoShootState.lastShotAt = os.clock()
            return true
        end

        Hub.UpdateAutoShoot = function(arg, arg2, opts)
            local character_ = localPlayer.Character
            if not character_ then
                return false
            end
            local flag7 = character_:FindFirstChild("Gun") ~= nil
            local flag8 = flag7
                or (localPlayer:FindFirstChildOfClass("Backpack") and localPlayer.Backpack:FindFirstChild("Gun") ~= nil)

            if not flag8 then
                local v9 = ctx.fn31()
                if v9 and v9 ~= localPlayer then
                    return false
                end
                if ctx.fn28(localPlayer) ~= "Sheriff" then
                    return false
                end
            end

            arg2 = arg2 or ctx.fn30()
            if not arg2 or not arg2.Character then
                return false
            end

            local ignoreCooldown = type(opts) == "table" and opts.ignoreCooldown == true
            if not ignoreCooldown and os.clock() - Hub.AutoShootState.lastShotAt < Hub.AutoShootState.cooldown then
                return false
            end

            local gun, justEquipped = fn41()
            if not gun then
                return false
            end
            if justEquipped then
                RunService.Heartbeat:Wait()
                task.wait(0.05)
            end

            local character_2 = arg2.Character
            if not character_2 then
                return false
            end
            local humanoid = character_2:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.Health <= 0 then
                return false
            end
            local humanoidRootPart = character_2:FindFirstChild("HumanoidRootPart")
            local aimlockPart = (type(opts) == "table" and opts.targetPart)
                or Hub.AimlockPart
                or Hub.AutoShootState.part
                or "Head"
            local torso = character_2:FindFirstChild(aimlockPart)

            if not torso and aimlockPart == "UpperTorso" then
                torso = character_2:FindFirstChild("Torso")
            elseif not torso and aimlockPart == "Torso" then
                torso = character_2:FindFirstChild("UpperTorso")
            end

            local head = torso or humanoidRootPart or character_2:FindFirstChild("Head")
            if not (humanoidRootPart and head and head:IsA("BasePart")) then
                return false
            end
            arg = arg or Hub.AutoShootState.mode
            local okPing, rawPing = pcall(localPlayer.GetNetworkPing, localPlayer)
            local n2 = math.clamp(okPing and tonumber(rawPing) or 0.05, 0.02, 0.22)
            local assemblyLinearVelocity = humanoidRootPart.AssemblyLinearVelocity
                or head.AssemblyLinearVelocity
                or Vector3.zero

            if assemblyLinearVelocity.Magnitude > 65 then
                assemblyLinearVelocity = assemblyLinearVelocity.Unit * 65
            end

            local moveDirection = humanoid and humanoid.MoveDirection or Vector3.zero
            local walkSpeed = (humanoid and humanoid.WalkSpeed > 0) and humanoid.WalkSpeed or 16

            if moveDirection.Magnitude > 0.1 then
                assemblyLinearVelocity = Vector3.new(
                    moveDirection.X * walkSpeed,
                    assemblyLinearVelocity.Y * 0.65,
                    moveDirection.Z * walkSpeed
                )
            end

            return fn43(
                head.Position + assemblyLinearVelocity * (n2 * 0.9 + (Hub.PredictionStrength or 5) * 10 / 1000),
                arg,
                ignoreCooldown,
                gun,
                character_2
            )
        end

        Hub.TriggerAutoShootInput = function()
            local autoShootState = Hub.AutoShootState
            local now = os.clock()
            if now < autoShootState.nextInputAt then
                return false
            end
            autoShootState.nextInputAt = now + 0.15
            if Hub.UpdateAutoShoot then
                return Hub.UpdateAutoShoot()
            end
            return false
        end

        Hub.ToggleAutoShoot = function(arg)
            Hub.TouchButtons.ToggleAutoShootButton(arg)
        end

        Hub.CoinFarm.shootMurderer = function(arg, opts)
            if arg and Hub.CoinFarm.endRoundGeneration ~= arg then
                return false
            end
            local v9 = Hub.CoinFarm.GetCachedRole(localPlayer)
            local char = localPlayer.Character
            local bp = localPlayer:FindFirstChildOfClass("Backpack")
            local hasGun = (char and char:FindFirstChild("Gun") ~= nil) or (bp and bp:FindFirstChild("Gun") ~= nil)
            if Hub.CoinFarm.endRoundDeathRequested or (v9 ~= "Sheriff" and v9 ~= "Hero" and not hasGun) then
                return false
            end

            if not fn41() then
                return false
            end
            local shootMode = (type(opts) == "table" and opts.mode) or "Behind Walls"
            return Hub.UpdateAutoShoot and Hub.UpdateAutoShoot(shootMode, nil, opts)
        end
    end
end
