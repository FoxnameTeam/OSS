return function(ctx)
    ctx.isXenoExecutor = false
    ctx.Tabs = nil
    task.defer(function()
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "Foxname",
                Text = "Script is loading. This may take a few seconds...",
                Icon = "rbxassetid://133245078123989",
                Duration = 5,
            })
        end)
    end)

    local genv
    genv = getgenv and getgenv() or _G

    FoxnameCopyToClipboard = function(arg)
        local str = tostring(arg or "")
        local v

        if typeof(setclipboard) == "function" then
            v = setclipboard
        elseif typeof(setrbxclipboard) == "function" then
            v = setrbxclipboard
        else
            v = nil
        end

        if v then
            return (pcall(v, str))
        end
        return false
    end

    FoxnameKickPlayer = function(arg, arg2)
        if not arg then
            return false
        end

        return (
            pcall(function()
                local v = arg
                local kick = v.Kick
                local v2 = tostring
                local v3 = arg2
                local str

                if arg2 then
                    str = v3
                else
                    str = ""
                end

                kick(v, v2(str))
            end)
        )
    end

    local runService = game:GetService("RunService")
    local frameDeadline = os.clock() + 0.004
    local function budgetYield()
        if os.clock() >= frameDeadline then
            runService.Heartbeat:Wait()
            frameDeadline = os.clock() + 0.004
        end
    end

    local namecallHandlers = { emote = nil, shoot = nil }

    local function ensureNamecallHook()
        if not ctx.foxnameMM2Runtime then
            return false
        end
        ctx.foxnameMM2Runtime.namecallHandlers = namecallHandlers
        if ctx.foxnameMM2Runtime.namecallHooked then
            return true
        end
        if not ctx.hookSupported then
            return false
        end

        local oldNamecall
        local inHook = false
        local setMethod = type(setnamecallmethod) == "function" and setnamecallmethod or nil
        local checkCaller = type(checkcaller) == "function" and checkcaller or nil

        local function dispatch(self, ...)
            if inHook then
                return oldNamecall(self, ...)
            end

            local method = getnamecallmethod()
            local handlers = ctx.foxnameMM2Runtime.namecallHandlers

            if (method == "FireServer" or method == "fireServer") and handlers and handlers.shoot then
                if not (checkCaller and checkCaller()) and typeof(self) == "Instance" and self.Name == "Shoot" then
                    inHook = true
                    local ok, modified = pcall(handlers.shoot, self, ...)
                    inHook = false
                    if ok and modified then
                        if setMethod then
                            setMethod(method)
                            return oldNamecall(self, table.unpack(modified, 1, modified.n))
                        end
                        return self.FireServer(self, table.unpack(modified, 1, modified.n))
                    end
                    if setMethod then
                        setMethod(method)
                    end
                end
            elseif
                (method == "PlayEmote" or method == "PlayEmoteAndGetAnimTrackById")
                and handlers
                and handlers.emote
            then
                inHook = true
                local ok, handled, r1, r2 =
                    pcall(handlers.emote, self, method, checkCaller and checkCaller() or false, ...)
                inHook = false
                if ok and handled then
                    if method == "PlayEmoteAndGetAnimTrackById" then
                        return r1, r2
                    end
                    return r1
                end
                if setMethod then
                    setMethod(method)
                end
            end

            return oldNamecall(self, ...)
        end

        local ok = pcall(function()
            local fn = type(newcclosure) == "function" and newcclosure(dispatch) or dispatch
            oldNamecall = hookmetamethod(game, "__namecall", fn)
        end)

        if ok and type(oldNamecall) == "function" then
            ctx.foxnameMM2Runtime.namecallHooked = true
            return true
        end

        ctx.hookSupported = false
        ctx.silentAimSupported = false
        return false
    end

    local function resolveIdentityFuncs()
        local getId = getthreadidentity or getidentity or getthreadcontext or get_thread_identity
        local setId = setthreadidentity or setidentity or setthreadcontext or set_thread_identity
        return getId, setId
    end

    local function runAtGameIdentity(fn, ...)
        if type(fn) ~= "function" or ctx.isXenoExecutor then
            return false
        end
        local getId, setId = resolveIdentityFuncs()
        if type(getId) ~= "function" then
            return false
        end
        local okOld, oldId = pcall(getId)
        if not okOld or oldId == nil then
            return false
        end
        local oldNum = tonumber(oldId)
        if oldNum ~= 2 then
            if type(setId) ~= "function" then
                return false
            end
            local setOk = pcall(setId, 2)
            local checkOk, curId = pcall(getId)
            if not setOk or not checkOk or tonumber(curId) ~= 2 then
                pcall(setId, oldId)
                return false
            end
        end
        local ok, res = pcall(fn, ...)
        if oldNum ~= 2 and type(setId) == "function" then
            pcall(setId, oldId)
        end
        return ok, res
    end

    local function canRequireAtGameIdentity()
        local ok, res = runAtGameIdentity(function()
            return true
        end)
        return ok and res == true
    end

    local function isGameUIReady()
        local ok, players = pcall(game.GetService, game, "Players")
        local lp = ok and players and players.LocalPlayer
        local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
        local mainGui = pg and pg:FindFirstChild("MainGUI")
        if not mainGui then
            return false
        end
        return mainGui:FindFirstChild("Game") ~= nil or mainGui:FindFirstChild("Lobby") ~= nil
    end

    local function waitForGameUIReady(timeout)
        local deadline = os.clock() + (tonumber(timeout) or 6)
        while (not ctx.foxnameMM2Runtime or ctx.foxnameMM2Runtime.alive) and not ctx.isTerminated do
            if isGameUIReady() then
                return true
            end
            if os.clock() >= deadline then
                return false
            end
            task.wait(0.2)
        end
        return false
    end

    local function fireConnectionsSafely(btn, signals)
        if type(firesignal) == "function" then
            local fired = false
            for _, sig in ipairs(signals) do
                if sig and pcall(firesignal, sig) then
                    fired = true
                end
            end
            if fired then
                return true
            end
        end

        if type(getconnections) == "function" then
            local fired = false
            local allowClosure = canRequireAtGameIdentity()
            for _, sig in ipairs(signals) do
                if sig then
                    local okList, cons = pcall(getconnections, sig)
                    if okList and type(cons) == "table" then
                        for _, con in ipairs(cons) do
                            if con.Enabled ~= false then
                                if type(con.Fire) == "function" then
                                    local ok = pcall(con.Fire, con)
                                    fired = fired or ok
                                elseif allowClosure and type(con.Function) == "function" then
                                    local ok = runAtGameIdentity(con.Function)
                                    fired = fired or ok
                                end
                            end
                        end
                    end
                end
            end
            if fired then
                return true
            end
        end

        if btn and btn:IsA("GuiButton") then
            local okSize, absPos, absSize = pcall(function()
                return btn.AbsolutePosition, btn.AbsoluteSize
            end)
            if okSize and absSize and absSize.X > 0 and absSize.Y > 0 then
                local center = absPos + absSize / 2
                if type(mousemoveabs) == "function" and type(mouse1click) == "function" then
                    if
                        pcall(function()
                            mousemoveabs(center.X, center.Y)
                            mouse1click()
                        end)
                    then
                        return true
                    end
                end
                local okVim, vim = pcall(game.GetService, game, "VirtualInputManager")
                if okVim and vim then
                    return pcall(function()
                        vim:SendMouseButtonEvent(center.X, center.Y, 0, true, game, 0)
                        vim:SendMouseButtonEvent(center.X, center.Y, 0, false, game, 0)
                    end)
                end
            end
        end

        return false
    end

    local function safeRequire(mod)
        if not mod then
            return nil
        end
        local reqFn = (type(getrenv) == "function" and type(getrenv().require) == "function" and getrenv().require)
            or require
        if type(reqFn) ~= "function" then
            return nil
        end
        local ok, res = runAtGameIdentity(reqFn, mod)
        if ok then
            return res
        end
        return nil
    end
    genv.safeRequire = safeRequire
    ctx.budgetYield = budgetYield
    ctx.canRequireAtGameIdentity = canRequireAtGameIdentity
    ctx.ensureNamecallHook = ensureNamecallHook
    ctx.fireConnectionsSafely = fireConnectionsSafely
    ctx.genv = genv
    ctx.namecallHandlers = namecallHandlers
    ctx.runAtGameIdentity = runAtGameIdentity
    ctx.safeRequire = safeRequire
    ctx.waitForGameUIReady = waitForGameUIReady
end
