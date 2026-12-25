return function(ctx)
    local Hub = ctx.Hub
    local Players = ctx.Players
    local RunService = ctx.RunService
    local UserInputService = ctx.UserInputService
    local cleanupDeadConns = ctx.cleanupDeadConns
    local localPlayer = ctx.localPlayer
    Hub.SetupInfiniteJump = function()
        if Hub.JumpConnection then
            Hub.JumpConnection:Disconnect()
        end

        local lastJumpAt = 0
        Hub.JumpConnection = UserInputService.JumpRequest:Connect(function()
            if not Hub.InfiniteJumpEnabled then
                return
            end
            local now = os.clock()
            if now - lastJumpAt < 0.2 then
                return
            end
            local character_ = localPlayer.Character
            if not character_ then
                return
            end
            local humanoid = character_:FindFirstChildOfClass("Humanoid")

            if humanoid and humanoid:GetState() ~= Enum.HumanoidStateType.Jumping then
                lastJumpAt = now
                humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    end

    Hub.ToggleInfiniteJump = function(infiniteJumpEnabled)
        Hub.InfiniteJumpEnabled = infiniteJumpEnabled

        if infiniteJumpEnabled then
            Hub.SetupInfiniteJump()
        elseif Hub.JumpConnection then
            Hub.JumpConnection:Disconnect()
            Hub.JumpConnection = nil
        end
    end

    if ctx.Window and type(ctx.Window.OnDestroy) == "function" then
        ctx.Window:OnDestroy(function()
            ctx.isTerminated = true
            if ctx.foxnameMM2Runtime and ctx.foxnameMM2Runtime.sessionId == ctx.sessionId then
                ctx.foxnameMM2Runtime.alive = false
                ctx.foxnameMM2Runtime.running = false
                ctx.foxnameMM2Runtime.window = nil
                ctx.foxnameMM2Runtime.windui = nil
            end
            if Hub.CoinFarm and type(Hub.CoinFarm.SetEnabled) == "function" then
                pcall(Hub.CoinFarm.SetEnabled, false)
            end
            if Hub.CoinFarm and type(Hub.CoinFarm.CancelTween) == "function" then
                pcall(Hub.CoinFarm.CancelTween)
            end
            if Hub.CoinFarm and type(Hub.CoinFarm.ReleaseTravelNoclip) == "function" then
                pcall(Hub.CoinFarm.ReleaseTravelNoclip, false)
            end
            if Hub.CoinFarm and type(Hub.CoinFarm.DisableUnder) == "function" then
                pcall(Hub.CoinFarm.DisableUnder)
            end
            if Hub.JumpConnection then
                pcall(function()
                    Hub.JumpConnection:Disconnect()
                end)
                Hub.JumpConnection = nil
            end
            if type(ctx.disconnectAllConns) == "function" then
                pcall(ctx.disconnectAllConns)
            end
        end)
    end

    task.spawn(function()
        RunService.Heartbeat:Wait()

        if ctx.foxnameMM2Runtime.alive and not ctx.isTerminated then
            if Hub.ApplyAutoLoadConfig then
                Hub.ApplyAutoLoadConfig()
            end

            Hub._uiInitYielding = false
            Hub.CoinFarm.ApplyResume()
        else
            Hub._uiInitYielding = false
        end
    end)

    task.spawn(function()
        while true do
            if ctx.foxnameMM2Runtime.alive and not ctx.isTerminated then
                task.wait(30)

                if not (not ctx.foxnameMM2Runtime.alive or false) then
                    cleanupDeadConns()

                    for k in pairs(Hub.NoclipParts) do
                        if not k or not k.Parent then
                            Hub.NoclipParts[k] = nil
                        end
                    end

                    for k, partConnection in pairs(Hub.HitboxExpander.partConnections) do
                        if not k or not k.Parent then
                            if type(partConnection) == "table" then
                                for _, v9 in pairs(partConnection) do
                                    if v9 and v9.Connected then
                                        v9:Disconnect()
                                    end
                                end
                            elseif partConnection and partConnection.Connected then
                                partConnection:Disconnect()
                            end

                            Hub.HitboxExpander.partConnections[k] = nil
                            Hub.HitboxExpander.originals[k] = nil
                        end
                    end

                    for k in pairs(Hub.HitboxExpander.originals) do
                        if not k or not k.Parent then
                            Hub.HitboxExpander.originals[k] = nil
                        end
                    end

                    for k in pairs(Hub.AutoGunTouchPending) do
                        if not k or not k.Parent then
                            Hub.AutoGunTouchPending[k] = nil
                        end
                    end

                    for k in pairs(Hub.CoinFarm.retryUntil) do
                        if not k or not k.Parent then
                            Hub.CoinFarm.retryUntil[k] = nil
                            Hub.CoinFarm.contactAttempts[k] = nil
                            Hub.CoinFarm.coins[k] = nil
                        end
                    end

                    for k, v9 in pairs(Hub.GunESPTable) do
                        if not k or not k.Parent then
                            if v9.TouchedConnection and v9.TouchedConnection.Connected then
                                v9.TouchedConnection:Disconnect()
                            end

                            ctx.fn15(v9.Line)

                            if v9.Billboard then
                                v9.Billboard:Destroy()
                            end

                            if v9.Arrow then
                                v9.Arrow:Destroy()
                            end

                            if v9.ArrowDistance then
                                v9.ArrowDistance:Destroy()
                            end

                            Hub.GunESPTable[k] = nil
                        end
                    end

                    for k in pairs(Hub.ESPTable) do
                        if not k or not k.Parent then
                            ctx.fn32(k)
                            local v9 = Hub.ESPPlayerConnections[k]

                            if v9 then
                                v9:Disconnect()
                            end

                            Hub.ESPPlayerConnections[k] = nil
                        end
                    end

                    for k, frozenPlayer in pairs(Hub.FrozenPlayers) do
                        if not k or k.Parent ~= Players or not frozenPlayer or not frozenPlayer.Parent then
                            Hub.FrozenPlayers[k] = nil
                            Hub.FrozenPlayerReleaseIds[k] = nil
                        end
                    end

                    for k, knifeAuraFrozenPlayer in pairs(Hub.KnifeAuraFrozenPlayers) do
                        if
                            not k
                            or k.Parent ~= Players
                            or not knifeAuraFrozenPlayer
                            or not knifeAuraFrozenPlayer.Parent
                        then
                            Hub.KnifeAuraFrozenPlayers[k] = nil
                        end
                    end

                    continue
                end
            end

            break
        end
    end)

    task.spawn(function()
        while ctx.foxnameMM2Runtime.alive and not ctx.isTerminated and not Hub.MM2StartupDataReady do
            task.wait(0.1)
        end

        if not ctx.foxnameMM2Runtime.alive then
            return
        end
        RunService.Heartbeat:Wait()

        ctx.WindUI:Notify({
            Title = "Welcome user!",
            Content = "Enjoy unlimited fun with us ^^",
            Icon = "check",
            Duration = 1.5,
        })
    end)
end
