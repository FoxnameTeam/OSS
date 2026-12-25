return function(ctx)
    local Hub = ctx.Hub
    local Players = ctx.Players
    local localPlayer = ctx.localPlayer
    Hub.CoinFarm.Worker = function()
        if Hub.CoinFarm.workerRunning then
            return
        end
        Hub.CoinFarm.workerRunning = true

        local function runWorker()
            local character_, humanoid, humanoidRootPart, currentCoin, flag7

            while true do
                local alive = ctx.foxnameMM2Runtime.alive
                local flag8 = alive and not ctx.isTerminated
                local exitTo = nil
                local flag9, flag10, flag11, flag12, flag13, getTargetPosition, str, v8, position, flag14, flag15, v9, v10, n2, n3, flag16

                while flag8 do
                    if not Hub.CoinFarm.enabled then
                        exitTo = 1
                        break
                    elseif Hub.CoinFarm.sheriffFlingBlocking or Hub.FlingActive then
                        exitTo = 2
                        break
                    elseif os.clock() < (Hub.CoinFarm.manualTeleportPauseUntil or 0) then
                        task.wait(0.1)
                        alive = ctx.foxnameMM2Runtime.alive
                        flag8 = alive and not ctx.isTerminated
                    elseif not Hub.RoundState.active then
                        exitTo = 3
                        break
                    else
                        local v11, flag17, startedAt, flag18, sheriffFlingRunning

                        if Hub.CoinFarm.lobbyFarmEnabled then
                            if not Hub.CoinFarm:LobbyFarmCycle() then
                                task.wait(0.1)
                            end
                        elseif Hub.CoinFarm.mode == "Stealth" then
                            if not Hub.CoinFarm:StealthFarmCycle() then
                                task.wait(0.1)
                            end
                        elseif not Hub.RoundState.coinsReady then
                            Hub.CoinFarm.IndexMap()

                            for k in pairs(Hub.CoinFarm.coins) do
                                if Hub.CoinFarm.IsCoinAvailable(k) then
                                    Hub.RoundState.coinsReady = true
                                    break
                                end
                            end

                            if not Hub.RoundState.coinsReady then
                                exitTo = 14
                                break
                            elseif not Hub.CoinFarm.IsLocalPlayerInRound() then
                                exitTo = 15
                                break
                            else
                                v11 = Hub.CoinFarm.GetCachedRole(localPlayer)
                                flag17 = (Hub.CoinFarm.endRoundEnabled or not Hub.CoinFarm.sheriffFlingCompleted)
                                    and v11 == nil

                                if flag17 then
                                    startedAt = Hub.RoundState.startedAt
                                    flag17 = os.clock() - startedAt < 6
                                end

                                if flag17 then
                                    exitTo = 16
                                    break
                                else
                                    flag18 = not Hub.CoinFarm.sheriffFlingCompleted
                                        and not Hub.CoinFarm.bagFull
                                        and (v11 == "Murderer" or v11 == "Innocent")

                                    if flag18 then
                                        Hub.CoinFarm.StartRoundSheriffFling()
                                        sheriffFlingRunning = Hub.CoinFarm.sheriffFlingRunning
                                            or Hub.CoinFarm.sheriffFlingBlocking

                                        if sheriffFlingRunning then
                                            exitTo = 23
                                            break
                                        else
                                            if not Hub.CoinFarm.bagFull then
                                                Hub.CoinFarm.CheckBagFullGui()
                                            end

                                            if Hub.CoinFarm.bagFull then
                                                Hub.CoinFarm.CancelTween()
                                                Hub.CoinFarm.LeaveUnderSafely(nil, true)
                                                Hub.CoinFarm.currentCoin = nil
                                                flag9 = type(Hub.CoinFarm.StartXPFarmWait) == "function"
                                                    and Hub.CoinFarm.StartXPFarmWait()

                                                if not flag9 then
                                                    if Hub.CoinFarm.endRoundEnabled then
                                                        Hub.CoinFarm.SetPhase("Coin bag full")
                                                        Hub.CoinFarm.StartEndRoundAction()
                                                    else
                                                        Hub.CoinFarm.ResetAfterBagFull()
                                                    end
                                                end

                                                task.wait(0.2)
                                                alive = ctx.foxnameMM2Runtime.alive
                                                flag8 = alive and not ctx.isTerminated
                                            elseif not Hub.CoinFarm.IndexMap() then
                                                Hub.CoinFarm.SetPhase("Waiting for map")
                                                task.wait(0.2)
                                                alive = ctx.foxnameMM2Runtime.alive
                                                flag8 = alive and not ctx.isTerminated
                                            else
                                                Hub.CoinFarm.ranThisRound = true
                                                Hub.CoinFarm.SetPhase("Farming")
                                                Hub.CoinFarm.UnequipWeapons()
                                                character_ = localPlayer.Character
                                                humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
                                                humanoidRootPart = character_
                                                    and character_:FindFirstChild("HumanoidRootPart")
                                                flag10 = not humanoid or humanoid.Health <= 0
                                                flag11 = flag10 or not humanoidRootPart

                                                if flag11 then
                                                    humanoid = humanoid
                                                        and humanoid.Health <= 0
                                                        and Hub.CoinFarm.endRoundEnabled
                                                        and Hub.CoinFarm.ranThisRound
                                                        and Hub.CoinFarm.GetCachedRole(localPlayer) ~= "Murderer"

                                                    if humanoid then
                                                        Hub.CoinFarm.endRoundDeathRequested = true
                                                        Hub.CoinFarm.StartEndRoundAction()
                                                    end

                                                    Hub.CoinFarm.CancelTween()
                                                    Hub.CoinFarm.DisableUnder()
                                                    Hub.CoinFarm.currentCoin = nil
                                                    Hub.CoinFarm.SetPhase("Waiting for respawn")
                                                    task.wait(0.2)
                                                    alive = ctx.foxnameMM2Runtime.alive
                                                    flag8 = alive and not ctx.isTerminated
                                                else
                                                    currentCoin = Hub.CoinFarm.currentCoin
                                                    flag12 = not currentCoin
                                                        or not currentCoin.Parent
                                                        or not Hub.CoinFarm.coins[currentCoin]
                                                    flag13 = flag12 or not Hub.CoinFarm.IsCoinAvailable(currentCoin)

                                                    if flag13 then
                                                        if Hub.CoinFarm.escapeCoin == currentCoin then
                                                            Hub.CoinFarm.escapeCoin = nil
                                                            Hub.CoinFarm.escapeUnderActive = false
                                                        end

                                                        currentCoin = Hub.CoinFarm.GetNearestCoin(humanoidRootPart)
                                                        Hub.CoinFarm.currentCoin = currentCoin
                                                    end

                                                    if not currentCoin then
                                                        Hub.CoinFarm.DisableUnder()
                                                        Hub.CoinFarm.SetPhase("Waiting for coin")
                                                        task.wait(0.15)
                                                        alive = ctx.foxnameMM2Runtime.alive
                                                        flag8 = alive and not ctx.isTerminated
                                                    else
                                                        flag7 = Hub.CoinFarm.escapeCoin == currentCoin
                                                        getTargetPosition = Hub.CoinFarm.GetTargetPosition
                                                        str = flag7 and "Under"
                                                        v8 = str or nil
                                                        position = humanoidRootPart.Position

                                                        if
                                                            not (
                                                                (getTargetPosition(
                                                                    character_,
                                                                    humanoidRootPart,
                                                                    currentCoin,
                                                                    v8
                                                                ) - position).Magnitude
                                                                > 2.25
                                                            )
                                                        then
                                                            flag14 = not currentCoin.Parent
                                                                or Hub.CoinFarm.currentCoin ~= currentCoin

                                                            if flag14 then
                                                                alive = ctx.foxnameMM2Runtime.alive
                                                                flag8 = alive and not ctx.isTerminated
                                                            else
                                                                flag15 = Hub.CoinFarm.position == "Under"
                                                                v9 = flag15 or flag7

                                                                if v9 then
                                                                    Hub.CoinFarm.EnableUnder(character_, true, flag7)
                                                                end

                                                                Hub.CoinFarm.SetPhase("Farming")
                                                                v10 = Hub.CoinFarm.contactAttempts[currentCoin]
                                                                n2 = v10 or 0
                                                                n3 = n2 + 1
                                                                Hub.CoinFarm.contactAttempts[currentCoin] = n3
                                                                local isContinuous = Hub.CoinFarm.movementMode
                                                                    == "Continuous"
                                                                Hub.CoinFarm.TouchCoin(
                                                                    character_,
                                                                    humanoidRootPart,
                                                                    currentCoin,
                                                                    isContinuous
                                                                )

                                                                if flag7 then
                                                                    Hub.CoinFarm.escapeCoin = nil
                                                                    Hub.CoinFarm.escapeUnderActive = false

                                                                    if Hub.CoinFarm.position ~= "Under" then
                                                                        Hub.CoinFarm.DisableUnder()
                                                                    end
                                                                end

                                                                if isContinuous then
                                                                    Hub.CoinFarm.retryUntil[currentCoin] = os.clock()
                                                                        + 2.0
                                                                    Hub.CoinFarm.contactAttempts[currentCoin] = nil
                                                                    if
                                                                        Hub.CoinFarm.nextCoin
                                                                        and Hub.CoinFarm.nextCoin.Parent
                                                                        and Hub.CoinFarm.IsCoinAvailable(
                                                                            Hub.CoinFarm.nextCoin
                                                                        )
                                                                    then
                                                                        currentCoin = Hub.CoinFarm.nextCoin
                                                                        Hub.CoinFarm.currentCoin = currentCoin
                                                                        Hub.CoinFarm.nextCoin = nil
                                                                    else
                                                                        currentCoin = nil
                                                                        Hub.CoinFarm.currentCoin = nil
                                                                        Hub.CoinFarm.nextCoin = nil
                                                                    end
                                                                    flag16 = false
                                                                else
                                                                    task.wait(0.3)
                                                                    flag16 = Hub.CoinFarm.currentCoin == currentCoin
                                                                        and Hub.CoinFarm.coins[currentCoin]
                                                                end

                                                                if flag16 then
                                                                    if not (n3 >= 2) then
                                                                        alive = ctx.foxnameMM2Runtime.alive
                                                                        flag8 = alive and not ctx.isTerminated
                                                                    else
                                                                        Hub.CoinFarm.retryUntil[currentCoin] = os.clock()
                                                                            + 1.5
                                                                        Hub.CoinFarm.contactAttempts[currentCoin] = nil
                                                                        Hub.CoinFarm.currentCoin = nil

                                                                        if Hub.CoinFarm.escapeCoin ~= currentCoin then
                                                                            alive = ctx.foxnameMM2Runtime.alive
                                                                            flag8 = alive and not ctx.isTerminated
                                                                        else
                                                                            Hub.CoinFarm.escapeCoin = nil
                                                                            Hub.CoinFarm.escapeUnderActive = false
                                                                            alive = ctx.foxnameMM2Runtime.alive
                                                                            flag8 = alive and not ctx.isTerminated
                                                                        end
                                                                    end
                                                                else
                                                                    alive = ctx.foxnameMM2Runtime.alive
                                                                    flag8 = alive and not ctx.isTerminated
                                                                end
                                                            end
                                                        else
                                                            Hub.CoinFarm.SetPhase("Farming")

                                                            if
                                                                not Hub.CoinFarm.MoveToCoin(
                                                                    character_,
                                                                    humanoidRootPart,
                                                                    currentCoin
                                                                )
                                                            then
                                                                if Hub.CoinFarm.currentCoin == currentCoin then
                                                                    Hub.CoinFarm.currentCoin = nil
                                                                end

                                                                task.wait(0.05)
                                                                alive = ctx.foxnameMM2Runtime.alive
                                                                flag8 = alive and not ctx.isTerminated
                                                            else
                                                                flag14 = not currentCoin.Parent
                                                                    or Hub.CoinFarm.currentCoin ~= currentCoin

                                                                if flag14 then
                                                                    alive = ctx.foxnameMM2Runtime.alive
                                                                    flag8 = alive and not ctx.isTerminated
                                                                else
                                                                    flag15 = Hub.CoinFarm.position == "Under"
                                                                    v9 = flag15 or flag7

                                                                    if v9 then
                                                                        Hub.CoinFarm.EnableUnder(
                                                                            character_,
                                                                            true,
                                                                            flag7
                                                                        )
                                                                    end

                                                                    Hub.CoinFarm.SetPhase("Farming")
                                                                    v10 = Hub.CoinFarm.contactAttempts[currentCoin]
                                                                    n2 = v10 or 0
                                                                    n3 = n2 + 1
                                                                    Hub.CoinFarm.contactAttempts[currentCoin] = n3
                                                                    local isContinuous = Hub.CoinFarm.movementMode
                                                                        == "Continuous"
                                                                    Hub.CoinFarm.TouchCoin(
                                                                        character_,
                                                                        humanoidRootPart,
                                                                        currentCoin,
                                                                        isContinuous
                                                                    )

                                                                    if flag7 then
                                                                        Hub.CoinFarm.escapeCoin = nil
                                                                        Hub.CoinFarm.escapeUnderActive = false

                                                                        if Hub.CoinFarm.position ~= "Under" then
                                                                            Hub.CoinFarm.DisableUnder()
                                                                        end
                                                                    end

                                                                    if isContinuous then
                                                                        Hub.CoinFarm.retryUntil[currentCoin] = os.clock()
                                                                            + 2.0
                                                                        Hub.CoinFarm.contactAttempts[currentCoin] = nil
                                                                        if
                                                                            Hub.CoinFarm.nextCoin
                                                                            and Hub.CoinFarm.nextCoin.Parent
                                                                            and Hub.CoinFarm.IsCoinAvailable(
                                                                                Hub.CoinFarm.nextCoin
                                                                            )
                                                                        then
                                                                            currentCoin = Hub.CoinFarm.nextCoin
                                                                            Hub.CoinFarm.currentCoin = currentCoin
                                                                            Hub.CoinFarm.nextCoin = nil
                                                                        else
                                                                            currentCoin = nil
                                                                            Hub.CoinFarm.currentCoin = nil
                                                                            Hub.CoinFarm.nextCoin = nil
                                                                        end
                                                                        flag16 = false
                                                                    else
                                                                        task.wait(0.3)
                                                                        flag16 = Hub.CoinFarm.currentCoin == currentCoin
                                                                            and Hub.CoinFarm.coins[currentCoin]
                                                                    end

                                                                    if flag16 then
                                                                        if not (n3 >= 2) then
                                                                            alive = ctx.foxnameMM2Runtime.alive
                                                                            flag8 = alive and not ctx.isTerminated
                                                                        else
                                                                            Hub.CoinFarm.retryUntil[currentCoin] = os.clock()
                                                                                + 1.5
                                                                            Hub.CoinFarm.contactAttempts[currentCoin] =
                                                                                nil
                                                                            Hub.CoinFarm.currentCoin = nil

                                                                            if
                                                                                Hub.CoinFarm.escapeCoin ~= currentCoin
                                                                            then
                                                                                alive = ctx.foxnameMM2Runtime.alive
                                                                                flag8 = alive and not ctx.isTerminated
                                                                            else
                                                                                Hub.CoinFarm.escapeCoin = nil
                                                                                Hub.CoinFarm.escapeUnderActive = false
                                                                                alive = ctx.foxnameMM2Runtime.alive
                                                                                flag8 = alive and not ctx.isTerminated
                                                                            end
                                                                        end
                                                                    else
                                                                        alive = ctx.foxnameMM2Runtime.alive
                                                                        flag8 = alive and not ctx.isTerminated
                                                                    end
                                                                end
                                                            end
                                                        end
                                                    end
                                                end
                                            end
                                        end
                                    else
                                        if not Hub.CoinFarm.bagFull then
                                            Hub.CoinFarm.CheckBagFullGui()
                                        end

                                        if Hub.CoinFarm.bagFull then
                                            exitTo = 17
                                            break
                                        elseif not Hub.CoinFarm.IndexMap() then
                                            exitTo = 18
                                            break
                                        else
                                            Hub.CoinFarm.ranThisRound = true
                                            Hub.CoinFarm.SetPhase("Farming")
                                            Hub.CoinFarm.UnequipWeapons()
                                            character_ = localPlayer.Character
                                            humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
                                            humanoidRootPart = character_
                                                and character_:FindFirstChild("HumanoidRootPart")
                                            flag10 = not humanoid or humanoid.Health <= 0
                                            flag11 = flag10 or not humanoidRootPart

                                            if flag11 then
                                                exitTo = 19
                                                break
                                            else
                                                currentCoin = Hub.CoinFarm.currentCoin
                                                flag12 = not currentCoin
                                                    or not currentCoin.Parent
                                                    or not Hub.CoinFarm.coins[currentCoin]
                                                flag13 = flag12 or not Hub.CoinFarm.IsCoinAvailable(currentCoin)

                                                if flag13 then
                                                    if Hub.CoinFarm.escapeCoin == currentCoin then
                                                        Hub.CoinFarm.escapeCoin = nil
                                                        Hub.CoinFarm.escapeUnderActive = false
                                                    end

                                                    currentCoin = Hub.CoinFarm.GetNearestCoin(humanoidRootPart)
                                                    Hub.CoinFarm.currentCoin = currentCoin
                                                end

                                                if not currentCoin then
                                                    exitTo = 20
                                                    break
                                                else
                                                    flag7 = Hub.CoinFarm.escapeCoin == currentCoin
                                                    getTargetPosition = Hub.CoinFarm.GetTargetPosition
                                                    str = flag7 and "Under"
                                                    v8 = str or nil
                                                    position = humanoidRootPart.Position

                                                    if
                                                        not (
                                                            (getTargetPosition(
                                                                character_,
                                                                humanoidRootPart,
                                                                currentCoin,
                                                                v8
                                                            ) - position).Magnitude
                                                            > 2.25
                                                        )
                                                    then
                                                        exitTo = 21
                                                        break
                                                    else
                                                        Hub.CoinFarm.SetPhase("Farming")

                                                        if
                                                            not Hub.CoinFarm.MoveToCoin(
                                                                character_,
                                                                humanoidRootPart,
                                                                currentCoin
                                                            )
                                                        then
                                                            exitTo = 22
                                                            break
                                                        else
                                                            flag14 = not currentCoin.Parent
                                                                or Hub.CoinFarm.currentCoin ~= currentCoin

                                                            if flag14 then
                                                                alive = ctx.foxnameMM2Runtime.alive
                                                                flag8 = alive and not ctx.isTerminated
                                                            else
                                                                flag15 = Hub.CoinFarm.position == "Under"
                                                                v9 = flag15 or flag7

                                                                if v9 then
                                                                    Hub.CoinFarm.EnableUnder(character_, true, flag7)
                                                                end

                                                                Hub.CoinFarm.SetPhase("Farming")
                                                                v10 = Hub.CoinFarm.contactAttempts[currentCoin]
                                                                n2 = v10 or 0
                                                                n3 = n2 + 1
                                                                Hub.CoinFarm.contactAttempts[currentCoin] = n3
                                                                local isContinuous = Hub.CoinFarm.movementMode
                                                                    == "Continuous"
                                                                Hub.CoinFarm.TouchCoin(
                                                                    character_,
                                                                    humanoidRootPart,
                                                                    currentCoin,
                                                                    isContinuous
                                                                )

                                                                if flag7 then
                                                                    Hub.CoinFarm.escapeCoin = nil
                                                                    Hub.CoinFarm.escapeUnderActive = false

                                                                    if Hub.CoinFarm.position ~= "Under" then
                                                                        Hub.CoinFarm.DisableUnder()
                                                                    end
                                                                end

                                                                if isContinuous then
                                                                    Hub.CoinFarm.retryUntil[currentCoin] = os.clock()
                                                                        + 2.0
                                                                    Hub.CoinFarm.contactAttempts[currentCoin] = nil
                                                                    if
                                                                        Hub.CoinFarm.nextCoin
                                                                        and Hub.CoinFarm.nextCoin.Parent
                                                                        and Hub.CoinFarm.IsCoinAvailable(
                                                                            Hub.CoinFarm.nextCoin
                                                                        )
                                                                    then
                                                                        currentCoin = Hub.CoinFarm.nextCoin
                                                                        Hub.CoinFarm.currentCoin = currentCoin
                                                                        Hub.CoinFarm.nextCoin = nil
                                                                    else
                                                                        currentCoin = nil
                                                                        Hub.CoinFarm.currentCoin = nil
                                                                        Hub.CoinFarm.nextCoin = nil
                                                                    end
                                                                    flag16 = false
                                                                else
                                                                    task.wait(0.3)
                                                                    flag16 = Hub.CoinFarm.currentCoin == currentCoin
                                                                        and Hub.CoinFarm.coins[currentCoin]
                                                                end

                                                                if flag16 then
                                                                    if not (n3 >= 2) then
                                                                        alive = ctx.foxnameMM2Runtime.alive
                                                                        flag8 = alive and not ctx.isTerminated
                                                                    else
                                                                        Hub.CoinFarm.retryUntil[currentCoin] = os.clock()
                                                                            + 1.5
                                                                        Hub.CoinFarm.contactAttempts[currentCoin] = nil
                                                                        Hub.CoinFarm.currentCoin = nil

                                                                        if Hub.CoinFarm.escapeCoin ~= currentCoin then
                                                                            alive = ctx.foxnameMM2Runtime.alive
                                                                            flag8 = alive and not ctx.isTerminated
                                                                        else
                                                                            Hub.CoinFarm.escapeCoin = nil
                                                                            Hub.CoinFarm.escapeUnderActive = false
                                                                            alive = ctx.foxnameMM2Runtime.alive
                                                                            flag8 = alive and not ctx.isTerminated
                                                                        end
                                                                    end
                                                                else
                                                                    alive = ctx.foxnameMM2Runtime.alive
                                                                    flag8 = alive and not ctx.isTerminated
                                                                end
                                                            end
                                                        end
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        elseif not Hub.CoinFarm.IsLocalPlayerInRound() then
                            exitTo = 4
                            break
                        else
                            v11 = Hub.CoinFarm.GetCachedRole(localPlayer)
                            flag17 = (Hub.CoinFarm.endRoundEnabled or not Hub.CoinFarm.sheriffFlingCompleted)
                                and v11 == nil

                            if flag17 then
                                startedAt = Hub.RoundState.startedAt
                                flag17 = os.clock() - startedAt < 6
                            end

                            if flag17 then
                                exitTo = 5
                                break
                            else
                                flag18 = not Hub.CoinFarm.sheriffFlingCompleted
                                    and not Hub.CoinFarm.bagFull
                                    and (v11 == "Murderer" or v11 == "Innocent")

                                if flag18 then
                                    Hub.CoinFarm.StartRoundSheriffFling()
                                    sheriffFlingRunning = Hub.CoinFarm.sheriffFlingRunning
                                        or Hub.CoinFarm.sheriffFlingBlocking

                                    if sheriffFlingRunning then
                                        exitTo = 7
                                        break
                                    else
                                        if not Hub.CoinFarm.bagFull then
                                            Hub.CoinFarm.CheckBagFullGui()
                                        end

                                        if Hub.CoinFarm.bagFull then
                                            exitTo = 8
                                            break
                                        elseif not Hub.CoinFarm.IndexMap() then
                                            exitTo = 9
                                            break
                                        else
                                            Hub.CoinFarm.ranThisRound = true
                                            Hub.CoinFarm.SetPhase("Farming")
                                            Hub.CoinFarm.UnequipWeapons()
                                            character_ = localPlayer.Character
                                            humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
                                            humanoidRootPart = character_
                                                and character_:FindFirstChild("HumanoidRootPart")
                                            flag10 = not humanoid or humanoid.Health <= 0
                                            flag11 = flag10 or not humanoidRootPart

                                            if flag11 then
                                                exitTo = 10
                                                break
                                            else
                                                currentCoin = Hub.CoinFarm.currentCoin
                                                flag12 = not currentCoin
                                                    or not currentCoin.Parent
                                                    or not Hub.CoinFarm.coins[currentCoin]
                                                flag13 = flag12 or not Hub.CoinFarm.IsCoinAvailable(currentCoin)

                                                if flag13 then
                                                    if Hub.CoinFarm.escapeCoin == currentCoin then
                                                        Hub.CoinFarm.escapeCoin = nil
                                                        Hub.CoinFarm.escapeUnderActive = false
                                                    end

                                                    currentCoin = Hub.CoinFarm.GetNearestCoin(humanoidRootPart)
                                                    Hub.CoinFarm.currentCoin = currentCoin
                                                end

                                                if not currentCoin then
                                                    exitTo = 11
                                                    break
                                                else
                                                    flag7 = Hub.CoinFarm.escapeCoin == currentCoin
                                                    getTargetPosition = Hub.CoinFarm.GetTargetPosition
                                                    str = flag7 and "Under"
                                                    v8 = str or nil
                                                    position = humanoidRootPart.Position

                                                    if
                                                        not (
                                                            (getTargetPosition(
                                                                character_,
                                                                humanoidRootPart,
                                                                currentCoin,
                                                                v8
                                                            ) - position).Magnitude
                                                            > 2.25
                                                        )
                                                    then
                                                        exitTo = 12
                                                        break
                                                    else
                                                        Hub.CoinFarm.SetPhase("Farming")

                                                        if
                                                            not Hub.CoinFarm.MoveToCoin(
                                                                character_,
                                                                humanoidRootPart,
                                                                currentCoin
                                                            )
                                                        then
                                                            exitTo = 13
                                                            break
                                                        else
                                                            flag14 = not currentCoin.Parent
                                                                or Hub.CoinFarm.currentCoin ~= currentCoin

                                                            if flag14 then
                                                                alive = ctx.foxnameMM2Runtime.alive
                                                                flag8 = alive and not ctx.isTerminated
                                                            else
                                                                flag15 = Hub.CoinFarm.position == "Under"
                                                                v9 = flag15 or flag7

                                                                if v9 then
                                                                    Hub.CoinFarm.EnableUnder(character_, true, flag7)
                                                                end

                                                                Hub.CoinFarm.SetPhase("Farming")
                                                                v10 = Hub.CoinFarm.contactAttempts[currentCoin]
                                                                n2 = v10 or 0
                                                                n3 = n2 + 1
                                                                Hub.CoinFarm.contactAttempts[currentCoin] = n3
                                                                local isContinuous = Hub.CoinFarm.movementMode
                                                                    == "Continuous"
                                                                Hub.CoinFarm.TouchCoin(
                                                                    character_,
                                                                    humanoidRootPart,
                                                                    currentCoin,
                                                                    isContinuous
                                                                )

                                                                if flag7 then
                                                                    Hub.CoinFarm.escapeCoin = nil
                                                                    Hub.CoinFarm.escapeUnderActive = false

                                                                    if Hub.CoinFarm.position ~= "Under" then
                                                                        Hub.CoinFarm.DisableUnder()
                                                                    end
                                                                end

                                                                if isContinuous then
                                                                    Hub.CoinFarm.retryUntil[currentCoin] = os.clock()
                                                                        + 2.0
                                                                    Hub.CoinFarm.contactAttempts[currentCoin] = nil
                                                                    if
                                                                        Hub.CoinFarm.nextCoin
                                                                        and Hub.CoinFarm.nextCoin.Parent
                                                                        and Hub.CoinFarm.IsCoinAvailable(
                                                                            Hub.CoinFarm.nextCoin
                                                                        )
                                                                    then
                                                                        currentCoin = Hub.CoinFarm.nextCoin
                                                                        Hub.CoinFarm.currentCoin = currentCoin
                                                                        Hub.CoinFarm.nextCoin = nil
                                                                    else
                                                                        currentCoin = nil
                                                                        Hub.CoinFarm.currentCoin = nil
                                                                        Hub.CoinFarm.nextCoin = nil
                                                                    end
                                                                    flag16 = false
                                                                else
                                                                    task.wait(0.3)
                                                                    flag16 = Hub.CoinFarm.currentCoin == currentCoin
                                                                        and Hub.CoinFarm.coins[currentCoin]
                                                                end

                                                                if flag16 then
                                                                    if not (n3 >= 2) then
                                                                        alive = ctx.foxnameMM2Runtime.alive
                                                                        flag8 = alive and not ctx.isTerminated
                                                                    else
                                                                        Hub.CoinFarm.retryUntil[currentCoin] = os.clock()
                                                                            + 1.5
                                                                        Hub.CoinFarm.contactAttempts[currentCoin] = nil
                                                                        Hub.CoinFarm.currentCoin = nil

                                                                        if Hub.CoinFarm.escapeCoin ~= currentCoin then
                                                                            alive = ctx.foxnameMM2Runtime.alive
                                                                            flag8 = alive and not ctx.isTerminated
                                                                        else
                                                                            Hub.CoinFarm.escapeCoin = nil
                                                                            Hub.CoinFarm.escapeUnderActive = false
                                                                            alive = ctx.foxnameMM2Runtime.alive
                                                                            flag8 = alive and not ctx.isTerminated
                                                                        end
                                                                    end
                                                                else
                                                                    alive = ctx.foxnameMM2Runtime.alive
                                                                    flag8 = alive and not ctx.isTerminated
                                                                end
                                                            end
                                                        end
                                                    end
                                                end
                                            end
                                        end
                                    end
                                else
                                    exitTo = 6
                                    break
                                end
                            end
                        end
                    end
                end

                if exitTo == 1 then
                    Hub.CoinFarm.ReleaseTravelNoclip(false)
                    task.wait(0.2)
                    continue
                end

                if exitTo == 2 then
                    Hub.CoinFarm.CancelTween()
                    Hub.CoinFarm.ReleaseTravelNoclip(true)
                    Hub.CoinFarm.DisableUnder()
                    Hub.CoinFarm.currentCoin = nil
                    task.wait(0.1)
                    continue
                end

                if exitTo == 3 then
                    Hub.CoinFarm.CancelTween()
                    Hub.CoinFarm.ReleaseTravelNoclip(false)
                    Hub.CoinFarm.DisableUnder()
                    local serverHopLowPlayers = Hub.CoinFarm.serverHopLowPlayers

                    if serverHopLowPlayers then
                        local serverHopPlayerThreshold = Hub.CoinFarm.serverHopPlayerThreshold
                        serverHopLowPlayers = #Players:GetPlayers() <= serverHopPlayerThreshold
                    end

                    if
                        serverHopLowPlayers
                            and type(Hub.CoinFarm.StartLowPlayerServerHop) == "function"
                            and Hub.CoinFarm.StartLowPlayerServerHop()
                        or Hub.CoinFarm.serverHopRunning
                    then
                        task.wait(1)
                    else
                        Hub.CoinFarm.SetPhase("Waiting for round")
                        task.wait(0.2)
                    end

                    continue
                end

                if exitTo == 4 then
                    Hub.CoinFarm.CancelTween()
                    Hub.CoinFarm.ReleaseTravelNoclip(false)
                    Hub.CoinFarm.DisableUnder()
                    Hub.CoinFarm.currentCoin = nil
                    Hub.CoinFarm.SetPhase("Waiting for round")
                    task.wait(0.2)
                    continue
                end

                if exitTo == 5 then
                    if not Hub.CoinFarm.MaintainPreCoinHover("Waiting for role") then
                        Hub.CoinFarm.SetPhase("Waiting for role")
                    end
                    task.wait(0.1)
                    continue
                end

                if exitTo == 6 then
                    if not Hub.CoinFarm.bagFull then
                        Hub.CoinFarm.CheckBagFullGui()
                    end

                    if Hub.CoinFarm.bagFull then
                        Hub.CoinFarm.CancelTween()
                        Hub.CoinFarm.LeaveUnderSafely(nil, true)
                        Hub.CoinFarm.currentCoin = nil
                        flag9 = type(Hub.CoinFarm.StartXPFarmWait) == "function" and Hub.CoinFarm.StartXPFarmWait()

                        if not flag9 then
                            if Hub.CoinFarm.endRoundEnabled then
                                Hub.CoinFarm.SetPhase("Coin bag full")
                                Hub.CoinFarm.StartEndRoundAction()
                            else
                                Hub.CoinFarm.ResetAfterBagFull()
                            end
                        end

                        task.wait(0.2)
                    elseif not Hub.CoinFarm.IndexMap() then
                        Hub.CoinFarm.SetPhase("Waiting for map")
                        task.wait(0.2)
                    else
                        Hub.CoinFarm.ranThisRound = true
                        Hub.CoinFarm.SetPhase("Farming")
                        character_ = localPlayer.Character
                        humanoid = character_ and character_:FindFirstChildOfClass("Humanoid")
                        humanoidRootPart = character_ and character_:FindFirstChild("HumanoidRootPart")
                        flag10 = not humanoid or humanoid.Health <= 0
                        flag11 = flag10 or not humanoidRootPart

                        if flag11 then
                            humanoid = humanoid
                                and humanoid.Health <= 0
                                and Hub.CoinFarm.endRoundEnabled
                                and Hub.CoinFarm.ranThisRound
                                and Hub.CoinFarm.GetCachedRole(localPlayer) ~= "Murderer"

                            if humanoid then
                                Hub.CoinFarm.endRoundDeathRequested = true
                                Hub.CoinFarm.StartEndRoundAction()
                            end

                            Hub.CoinFarm.CancelTween()
                            Hub.CoinFarm.DisableUnder()
                            Hub.CoinFarm.currentCoin = nil
                            Hub.CoinFarm.SetPhase("Waiting for respawn")
                            task.wait(0.2)
                        else
                            currentCoin = Hub.CoinFarm.currentCoin
                            flag12 = not currentCoin or not currentCoin.Parent or not Hub.CoinFarm.coins[currentCoin]
                            flag13 = flag12 or not Hub.CoinFarm.IsCoinAvailable(currentCoin)

                            if flag13 then
                                if Hub.CoinFarm.escapeCoin == currentCoin then
                                    Hub.CoinFarm.escapeCoin = nil
                                    Hub.CoinFarm.escapeUnderActive = false
                                end

                                currentCoin = Hub.CoinFarm.GetNearestCoin(humanoidRootPart)
                                Hub.CoinFarm.currentCoin = currentCoin
                            end

                            if not currentCoin then
                                Hub.CoinFarm.DisableUnder()
                                Hub.CoinFarm.SetPhase("Waiting for coin")
                                task.wait(0.15)
                            else
                                flag7 = Hub.CoinFarm.escapeCoin == currentCoin
                                getTargetPosition = Hub.CoinFarm.GetTargetPosition
                                str = flag7 and "Under"
                                v8 = str or nil
                                position = humanoidRootPart.Position

                                if
                                    not (
                                        (getTargetPosition(character_, humanoidRootPart, currentCoin, v8) - position).Magnitude
                                        > 2.25
                                    )
                                then
                                    flag14 = not currentCoin.Parent or Hub.CoinFarm.currentCoin ~= currentCoin

                                    if not flag14 then
                                        flag15 = Hub.CoinFarm.position == "Under"
                                        v9 = flag15 or flag7

                                        if v9 then
                                            Hub.CoinFarm.EnableUnder(character_, true, flag7)
                                        end

                                        Hub.CoinFarm.SetPhase("Farming")
                                        v10 = Hub.CoinFarm.contactAttempts[currentCoin]
                                        n2 = v10 or 0
                                        n3 = n2 + 1
                                        Hub.CoinFarm.contactAttempts[currentCoin] = n3
                                        local isContinuous = Hub.CoinFarm.movementMode == "Continuous"
                                        Hub.CoinFarm.TouchCoin(character_, humanoidRootPart, currentCoin, isContinuous)

                                        if flag7 then
                                            Hub.CoinFarm.escapeCoin = nil
                                            Hub.CoinFarm.escapeUnderActive = false

                                            if Hub.CoinFarm.position ~= "Under" then
                                                Hub.CoinFarm.DisableUnder()
                                            end
                                        end

                                        if isContinuous then
                                            Hub.CoinFarm.retryUntil[currentCoin] = os.clock() + 2.0
                                            Hub.CoinFarm.contactAttempts[currentCoin] = nil
                                            if
                                                Hub.CoinFarm.nextCoin
                                                and Hub.CoinFarm.nextCoin.Parent
                                                and Hub.CoinFarm.IsCoinAvailable(Hub.CoinFarm.nextCoin)
                                            then
                                                currentCoin = Hub.CoinFarm.nextCoin
                                                Hub.CoinFarm.currentCoin = currentCoin
                                                Hub.CoinFarm.nextCoin = nil
                                            else
                                                currentCoin = nil
                                                Hub.CoinFarm.currentCoin = nil
                                                Hub.CoinFarm.nextCoin = nil
                                            end
                                            flag16 = false
                                        else
                                            task.wait(0.3)
                                            flag16 = Hub.CoinFarm.currentCoin == currentCoin
                                                and Hub.CoinFarm.coins[currentCoin]
                                        end

                                        if flag16 then
                                            if n3 >= 2 then
                                                Hub.CoinFarm.retryUntil[currentCoin] = os.clock() + 1.5
                                                Hub.CoinFarm.contactAttempts[currentCoin] = nil
                                                Hub.CoinFarm.currentCoin = nil

                                                if Hub.CoinFarm.escapeCoin == currentCoin then
                                                    Hub.CoinFarm.escapeCoin = nil
                                                    Hub.CoinFarm.escapeUnderActive = false
                                                end
                                            end
                                        end
                                    end
                                else
                                    Hub.CoinFarm.SetPhase("Farming")

                                    if not Hub.CoinFarm.MoveToCoin(character_, humanoidRootPart, currentCoin) then
                                        if Hub.CoinFarm.currentCoin == currentCoin then
                                            Hub.CoinFarm.currentCoin = nil
                                        end

                                        task.wait(0.05)
                                    else
                                        flag14 = not currentCoin.Parent or Hub.CoinFarm.currentCoin ~= currentCoin

                                        if not flag14 then
                                            flag15 = Hub.CoinFarm.position == "Under"
                                            v9 = flag15 or flag7

                                            if v9 then
                                                Hub.CoinFarm.EnableUnder(character_, true, flag7)
                                            end

                                            Hub.CoinFarm.SetPhase("Farming")
                                            v10 = Hub.CoinFarm.contactAttempts[currentCoin]
                                            n2 = v10 or 0
                                            n3 = n2 + 1
                                            Hub.CoinFarm.contactAttempts[currentCoin] = n3
                                            local isContinuous = Hub.CoinFarm.movementMode == "Continuous"
                                            Hub.CoinFarm.TouchCoin(
                                                character_,
                                                humanoidRootPart,
                                                currentCoin,
                                                isContinuous
                                            )

                                            if flag7 then
                                                Hub.CoinFarm.escapeCoin = nil
                                                Hub.CoinFarm.escapeUnderActive = false

                                                if Hub.CoinFarm.position ~= "Under" then
                                                    Hub.CoinFarm.DisableUnder()
                                                end
                                            end

                                            if isContinuous then
                                                Hub.CoinFarm.retryUntil[currentCoin] = os.clock() + 2.0
                                                Hub.CoinFarm.contactAttempts[currentCoin] = nil
                                                if
                                                    Hub.CoinFarm.nextCoin
                                                    and Hub.CoinFarm.nextCoin.Parent
                                                    and Hub.CoinFarm.IsCoinAvailable(Hub.CoinFarm.nextCoin)
                                                then
                                                    currentCoin = Hub.CoinFarm.nextCoin
                                                    Hub.CoinFarm.currentCoin = currentCoin
                                                    Hub.CoinFarm.nextCoin = nil
                                                else
                                                    currentCoin = nil
                                                    Hub.CoinFarm.currentCoin = nil
                                                    Hub.CoinFarm.nextCoin = nil
                                                end
                                                flag16 = false
                                            else
                                                task.wait(0.3)
                                                flag16 = Hub.CoinFarm.currentCoin == currentCoin
                                                    and Hub.CoinFarm.coins[currentCoin]
                                            end

                                            if flag16 then
                                                if n3 >= 2 then
                                                    Hub.CoinFarm.retryUntil[currentCoin] = os.clock() + 1.5
                                                    Hub.CoinFarm.contactAttempts[currentCoin] = nil
                                                    Hub.CoinFarm.currentCoin = nil

                                                    if Hub.CoinFarm.escapeCoin == currentCoin then
                                                        Hub.CoinFarm.escapeCoin = nil
                                                        Hub.CoinFarm.escapeUnderActive = false
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end

                    continue
                end

                if exitTo == 7 then
                    Hub.CoinFarm.CancelTween()
                    Hub.CoinFarm.DisableUnder()
                    Hub.CoinFarm.currentCoin = nil
                    task.wait(0.1)
                    continue
                end

                if exitTo == 8 then
                    Hub.CoinFarm.CancelTween()
                    Hub.CoinFarm.LeaveUnderSafely(nil, true)
                    Hub.CoinFarm.ReleaseTravelNoclip(true)
                    Hub.CoinFarm.currentCoin = nil
                    flag9 = type(Hub.CoinFarm.StartXPFarmWait) == "function" and Hub.CoinFarm.StartXPFarmWait()

                    if not flag9 then
                        if Hub.CoinFarm.endRoundEnabled then
                            Hub.CoinFarm.SetPhase("Coin bag full")
                            Hub.CoinFarm.StartEndRoundAction()
                        else
                            Hub.CoinFarm.ResetAfterBagFull()
                        end
                    end

                    task.wait(0.2)
                    continue
                end

                if exitTo == 9 then
                    if not Hub.CoinFarm.MaintainPreCoinHover("Waiting for map") then
                        Hub.CoinFarm.SetPhase("Waiting for map")
                    end
                    task.wait(0.2)
                    continue
                end

                if exitTo == 10 then
                    humanoid = humanoid
                        and humanoid.Health <= 0
                        and Hub.CoinFarm.endRoundEnabled
                        and Hub.CoinFarm.ranThisRound
                        and Hub.CoinFarm.GetCachedRole(localPlayer) ~= "Murderer"

                    if humanoid then
                        Hub.CoinFarm.endRoundDeathRequested = true
                        Hub.CoinFarm.StartEndRoundAction()
                    end

                    Hub.CoinFarm.CancelTween()
                    Hub.CoinFarm.DisableUnder()
                    Hub.CoinFarm.currentCoin = nil
                    Hub.CoinFarm.SetPhase("Waiting for respawn")
                    task.wait(0.2)
                    continue
                end

                if exitTo == 11 then
                    if not Hub.CoinFarm.bagFull then
                        Hub.CoinFarm.CheckBagFullGui()
                    end
                    if Hub.CoinFarm.bagFull then
                        Hub.CoinFarm.CancelTween()
                        Hub.CoinFarm.LeaveUnderSafely(nil, true)
                        Hub.CoinFarm.ReleaseTravelNoclip(true)
                        Hub.CoinFarm.currentCoin = nil
                        if
                            not (type(Hub.CoinFarm.StartXPFarmWait) == "function" and Hub.CoinFarm.StartXPFarmWait())
                        then
                            if Hub.CoinFarm.endRoundEnabled then
                                Hub.CoinFarm.SetPhase("Coin bag full")
                                Hub.CoinFarm.StartEndRoundAction()
                            else
                                Hub.CoinFarm.ResetAfterBagFull()
                            end
                        end
                        task.wait(0.2)
                        continue
                    end
                    if not Hub.CoinFarm.MaintainPreCoinHover("Waiting for coin") then
                        Hub.CoinFarm.ReleaseTravelNoclip(true)
                        Hub.CoinFarm.DisableUnder()
                        Hub.CoinFarm.SetPhase("Waiting for coin")
                    end
                    task.wait(0.15)
                    continue
                end

                if exitTo == 12 then
                    flag14 = not currentCoin.Parent or Hub.CoinFarm.currentCoin ~= currentCoin
                    if flag14 then
                        continue
                    end
                    Hub.CoinFarm.preCoinHoverActive = false
                    flag15 = Hub.CoinFarm.position == "Under"
                    v9 = flag15 or flag7

                    if v9 then
                        Hub.CoinFarm.EnableUnder(character_, true, flag7)
                    end

                    Hub.CoinFarm.SetPhase("Farming")
                    v10 = Hub.CoinFarm.contactAttempts[currentCoin]
                    n2 = v10 or 0
                    n3 = n2 + 1
                    Hub.CoinFarm.contactAttempts[currentCoin] = n3
                    local isContinuous = Hub.CoinFarm.movementMode == "Continuous"
                    Hub.CoinFarm.TouchCoin(character_, humanoidRootPart, currentCoin, isContinuous)

                    if flag7 then
                        Hub.CoinFarm.escapeCoin = nil
                        Hub.CoinFarm.escapeUnderActive = false

                        if Hub.CoinFarm.position ~= "Under" then
                            Hub.CoinFarm.DisableUnder()
                        end
                    end

                    if isContinuous then
                        Hub.CoinFarm.retryUntil[currentCoin] = os.clock() + 2.0
                        Hub.CoinFarm.contactAttempts[currentCoin] = nil
                        if
                            Hub.CoinFarm.nextCoin
                            and Hub.CoinFarm.nextCoin.Parent
                            and Hub.CoinFarm.IsCoinAvailable(Hub.CoinFarm.nextCoin)
                        then
                            currentCoin = Hub.CoinFarm.nextCoin
                            Hub.CoinFarm.currentCoin = currentCoin
                            Hub.CoinFarm.nextCoin = nil
                        else
                            currentCoin = nil
                            Hub.CoinFarm.currentCoin = nil
                            Hub.CoinFarm.nextCoin = nil
                        end
                        flag16 = false
                    else
                        task.wait(0.3)
                        flag16 = Hub.CoinFarm.currentCoin == currentCoin and Hub.CoinFarm.coins[currentCoin]
                    end
                    if not flag16 then
                        continue
                    end

                    if not (n3 >= 2) then
                        continue
                    end
                    Hub.CoinFarm.retryUntil[currentCoin] = os.clock() + 1.5
                    Hub.CoinFarm.contactAttempts[currentCoin] = nil
                    Hub.CoinFarm.currentCoin = nil
                    if Hub.CoinFarm.escapeCoin ~= currentCoin then
                        continue
                    end
                    Hub.CoinFarm.escapeCoin = nil
                    Hub.CoinFarm.escapeUnderActive = false
                    continue
                end

                if exitTo == 13 then
                    if Hub.CoinFarm.currentCoin == currentCoin then
                        Hub.CoinFarm.currentCoin = nil
                    end

                    task.wait(0.05)
                    continue
                end

                if exitTo == 14 then
                    if not Hub.CoinFarm.bagFull then
                        Hub.CoinFarm.CheckBagFullGui()
                    end
                    if Hub.CoinFarm.bagFull then
                        Hub.CoinFarm.CancelTween()
                        Hub.CoinFarm.LeaveUnderSafely(nil, true)
                        Hub.CoinFarm.ReleaseTravelNoclip(true)
                        Hub.CoinFarm.currentCoin = nil
                        if
                            not (type(Hub.CoinFarm.StartXPFarmWait) == "function" and Hub.CoinFarm.StartXPFarmWait())
                        then
                            if Hub.CoinFarm.endRoundEnabled then
                                Hub.CoinFarm.SetPhase("Coin bag full")
                                Hub.CoinFarm.StartEndRoundAction()
                            else
                                Hub.CoinFarm.ResetAfterBagFull()
                            end
                        end
                        task.wait(0.2)
                        continue
                    end
                    if not Hub.CoinFarm.MaintainPreCoinHover("Waiting for coins") then
                        local character_2 = localPlayer.Character
                        character_2 = character_2 and character_2:FindFirstChild("HumanoidRootPart")
                        local v11 = Hub.CoinFarm.GetNearbyMurderer(character_2)

                        if v11 then
                            Hub.CoinFarm.EscapeMurderer(character_2, v11)
                        end

                        Hub.CoinFarm.CancelTween()
                        Hub.CoinFarm.ReleaseTravelNoclip(true)
                        Hub.CoinFarm.DisableUnder()
                        Hub.CoinFarm.SetPhase("Waiting for coins")
                    end
                    task.wait(0.2)
                    continue
                end

                if exitTo == 15 then
                    Hub.CoinFarm.CancelTween()
                    Hub.CoinFarm.ReleaseTravelNoclip(false)
                    Hub.CoinFarm.DisableUnder()
                    Hub.CoinFarm.currentCoin = nil
                    Hub.CoinFarm.SetPhase("Waiting for round")
                    task.wait(0.2)
                    continue
                end

                if exitTo == 16 then
                    if not Hub.CoinFarm.MaintainPreCoinHover("Waiting for role") then
                        Hub.CoinFarm.SetPhase("Waiting for role")
                    end
                    task.wait(0.1)
                    continue
                end

                if exitTo == 17 then
                    Hub.CoinFarm.CancelTween()
                    Hub.CoinFarm.LeaveUnderSafely(nil, true)
                    Hub.CoinFarm.ReleaseTravelNoclip(true)
                    Hub.CoinFarm.currentCoin = nil
                    flag9 = type(Hub.CoinFarm.StartXPFarmWait) == "function" and Hub.CoinFarm.StartXPFarmWait()

                    if not flag9 then
                        if Hub.CoinFarm.endRoundEnabled then
                            Hub.CoinFarm.SetPhase("Coin bag full")
                            Hub.CoinFarm.StartEndRoundAction()
                        else
                            Hub.CoinFarm.ResetAfterBagFull()
                        end
                    end

                    task.wait(0.2)
                    continue
                end

                if exitTo == 18 then
                    if not Hub.CoinFarm.MaintainPreCoinHover("Waiting for map") then
                        Hub.CoinFarm.SetPhase("Waiting for map")
                    end
                    task.wait(0.2)
                    continue
                end

                if exitTo == 19 then
                    humanoid = humanoid
                        and humanoid.Health <= 0
                        and Hub.CoinFarm.endRoundEnabled
                        and Hub.CoinFarm.ranThisRound
                        and Hub.CoinFarm.GetCachedRole(localPlayer) ~= "Murderer"

                    if humanoid then
                        Hub.CoinFarm.endRoundDeathRequested = true
                        Hub.CoinFarm.StartEndRoundAction()
                    end

                    Hub.CoinFarm.CancelTween()
                    Hub.CoinFarm.ReleaseTravelNoclip(false)
                    Hub.CoinFarm.DisableUnder()
                    Hub.CoinFarm.currentCoin = nil
                    Hub.CoinFarm.SetPhase("Waiting for respawn")
                    task.wait(0.2)
                    continue
                end

                if exitTo == 20 then
                    if not Hub.CoinFarm.bagFull then
                        Hub.CoinFarm.CheckBagFullGui()
                    end
                    if Hub.CoinFarm.bagFull then
                        Hub.CoinFarm.CancelTween()
                        Hub.CoinFarm.LeaveUnderSafely(nil, true)
                        Hub.CoinFarm.ReleaseTravelNoclip(true)
                        Hub.CoinFarm.currentCoin = nil
                        if
                            not (type(Hub.CoinFarm.StartXPFarmWait) == "function" and Hub.CoinFarm.StartXPFarmWait())
                        then
                            if Hub.CoinFarm.endRoundEnabled then
                                Hub.CoinFarm.SetPhase("Coin bag full")
                                Hub.CoinFarm.StartEndRoundAction()
                            else
                                Hub.CoinFarm.ResetAfterBagFull()
                            end
                        end
                        task.wait(0.2)
                        continue
                    end
                    if not Hub.CoinFarm.MaintainPreCoinHover("Waiting for coin") then
                        Hub.CoinFarm.ReleaseTravelNoclip(true)
                        Hub.CoinFarm.DisableUnder()
                        Hub.CoinFarm.SetPhase("Waiting for coin")
                    end
                    task.wait(0.15)
                    continue
                end

                if exitTo == 21 then
                    flag14 = not currentCoin.Parent or Hub.CoinFarm.currentCoin ~= currentCoin
                    if flag14 then
                        continue
                    end
                    Hub.CoinFarm.preCoinHoverActive = false
                    flag15 = Hub.CoinFarm.position == "Under"
                    v9 = flag15 or flag7

                    if v9 then
                        Hub.CoinFarm.EnableUnder(character_, true, flag7)
                    end

                    Hub.CoinFarm.SetPhase("Farming")
                    v10 = Hub.CoinFarm.contactAttempts[currentCoin]
                    n2 = v10 or 0
                    n3 = n2 + 1
                    Hub.CoinFarm.contactAttempts[currentCoin] = n3
                    local isContinuous = Hub.CoinFarm.movementMode == "Continuous"
                    Hub.CoinFarm.TouchCoin(character_, humanoidRootPart, currentCoin, isContinuous)

                    if flag7 then
                        Hub.CoinFarm.escapeCoin = nil
                        Hub.CoinFarm.escapeUnderActive = false

                        if Hub.CoinFarm.position ~= "Under" then
                            Hub.CoinFarm.DisableUnder()
                        end
                    end

                    if isContinuous then
                        Hub.CoinFarm.retryUntil[currentCoin] = os.clock() + 2.0
                        Hub.CoinFarm.contactAttempts[currentCoin] = nil
                        if
                            Hub.CoinFarm.nextCoin
                            and Hub.CoinFarm.nextCoin.Parent
                            and Hub.CoinFarm.IsCoinAvailable(Hub.CoinFarm.nextCoin)
                        then
                            currentCoin = Hub.CoinFarm.nextCoin
                            Hub.CoinFarm.currentCoin = currentCoin
                            Hub.CoinFarm.nextCoin = nil
                        else
                            currentCoin = nil
                            Hub.CoinFarm.currentCoin = nil
                            Hub.CoinFarm.nextCoin = nil
                        end
                        flag16 = false
                    else
                        task.wait(0.3)
                        flag16 = Hub.CoinFarm.currentCoin == currentCoin and Hub.CoinFarm.coins[currentCoin]
                    end
                    if not flag16 then
                        continue
                    end

                    if not (n3 >= 2) then
                        continue
                    end
                    Hub.CoinFarm.retryUntil[currentCoin] = os.clock() + 1.5
                    Hub.CoinFarm.contactAttempts[currentCoin] = nil
                    Hub.CoinFarm.currentCoin = nil
                    if Hub.CoinFarm.escapeCoin ~= currentCoin then
                        continue
                    end
                    Hub.CoinFarm.escapeCoin = nil
                    Hub.CoinFarm.escapeUnderActive = false
                    continue
                end

                if exitTo == 22 then
                    if Hub.CoinFarm.currentCoin == currentCoin then
                        Hub.CoinFarm.currentCoin = nil
                    end

                    task.wait(0.05)
                    continue
                end

                if exitTo == 23 then
                    Hub.CoinFarm.CancelTween()
                    Hub.CoinFarm.ReleaseTravelNoclip(true)
                    Hub.CoinFarm.DisableUnder()
                    Hub.CoinFarm.currentCoin = nil
                    task.wait(0.1)
                    continue
                end

                break
            end
        end

        while ctx.foxnameMM2Runtime.alive and not ctx.isTerminated do
            local ok, err = pcall(runWorker)
            if ok then
                break
            end
            warn("[Foxname] CoinFarm worker recovered from error: " .. tostring(err))
            pcall(Hub.CoinFarm.CancelTween)
            pcall(Hub.CoinFarm.ReleaseTravelNoclip, false)
            pcall(Hub.CoinFarm.DisableUnder)
            task.wait(0.5)
        end

        if Hub.CoinFarm.lobbyFarmEnabled or Hub.CoinFarm.mode == "Stealth" then
            Hub.CoinFarm.DisableUnder()
            local char = localPlayer and localPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.PlatformStand = false
            end
        end
        Hub.CoinFarm.ReleaseTravelNoclip(false)
        Hub.CoinFarm.workerRunning = false
    end
end
