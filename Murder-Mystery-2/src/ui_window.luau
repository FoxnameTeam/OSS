return function(ctx)
    local budgetYield = ctx.budgetYield
    local canRequireAtGameIdentity = ctx.canRequireAtGameIdentity
    local genv = ctx.genv
    local runAtGameIdentity = ctx.runAtGameIdentity
    local tbl2 = { Name = "Unknown executor", IsXeno = false, IsDelta = false }

    pcall(function()
        if type(identifyexecutor) == "function" then
            tbl2.Name = tostring(select(1, identifyexecutor()) or tbl2.Name)
        end
    end)

    local v8 = string.lower(tbl2.Name)
    tbl2.IsXeno = v8:find("xeno", 1, true) ~= nil
    ctx.isXenoExecutor = tbl2.IsXeno
    tbl2.IsDelta = v8:find("delta", 1, true) ~= nil

    local function fn6()
        if tbl2.IsXeno then
            return false
        end
        return type(hookmetamethod) == "function"
            and type(getnamecallmethod) == "function"
            and type(checkcaller) == "function"
            and type(newcclosure) == "function"
    end

    local v9 = fn6()
    ctx.hookSupported = v9
    ctx.silentAimSupported = v9
    genv.__FoxnameMM2Runtime = genv.__FoxnameMM2Runtime
        or { running = false, windui = nil, window = nil, alive = false, sessionId = nil }
    ctx.foxnameMM2Runtime = genv.__FoxnameMM2Runtime
    local random = math.random
    ctx.sessionId = string.format("%.6f_%d", os.clock(), random(100000, 999999))
    ctx.isTerminated = false

    if ctx.foxnameMM2Runtime.running and ctx.foxnameMM2Runtime.alive then
        local existingWindow = ctx.foxnameMM2Runtime.window
        if existingWindow and existingWindow.Destroyed == true then
            ctx.foxnameMM2Runtime.running = false
            ctx.foxnameMM2Runtime.alive = false
            ctx.foxnameMM2Runtime.window = nil
            ctx.foxnameMM2Runtime.windui = nil
        else
            local windui = ctx.foxnameMM2Runtime.windui

            if windui and type(windui.Notify) == "function" then
                pcall(function()
                    windui:Notify({ Title = "Fail", Content = "Script already running!", Icon = "ban", Duration = 2.5 })
                end)
            end

            ctx.aborted = true
            return false
        end
    end

    ctx.foxnameMM2Runtime.running = true
    ctx.foxnameMM2Runtime.alive = true
    ctx.foxnameMM2Runtime.sessionId = ctx.sessionId
    local HttpService = game:GetService("HttpService")

    local function resolveHttpRequest()
        if type(request) == "function" then
            return request
        elseif type(http_request) == "function" then
            return http_request
        elseif type(syn) == "table" and type(syn.request) == "function" then
            return syn.request
        elseif type(http) == "table" and type(http.request) == "function" then
            return http.request
        elseif type(fluxus) == "table" and type(fluxus.request) == "function" then
            return fluxus.request
        end
        return nil
    end

    ctx.resolveHttpRequest = resolveHttpRequest
    request_ = resolveHttpRequest()

    local function fn17()
        local str2 = "Unknown executor"

        pcall(function()
            if type(identifyexecutor) == "function" then
                local v10, v11 = identifyexecutor()
                str2 = tostring(v10 or str2)

                if v11 and tostring(v11) ~= "" then
                    str2 ..= " " .. tostring(v11)
                end
            end
        end)

        local flag6 = resolveHttpRequest() ~= nil
        local websocket_ = type(WebSocket) == "table" and WebSocket
        local flag7 = type(websocket_) == "table"

        if flag7 then
            flag7 = type(websocket_.connect or websocket_.Connect) == "function"
        end

        local flag8 = type(queue_on_teleport) == "function" or type(queueonteleport) == "function"

        local flag9 = type(readfile) == "function"
            and type(writefile) == "function"
            and type(makefolder) == "function"
            and type(isfile) == "function"
            and type(isfolder) == "function"
            and type(delfile) == "function"
        local v10 = v9
        local tbl3 = {}

        local tbl4 = {
            name = "HTTP requests",
            ok = flag6,
            features = { "Discord live information", "Compatibility report sending" },
        }

        local tbl5 = {
            name = "WebSocket",
            ok = flag7,
            features = { "Messages", "Owner / same-script user detection", "Owner panel commands" },
        }

        local tbl6 = {
            name = "File storage",
            ok = flag9,
            features = { "Save / load / delete configs", "Auto Load Config", "Mobile button position saving" },
        }

        local tbl7 = { name = "Teleport queue", ok = flag8, features = { "Automatic rejoin and script re-execution" } }

        local tbl8 = {
            name = "Touch simulation",
            ok = type(firetouchinterest) == "function",
            features = { "Coin touch fallback", "Get Gun / Insta Take Gun" },
        }

        local tbl9 = {
            name = "Connection inspection",
            ok = type(getconnections) == "function",
            features = { "Verified game UI button activation" },
        }

        local tbl10 = {
            name = "Metamethod hooks",
            ok = v10,
            features = { "Full in-game emote selector synchronization" },
        }

        local tbl11 = {
            name = "Clipboard",
            ok = type(setclipboard) == "function",
            features = { "Copy Discord invite and report" },
        }

        local tbl12 = {
            name = "Dynamic code loading",
            ok = type(loadstring) == "function",
            features = { "Remote libraries and Anti Fling loading" },
        }

        tbl3[1] = tbl4
        tbl3[2] = tbl5
        tbl3[3] = tbl6
        tbl3[4] = tbl7
        tbl3[5] = tbl8
        tbl3[6] = tbl9
        tbl3[7] = tbl10
        tbl3[8] = tbl11
        tbl3[9] = tbl12

        tbl3[10] = {
            name = "Executor identification",
            ok = str2 ~= "Unknown executor",
            features = { "Executor name detection" },
        }

        local tbl13 = {}
        local tbl14 = {}
        local tbl15 = {}
        local n2 = 0

        for _, v11 in ipairs(tbl3) do
            if v11.ok then
                n2 += 1
            else
                table.insert(tbl14, v11.name)

                for _, feature in ipairs(v11.features) do
                    if not tbl15[feature] then
                        tbl15[feature] = true
                        table.insert(tbl13, feature)
                    end
                end
            end
        end

        return {
            executor = str2,
            score = math.floor(n2 / #tbl3 * 100 + 0.5),
            checks = tbl3,
            missing = tbl14,
            unsupported = tbl13,
        }
    end

    local v10 = fn17()

    task.spawn(function()
        local Players = game:GetService("Players")
        local UserInputService = game:GetService("UserInputService")
        local GuiService = game:GetService("GuiService")
        local localPlayer = Players.LocalPlayer
        local playerGui = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")

        if not playerGui and localPlayer then
            playerGui = localPlayer:WaitForChild("PlayerGui", 2)
        end

        if playerGui then
            local function fn18(arg)
                while arg and arg ~= playerGui do
                    if arg:IsA("GuiObject") and not arg.Visible then
                        return false
                    end

                    if arg:IsA("LayerCollector") and not arg.Enabled then
                        return false
                    end
                    arg = arg.Parent
                end

                return arg == playerGui
            end

            local function fn19(arg)
                if not arg or not arg:IsA("GuiButton") or not fn18(arg) then
                    return false
                end
                local n2 = arg.AbsolutePosition + arg.AbsoluteSize / 2

                if type(mousemoveabs) == "function" and type(mouse1click) == "function" then
                    if
                        pcall(function()
                            mousemoveabs(n2.X, n2.Y)
                            mouse1click()
                        end)
                    then
                        return true
                    end
                end

                local ok, result = pcall(game.GetService, game, "VirtualInputManager")

                if ok and result then
                    return pcall(function()
                        result:SendMouseButtonEvent(n2.X, n2.Y, 0, true, game, 0)
                        result:SendMouseButtonEvent(n2.X, n2.Y, 0, false, game, 0)
                    end)
                end

                return false
            end

            local function fn20(arg)
                if not arg or not arg:IsA("GuiButton") or not fn18(arg) then
                    return false
                end

                if canRequireAtGameIdentity() and type(getconnections) == "function" then
                    local ok, result = pcall(getconnections, arg.MouseButton1Click)
                    if ok and type(result) == "table" then
                        for _, con in ipairs(result) do
                            if con.Enabled ~= false and type(con.Function) == "function" then
                                local fn = con.Function
                                task.spawn(function()
                                    runAtGameIdentity(fn)
                                end)
                                return true
                            end
                        end
                    end
                end

                if type(firesignal) == "function" and pcall(firesignal, arg.MouseButton1Click) then
                    return true
                end

                return fn19(arg)
            end

            local function fn21()
                local currentCamera = workspace.CurrentCamera
                currentCamera = currentCamera and currentCamera.ViewportSize

                if not currentCamera or currentCamera.X <= 0 or currentCamera.Y <= 0 then
                    local ok, result = pcall(function()
                        return GuiService:GetScreenResolution()
                    end)

                    if ok then
                        currentCamera = result
                    end
                end

                if not currentCamera or currentCamera.X <= 0 or currentCamera.Y <= 0 then
                    return "Phone"
                end
                local n2 = math.min(currentCamera.X, currentCamera.Y)
                return math.max(currentCamera.X, currentCamera.Y) / math.max(n2, 1) <= 1.7 and "Tablet" or "Phone"
            end

            local now = os.clock()
            local n2 = now + 5
            local n3 = now + 12
            local n4 = 0
            local now2 = nil
            local n5 = 0

            while os.clock() < n3 do
                local deviceSelect = playerGui:FindFirstChild("DeviceSelect")
                local flag6 = deviceSelect and UserInputService.TouchEnabled and n4 < 8
                local flag7 = false

                if flag6 then
                    local container = deviceSelect:FindFirstChild("Container")
                    local button

                    if container then
                        local v11 = container
                        local findFirstChild = v11.FindFirstChild
                        local v12 = fn21()
                        button = findFirstChild(v11, v12)
                    else
                        button = container
                    end

                    button = button and button:FindFirstChild("Button")

                    if fn20(button) then
                        n4 += 1
                        now2 = os.clock()
                        flag7 = true
                    end
                end

                local join = playerGui:FindFirstChild("Join") or playerGui:FindFirstChild("JoinPhone")
                join = join and join:FindFirstChild("Friends")
                local play = join and join:FindFirstChild("Play")

                if play and fn18(play) and n5 < 6 then
                    if fn20(play) then
                        n5 += 1
                        now2 = os.clock()
                        flag7 = true
                    end
                end

                if now2 then
                    if
                        not (
                            not playerGui:FindFirstChild("DeviceSelect")
                            and not playerGui:FindFirstChild("Join")
                            and not playerGui:FindFirstChild("JoinPhone")
                            and os.clock() - now2 >= 0.6
                        )
                    then
                        flag7 = flag7 and 0.35 or 0.15
                        task.wait(flag7)
                        continue
                    end
                elseif not (os.clock() >= n2) then
                    task.wait(flag7 and 0.35 or 0.15)
                    continue
                end

                break
            end

            local n6 = 0

            while ctx.foxnameMM2Runtime.alive do
                local deviceSelect = playerGui:FindFirstChild("DeviceSelect")
                deviceSelect = deviceSelect and deviceSelect:FindFirstChild("Container")

                if deviceSelect then
                    local findFirstChild = deviceSelect.FindFirstChild
                    local v11 = fn21()
                    deviceSelect = findFirstChild(deviceSelect, v11)
                end

                deviceSelect = deviceSelect and deviceSelect:FindFirstChild("Button")
                local join = playerGui:FindFirstChild("Join") or playerGui:FindFirstChild("JoinPhone")
                join = join and join:FindFirstChild("Friends")
                join = join and join:FindFirstChild("Play")
                local isGuiButton = deviceSelect and deviceSelect:IsA("GuiButton") and fn18(deviceSelect)
                local isGuiButton2 = join and join:IsA("GuiButton") and fn18(join)

                if not (not isGuiButton and not isGuiButton2) then
                    if os.clock() - n6 >= 1 then
                        n6 = os.clock()

                        if isGuiButton and UserInputService.TouchEnabled then
                            fn20(deviceSelect)
                        elseif isGuiButton2 then
                            fn20(join)
                        end
                    end

                    task.wait(0.2)
                    continue
                end

                break
            end
        end
    end)

    local function fn18()
        pcall(function()
            local ReplicatedStorage = game:GetService("ReplicatedStorage")

            if not ReplicatedStorage:FindFirstChild("GetIcons") then
                local remoteFunction = Instance.new("RemoteFunction")
                remoteFunction.Name = "GetIcons"

                remoteFunction.OnClientInvoke = function()
                    return { Icons = {} }
                end

                remoteFunction.Parent = ReplicatedStorage
            end
        end)

        local request_2 = resolveHttpRequest()

        local urls = {
            "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua",
            "https://fastly.jsdelivr.net/gh/Footagesus/WindUI@main/dist/main.lua",
            "https://cdn.jsdelivr.net/gh/Footagesus/WindUI@main/dist/main.lua",
            "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
        }

        local cachePath = "Foxname/WindUI_cache.lua"
        local function isRawWindUI(src)
            return typeof(src) == "string"
                and #src > 400
                and src:sub(1, 7) ~= "--[[FN_"
                and src:sub(1, 10) ~= "--[Foxname"
        end

        local function tryReadCache()
            if typeof(isfile) == "function" and typeof(readfile) == "function" then
                local ok, content = pcall(readfile, cachePath)
                if ok and isRawWindUI(content) then
                    return content
                end
                local ok2, content2 = pcall(readfile, "WindUI.lua")
                if ok2 and isRawWindUI(content2) then
                    return content2
                end
            end
            return nil
        end

        local function tryWriteCache(src)
            if typeof(writefile) == "function" and isRawWindUI(src) then
                pcall(function()
                    if
                        typeof(isfolder) == "function"
                        and typeof(makefolder) == "function"
                        and not isfolder("Foxname")
                    then
                        makefolder("Foxname")
                    end
                    writefile(cachePath, src)
                end)
            end
        end

        local function replaceExact(s, target, repl)
            local i, j = string.find(s, target, 1, true)
            if i then
                return string.sub(s, 1, i - 1) .. repl .. string.sub(s, j + 1)
            end
            return s
        end

        local function patchWindUI(src)
            local str2 = src:gsub("\r\n", "\n")
            str2 = str2:gsub('WaitForChild%("GetIcons",%s*%d+%)', 'FindFirstChild("GetIcons")'):gsub(
                'local d=b%(game:GetService"ReplicatedStorage":WaitForChild%("GetIcons",99999%):InvokeServer%(%)%)',
                "local d={Icons={}}"
            )
            str2 = str2:gsub(
                "d=ak%.AddSignal%(ar%.UIElements%.ContainerFrame%.ChildAdded,%s*function%(%)%s*b%.Visible=false%s*d:Disconnect%(%)%s*end%)",
                "d=ak.AddSignal(ar.UIElements.ContainerFrame.ChildAdded,function(c) if c~=b and c.ClassName~='UIListLayout' and c.ClassName~='UIPadding' then b.Visible=false b.Size=UDim2.new(1,0,0,0) if d then d:Disconnect() end end end)\nif #ar.Elements>0 or #ar.UIElements.ContainerFrame:GetChildren()>3 then b.Visible=false b.Size=UDim2.new(1,0,0,0) end"
            )

            str2 = str2:gsub(
                "function ([%w_]+)%.AddFontObject%(([%w_]+)%)\ntable%.insert%(%1%.FontObjects,%2%)\n%1%.UpdateFont%(%1%.Font%)\nend",
                function(mObj, pArg)
                    return "function "
                        .. mObj
                        .. ".AddFontObject("
                        .. pArg
                        .. ")\ntable.insert("
                        .. mObj
                        .. ".FontObjects,"
                        .. pArg
                        .. ")\nif "
                        .. mObj
                        .. ".Font then\n"
                        .. pArg
                        .. ".FontFace=Font.new("
                        .. mObj
                        .. ".Font,"
                        .. pArg
                        .. ".FontFace.Weight,"
                        .. pArg
                        .. ".FontFace.Style)\nend\nend"
                end,
                1
            )

            str2 = replaceExact(
                str2,
                'b.AddSignal(r:GetPropertyChangedSignal"AbsoluteSize",function()\nlocal u=GetShape(m.Type)\nif u.AutoChange==false then\nreturn\nend',
                'b.AddSignal(r:GetPropertyChangedSignal"AbsoluteSize",function()\nif r:GetAttribute("_fnPauseShape") then\nreturn\nend\nif r.AbsoluteSize.X<=1 or r.AbsoluteSize.Y<=1 then\nreturn\nend\nlocal u=GetShape(m.Type)\nif u.AutoChange==false then\nreturn\nend'
            )
            str2 = replaceExact(
                str2,
                'ao("Frame",{\nSize=UDim2.new(1,0,1,0),\nBackgroundTransparency=1,\nName="Main",\n\nVisible=false,\nZIndex=97,\n},{\nao("UICorner",{\nCornerRadius=UDim.new(0,aw.UICorner),\n}),',
                'ao("Frame",{\nSize=UDim2.new(1,0,1,0),\nBackgroundTransparency=1,\nName="Main",\nClipsDescendants=true,\n\nVisible=false,\nZIndex=97,\n},{\nao("UICorner",{\nCornerRadius=UDim.new(0,aw.UICorner),\n}),'
            )

            local openStart, openEnd, openArg = str2:find(
                "function aw%.Open%(([%w_]+)%)\nif aw%.Destroyed then\nreturn\nend.-av%.WindUI:ToggleAcrylic%(true%)%s*\nend%)\nend"
            )
            if openStart then
                local openBody = str2:sub(openStart, openEnd)
                local twFn = openBody:match("([%w_]+)%(aw%.UIElements%.Main,0%.8") or "ap"
                local safeObj = openBody:match("([%w_]+)%.SafeCallback%(aw%.OnOpenCallback%)") or "an"
                local wuiObj = openBody:match("([%w_]+)%.WindUI%.TransparencyValue") or "av"
                local bgImg = openBody:match('if ([%w_]+) then\nif [%w_]+:IsA"VideoFrame"') or "i"
                local shadowImg = openBody:match("([%w_]+),\n0%.25,\n{ImageTransparency=aw%.ShadowTransparency}") or "b"
                local dragBar = openBody:match("([%w_]+),\n0%.45,\n{Size=UDim2%.new%(0,aw%.DragFrameSize,0,4%)") or "r"
                local stateBool = openBody:match("([%w_]+):Set%(true%)") or "z"
                local resizer = openBody:match("([%w_]+)%.ImageLabel,\n0%.45,\n{ImageTransparency=0%.8}") or "az"
                local newOpen = table.concat({
                    "function aw.Open(" .. openArg .. ")",
                    "if aw.Destroyed then return end",
                    "aw._animGen=(aw._animGen or 0)+1",
                    "local gen=aw._animGen",
                    "if aw._animTweens then for _,tw in ipairs(aw._animTweens) do pcall(function() tw:Cancel() end) end end",
                    "local tweens={}",
                    "aw._animTweens=tweens",
                    "task.spawn(function()",
                    "if aw.OnOpenCallback then task.spawn(function() "
                        .. safeObj
                        .. ".SafeCallback(aw.OnOpenCallback) end) end",
                    "task.wait(0.06)",
                    "if aw._animGen~=gen or aw.Destroyed then return end",
                    "aw.Closed=false",
                    "local main=aw.UIElements.Main",
                    'local bg=main and main:FindFirstChild"Background"',
                    'if bg then bg:SetAttribute("_fnPauseShape",true) bg.Size=UDim2.new(1,0,1,0) end',
                    "main.Size=UDim2.new(aw.Size.X.Scale,aw.Size.X.Offset,0,100)",
                    "local mainBarSize=aw._origMainBarSize or (aw.UIElements.MainBar and aw.UIElements.MainBar.Size)",
                    "local sideBarSize=aw._origSideBarSize or (aw.UIElements.SideBarContainer and aw.UIElements.SideBarContainer.Size)",
                    "aw._origMainBarSize=mainBarSize",
                    "aw._origSideBarSize=sideBarSize",
                    "local targetH=aw.Size.Y.Offset",
                    "local sideBarW=aw.SideBarWidth or (sideBarSize and sideBarSize.X.Offset>0 and sideBarSize.X.Offset) or (aw.UIElements.SideBarContainer and aw.UIElements.SideBarContainer.AbsoluteSize.X) or 200",
                    "if aw.UIElements.MainBar and aw.UIElements.SideBarContainer and mainBarSize and sideBarSize then",
                    "aw.UIElements.MainBar.Size=UDim2.new(1,-sideBarW,0,targetH-aw.Topbar.Height)",
                    "aw.UIElements.SideBarContainer.Size=UDim2.new(0,sideBarW,0,sideBarSize.Y.Offset+sideBarSize.Y.Scale*targetH)",
                    "end",
                    "local openTween="
                        .. twFn
                        .. "(main,0.8,{Size=aw.Size},Enum.EasingStyle.Quint,Enum.EasingDirection.Out)",
                    "table.insert(tweens,openTween)",
                    "openTween:Play()",
                    "openTween.Completed:Connect(function()",
                    "if aw._animGen~=gen or aw.Closed or aw.Destroyed then return end",
                    'if bg then bg:SetAttribute("_fnPauseShape",nil) end',
                    "if aw.UIElements and aw.UIElements.MainBar and aw.UIElements.SideBarContainer and mainBarSize and sideBarSize then",
                    "aw.UIElements.MainBar.Size=mainBarSize",
                    "aw.UIElements.SideBarContainer.Size=sideBarSize",
                    "end",
                    "end)",
                    "if aw.UIElements.BackgroundGradient then local tw="
                        .. twFn
                        .. "(aw.UIElements.BackgroundGradient,0.2,{ImageTransparency=0},Enum.EasingStyle.Quint,Enum.EasingDirection.Out) table.insert(tweens,tw) tw:Play() end",
                    "if bg then bg.ImageTransparency=1 local tw="
                        .. twFn
                        .. "(bg,0.4,{ImageTransparency=aw.Transparent and "
                        .. wuiObj
                        .. ".WindUI.TransparencyValue or 0},Enum.EasingStyle.Exponential,Enum.EasingDirection.Out) table.insert(tweens,tw) tw:Play() end",
                    "if "
                        .. bgImg
                        .. " then if "
                        .. bgImg
                        .. ':IsA"VideoFrame" then '
                        .. bgImg
                        .. ".Visible=true else local tw="
                        .. twFn
                        .. "("
                        .. bgImg
                        .. ",0.2,{ImageTransparency=aw.BackgroundImageTransparency},Enum.EasingStyle.Quint,Enum.EasingDirection.Out) table.insert(tweens,tw) tw:Play() end end",
                    "if aw.OpenButtonMain and aw.IsOpenButtonEnabled then aw.OpenButtonMain:Visible(false) end",
                    "if "
                        .. shadowImg
                        .. " then local tw="
                        .. twFn
                        .. "("
                        .. shadowImg
                        .. ",0.25,{ImageTransparency=aw.ShadowTransparency},Enum.EasingStyle.Quint,Enum.EasingDirection.Out) table.insert(tweens,tw) tw:Play() end",
                    "if "
                        .. dragBar
                        .. " then local tw="
                        .. twFn
                        .. "("
                        .. dragBar
                        .. ",0.45,{Size=UDim2.new(0,aw.DragFrameSize,0,4),ImageTransparency=0.8},Enum.EasingStyle.Exponential,Enum.EasingDirection.Out) table.insert(tweens,tw) tw:Play() end",
                    stateBool .. ":Set(true)",
                    "if aw.Resizable and "
                        .. resizer
                        .. " and "
                        .. resizer
                        .. ".ImageLabel then local tw="
                        .. twFn
                        .. "("
                        .. resizer
                        .. ".ImageLabel,0.45,{ImageTransparency=0.8},Enum.EasingStyle.Exponential,Enum.EasingDirection.Out) table.insert(tweens,tw) tw:Play() aw.CanResize=true end",
                    "aw.CanDropdown=true",
                    "main.Visible=true",
                    'local inner=main:WaitForChild"Main"',
                    "if inner then inner.Visible=true end",
                    wuiObj .. ".WindUI:ToggleAcrylic(true)",
                    "end)",
                    "end",
                }, "\n")
                str2 = str2:sub(1, openStart - 1) .. newOpen .. str2:sub(openEnd + 1)
            end

            local closeStart, closeEnd, closeArg, closeRet = str2:find(
                "function aw%.Close%(([%w_]+)%)\nif aw%.Destroyed then\nreturn\nend\n\nlocal ([%w_]+)={}.-aw%.OpenButtonMain:Visible%(true%)\nend\nend%)"
            )
            if closeStart then
                local closeBody = str2:sub(closeStart, closeEnd)
                local twFn = closeBody:match("([%w_]+)%(aw%.UIElements%.Main,0%.9") or "ap"
                local safeObj = closeBody:match("([%w_]+)%.SafeCallback%(aw%.OnCloseCallback%)") or "an"
                local wuiObj = closeBody:match("([%w_]+)%.WindUI:ToggleAcrylic") or "av"
                local bgImg = closeBody:match('if ([%w_]+) then\nif [%w_]+:IsA"VideoFrame"') or "i"
                local shadowImg = closeBody:match(twFn .. "%(([%w_]+),0%.25,{ImageTransparency=1}") or "b"
                local dragBar = closeBody:match(
                    twFn .. "%(%s*([%w_]+),\n0%.3,\n{Size=UDim2%.new%(0,0,0,4%),ImageTransparency=1}"
                ) or "r"
                local resizer = closeBody:match(twFn .. "%(%s*([%w_]+)%.ImageLabel,\n0%.3") or "az"
                local stateBool = closeBody:match("([%w_]+):Set%(false%)") or "z"
                local newClose = table.concat({
                    "function aw.Close(" .. closeArg .. ")",
                    "if aw.Destroyed then return end",
                    "local " .. closeRet .. "={}",
                    "aw._animGen=(aw._animGen or 0)+1",
                    "local gen=aw._animGen",
                    "if aw._animTweens then for _,tw in ipairs(aw._animTweens) do pcall(function() tw:Cancel() end) end end",
                    "local tweens={}",
                    "aw._animTweens=tweens",
                    "if aw.OnCloseCallback then task.spawn(function() "
                        .. safeObj
                        .. ".SafeCallback(aw.OnCloseCallback) end) end",
                    wuiObj .. ".WindUI:ToggleAcrylic(false)",
                    "aw.CanDropdown=false",
                    "aw.Closed=true",
                    stateBool .. ":Set(false)",
                    "aw.CanResize=false",
                    "local main=aw.UIElements.Main",
                    'local inner=main and main:FindFirstChild"Main"',
                    "if inner then inner.Visible=false end",
                    'local bg=main and main:FindFirstChild"Background"',
                    'if bg then bg:SetAttribute("_fnPauseShape",true) end',
                    "local closeTween=nil",
                    "if "
                        .. shadowImg
                        .. " then local tw="
                        .. twFn
                        .. "("
                        .. shadowImg
                        .. ",0.15,{ImageTransparency=1},Enum.EasingStyle.Quint,Enum.EasingDirection.Out) table.insert(tweens,tw) tw:Play() closeTween=tw end",
                    "if aw.UIElements.BackgroundGradient then local tw="
                        .. twFn
                        .. "(aw.UIElements.BackgroundGradient,0.16,{ImageTransparency=1},Enum.EasingStyle.Quint,Enum.EasingDirection.Out) table.insert(tweens,tw) tw:Play() end",
                    "if bg then local tw="
                        .. twFn
                        .. "(bg,0.20,{ImageTransparency=1},Enum.EasingStyle.Quint,Enum.EasingDirection.Out) table.insert(tweens,tw) tw:Play() closeTween=tw end",
                    "if "
                        .. bgImg
                        .. " then if "
                        .. bgImg
                        .. ':IsA"VideoFrame" then '
                        .. bgImg
                        .. ".Visible=false else local tw="
                        .. twFn
                        .. "("
                        .. bgImg
                        .. ",0.18,{ImageTransparency=1},Enum.EasingStyle.Quint,Enum.EasingDirection.Out) table.insert(tweens,tw) tw:Play() end end",
                    "if "
                        .. dragBar
                        .. " then local tw="
                        .. twFn
                        .. "("
                        .. dragBar
                        .. ",0.18,{Size=UDim2.new(0,0,0,4),ImageTransparency=1},Enum.EasingStyle.Quint,Enum.EasingDirection.Out) table.insert(tweens,tw) tw:Play() end",
                    "if "
                        .. resizer
                        .. " and "
                        .. resizer
                        .. ".ImageLabel then local tw="
                        .. twFn
                        .. "("
                        .. resizer
                        .. ".ImageLabel,0.16,{ImageTransparency=1},Enum.EasingStyle.Quint,Enum.EasingDirection.Out) table.insert(tweens,tw) tw:Play() end",
                    "local function finishClose()",
                    "if aw._animGen~=gen or not aw.Closed or aw.Destroyed then return end",
                    "if main then main.Visible=false main.Size=aw.Size end",
                    'if bg then bg:SetAttribute("_fnPauseShape",nil) end',
                    "if aw.OpenButtonMain and not aw.Destroyed and not aw.IsPC and aw.IsOpenButtonEnabled then aw.OpenButtonMain:Visible(true) end",
                    "end",
                    "if closeTween then closeTween.Completed:Connect(finishClose) else finishClose() end",
                }, "\n")
                str2 = str2:sub(1, closeStart - 1) .. newClose .. str2:sub(closeEnd + 1)
            end

            str2 = replaceExact(
                str2,
                "if ah.Hover then\naa.AddSignal(d.MouseEnter,function()\nif am then\n\nad(aB,0.12,{ImageTransparency=0.9}):Play()\nad(aA,0.12,{ImageTransparency=0.8}):Play()\naa.AddSignal(d.MouseMoved,function(g,h)\naB.HoverGradient.Offset=\nVector2.new(((g-d.AbsolutePosition.X)/d.AbsoluteSize.X)-0.5,0)\naA.HoverGradient.Offset=\nVector2.new(((g-d.AbsolutePosition.X)/d.AbsoluteSize.X)-0.5,0)\nend)\nend\nend)\naa.AddSignal(d.InputEnded,function()\nif am then\n\nad(aB,0.12,{ImageTransparency=1}):Play()\nad(aA,0.12,{ImageTransparency=1}):Play()\nend\nend)\nend",
                "if ah.Hover then\nlocal shineConn\naa.AddSignal(d.MouseEnter,function()\nif am then\nad(aB,0.12,{ImageTransparency=0.9}):Play()\nad(aA,0.12,{ImageTransparency=0.8}):Play()\nif shineConn then shineConn:Disconnect() shineConn=nil end\nshineConn=aa.AddSignal(d.MouseMoved,function(g,h)\nlocal w=d.AbsoluteSize.X\nif w>0 then\nlocal off=((g-d.AbsolutePosition.X)/w)-0.5\naB.HoverGradient.Offset=Vector2.new(off,0)\naA.HoverGradient.Offset=Vector2.new(off,0)\nend\nend)\nend\nend)\naa.AddSignal(d.InputEnded,function()\nif shineConn then shineConn:Disconnect() shineConn=nil end\nif am then\nad(aB,0.12,{ImageTransparency=1}):Play()\nad(aA,0.12,{ImageTransparency=1}):Play()\nend\nend)\nend"
            )
            str2 = replaceExact(
                str2,
                "for ar,as in next,ao.Tabs do\nif not as.Locked then",
                "for ar,as in next,ao.Tabs do\nif as.Selected and ar~=aq and not as.Locked then"
            )
            str2 = replaceExact(
                str2,
                'task.spawn(function()\nfor ar,as in next,ao.Containers do\nas.AnchorPoint=Vector2.new(0,0.05)\nas.Visible=false\nend\nao.Containers[aq].Visible=true\nlocal ar=game:GetService"TweenService"\n\nlocal as=TweenInfo.new(0.15,Enum.EasingStyle.Quart,Enum.EasingDirection.Out)\nlocal at=ar:Create(ao.Containers[aq],as,{\nAnchorPoint=Vector2.new(0,0),\n})\nat:Play()\nend)',
                'task.spawn(function()\nfor ar,as in next,ao.Containers do\nas.Position=UDim2.new(0,0,0,14)\nas.Visible=false\nend\nao.Containers[aq].Position=UDim2.new(0,0,0,14)\nao.Containers[aq].Visible=true\nlocal ar=game:GetService"TweenService"\n\nlocal as=TweenInfo.new(0.15,Enum.EasingStyle.Quart,Enum.EasingDirection.Out)\nlocal at=ar:Create(ao.Containers[aq],as,{\nPosition=UDim2.new(0,0,0,0),\n})\nat:Play()\nend)'
            )
            str2 = replaceExact(
                str2,
                'ab.SetThemeTag(aq.Frame.Bar.Highlight.Glass,{ImageColor3="Toggle"},0.1)\nad(\naq.Frame.Bar.Highlight.Glass,\n0.1,\n{ImageTransparency=0},\nEnum.EasingStyle.Quint,\nEnum.EasingDirection.Out\n):Play()',
                ""
            )
            str2 = replaceExact(
                str2,
                'ab.SetThemeTag(aq.Frame.Bar.Highlight.Glass,{ImageColor3="Text"},0.1)\nad(\naq.Frame.Bar.Highlight.Glass,\n0.1,\n{ImageTransparency=0.85},\nEnum.EasingStyle.Quint,\nEnum.EasingDirection.Out\n):Play()',
                ""
            )
            str2 = replaceExact(
                str2,
                "else\nfor aB,b in next,ap.Tabs do\nam(b.UIElements.TabItem,0.1,{ImageTransparency=1}):Play()\n\nam(\nb.UIElements.TabItem.Frame.Title.TextLabel,\n0.1,\n{TextTransparency=0.4}\n):Play()\nif b.UIElements.TabIcon then\nam(b.UIElements.TabIcon.ImageLabel,0.1,{ImageTransparency=0.2}):Play()\nend\nb.Selected=false\nend\naz.Selected=true",
                "else\nfor aB,b in next,ap.Tabs do\nif b.Selected and b~=az then\nam(b.UIElements.TabItem,0.1,{ImageTransparency=1}):Play()\nam(\nb.UIElements.TabItem.Frame.Title.TextLabel,\n0.1,\n{TextTransparency=0.4}\n):Play()\nif b.UIElements.TabIcon then\nam(b.UIElements.TabIcon.ImageLabel,0.1,{ImageTransparency=0.2}):Play()\nend\nb.Selected=false\nend\nend\naz.Selected=true"
            )
            str2 = str2:gsub(
                "function UpdatePosition%(%)\nlocal ([%w_]+)=([%w_]+)%.UIElements%.Dropdown or ([%w_]+)%.DropdownFrame%.UIElements%.Main\nlocal ([%w_]+)=%2%.UIElements%.MenuCanvas\n\nlocal [%w_]+=([%w_]+)%.ViewportSize%.Y\n%-([%(%w_%.%+%)%s]+)\n%-([%w_]+)%.MenuPadding.-\nend",
                function(btnVar, ddVar, _, mcVar, camVar, _, cfgVar)
                    return table.concat({
                        "local function UpdatePosition()",
                        "if not "
                            .. ddVar
                            .. ".Opened and not ("
                            .. ddVar
                            .. ".UIElements.MenuCanvas and "
                            .. ddVar
                            .. ".UIElements.MenuCanvas.Visible) then return end",
                        "local "
                            .. btnVar
                            .. "="
                            .. ddVar
                            .. ".UIElements.Dropdown or "
                            .. ddVar
                            .. ".DropdownFrame.UIElements.Main",
                        "local " .. mcVar .. "=" .. ddVar .. ".UIElements.MenuCanvas",
                        "if not " .. btnVar .. " or not " .. mcVar .. " then return end",
                        "local guiPos="
                            .. mcVar
                            .. ".Parent and "
                            .. mcVar
                            .. ".Parent.AbsolutePosition or Vector2.new(0,-58)",
                        "local insetY=-guiPos.Y",
                        "local avail="
                            .. camVar
                            .. ".ViewportSize.Y-("
                            .. btnVar
                            .. ".AbsolutePosition.Y+"
                            .. btnVar
                            .. ".AbsoluteSize.Y)-"
                            .. cfgVar
                            .. ".MenuPadding-insetY",
                        "local need=" .. mcVar .. ".AbsoluteSize.Y+" .. cfgVar .. ".MenuPadding",
                        "local shift=-insetY",
                        "if avail<need then shift=need-avail-insetY end",
                        mcVar
                            .. ".Position=UDim2.new(0,"
                            .. btnVar
                            .. ".AbsolutePosition.X+"
                            .. btnVar
                            .. ".AbsoluteSize.X-guiPos.X,0,"
                            .. btnVar
                            .. ".AbsolutePosition.Y+"
                            .. btnVar
                            .. ".AbsoluteSize.Y-shift+("
                            .. cfgVar
                            .. ".MenuPadding*2))",
                        "end",
                    }, "\n")
                end,
                1
            )
            str2 = str2:gsub(
                "(RecalculateListSize%(%)\nRecalculateCanvasSize%(%)\n\nfunction [%w_]+%.Open%([%w_]+%).-)(UpdatePosition%(%))(\nend\nend)",
                function(head, upd, tail)
                    local ddVar = head:match("([%w_]+)%.UIElements%.Menu%.Visible=true") or "ap"
                    return head
                        .. ddVar
                        .. "._openGen=("
                        .. ddVar
                        .. "._openGen or 0)+1\n"
                        .. "RecalculateListSize()\nRecalculateCanvasSize()\n"
                        .. upd
                        .. "\n"
                        .. 'local rs=game:GetService"RunService"\n'
                        .. "if "
                        .. ddVar
                        .. "._posConn then "
                        .. ddVar
                        .. "._posConn:Disconnect() "
                        .. ddVar
                        .. "._posConn=nil end\n"
                        .. "local target="
                        .. ddVar
                        .. ".UIElements.Dropdown or "
                        .. ddVar
                        .. ".DropdownFrame.UIElements.Main\n"
                        .. "local layout="
                        .. ddVar
                        .. ".UIElements.UIListLayout\n"
                        .. "local lastPos=target and target.AbsolutePosition\n"
                        .. "local lastSize=target and target.AbsoluteSize\n"
                        .. "local lastContent=layout and layout.AbsoluteContentSize.Y\n"
                        .. ddVar
                        .. "._posConn=rs.RenderStepped:Connect(function()\n"
                        .. "local mc="
                        .. ddVar
                        .. ".UIElements and "
                        .. ddVar
                        .. ".UIElements.MenuCanvas\n"
                        .. "if not mc or not mc.Visible or not target or not target.Parent then\n"
                        .. "if "
                        .. ddVar
                        .. "._posConn then "
                        .. ddVar
                        .. "._posConn:Disconnect() "
                        .. ddVar
                        .. "._posConn=nil end\n"
                        .. "return\nend\n"
                        .. "local curPos,curSize=target.AbsolutePosition,target.AbsoluteSize\n"
                        .. "local curContent=layout and layout.AbsoluteContentSize.Y\n"
                        .. "if curContent~=lastContent then lastContent=curContent RecalculateListSize() RecalculateCanvasSize() "
                        .. upd
                        .. " elseif curPos~=lastPos or curSize~=lastSize then lastPos=curPos lastSize=curSize "
                        .. upd
                        .. " end\nend)\n"
                        .. "rs.Heartbeat:Once(function()\nlocal mc="
                        .. ddVar
                        .. ".UIElements and "
                        .. ddVar
                        .. ".UIElements.MenuCanvas\nif mc and mc.Visible then RecalculateListSize() RecalculateCanvasSize() "
                        .. upd
                        .. " end\nend)"
                        .. tail
                end,
                1
            )
            str2 = str2:gsub(
                "(function [%w_]+%.Close%([%w_]+%)\n)([%w_]+)%.Opened=false(.-)task%.spawn%(function%(%)\ntask%.wait%(0%.1%)\n%2%.UIElements%.Menu%.Visible=false\nend%)\n\ntask%.spawn%(function%(%)\ntask%.wait%(0%.25%)\n%2%.UIElements%.MenuCanvas%.Visible=false\n%2%.UIElements%.MenuCanvas%.Active=false\nend%)",
                function(fnHead, ddVar, mid)
                    return fnHead
                        .. ddVar
                        .. ".Opened=false\nlocal closeGen="
                        .. ddVar
                        .. "._openGen or 0\n"
                        .. "if "
                        .. ddVar
                        .. "._posConn then "
                        .. ddVar
                        .. "._posConn:Disconnect() "
                        .. ddVar
                        .. "._posConn=nil end"
                        .. mid
                        .. "task.spawn(function()\ntask.wait(0.1)\nif not "
                        .. ddVar
                        .. ".Opened and ("
                        .. ddVar
                        .. "._openGen or 0)==closeGen then\n"
                        .. ddVar
                        .. ".UIElements.Menu.Visible=false\nend\nend)\n\ntask.spawn(function()\ntask.wait(0.25)\nif not "
                        .. ddVar
                        .. ".Opened and ("
                        .. ddVar
                        .. "._openGen or 0)==closeGen then\n"
                        .. ddVar
                        .. ".UIElements.MenuCanvas.Visible=false\n"
                        .. ddVar
                        .. ".UIElements.MenuCanvas.Active=false\nend\nend)"
                end,
                1
            )
            str2 = replaceExact(
                str2,
                "if aA~=aq then\nag(al.UIElements.SliderIcon.Frame,0.05,{Size=UDim2.new(d,0,1,0)}):Play()",
                "if aA~=aq then\nal.UIElements.SliderIcon.Frame.Size=UDim2.new(d,0,1,0)"
            )
            str2 = replaceExact(
                str2,
                "if aA~=aq then\nag(al.UIElements.SliderIcon.Frame,0.05,{Size=UDim2.new(g,0,1,0)}):Play()",
                "if aA~=aq then\nal.UIElements.SliderIcon.Frame.Size=UDim2.new(g,0,1,0)"
            )

            str2 = str2:gsub(
                "for ([%w_]+),([%w_]+) in next,%(([%w_]+)%.__elements or{}%)do\nif ([%w_]+)%.Elements%[%1%]and ([%w_]+)%.Parser%[%2%.__type%]then\ntask%.spawn%(function%(%)\n%5%.Parser%[%2%.__type%]%.Load%(%4%.Elements%[%1%],%2%)\nend%)\nend\nend",
                function(kVar, vVar, dataVar, cfgVar, mgrVar)
                    return 'task.spawn(function()\nlocal rs=game:GetService"RunService"\nlocal t0=os.clock()\nfor '
                        .. kVar
                        .. ","
                        .. vVar
                        .. " in next,("
                        .. dataVar
                        .. ".__elements or{})do\nif "
                        .. cfgVar
                        .. ".Elements["
                        .. kVar
                        .. "]and "
                        .. mgrVar
                        .. ".Parser["
                        .. vVar
                        .. ".__type]then\npcall("
                        .. mgrVar
                        .. ".Parser["
                        .. vVar
                        .. ".__type].Load,"
                        .. cfgVar
                        .. ".Elements["
                        .. kVar
                        .. "],"
                        .. vVar
                        .. ")\nif os.clock()-t0>=0.004 then\nrs.Heartbeat:Wait()\nt0=os.clock()\nend\nend\nend\nend)"
                end,
                1
            )

            return str2
        end

        local function compileSource(src)
            if typeof(src) ~= "string" or #src < 400 or type(loadstring) ~= "function" then
                return nil
            end
            local okPatch, str2 = pcall(patchWindUI, src)
            if okPatch and type(str2) == "string" then
                local okLoad, chunk = pcall(loadstring, str2)
                if okLoad and type(chunk) == "function" then
                    return chunk
                end
            end
            local okRaw, rawChunk = pcall(loadstring, src)
            if okRaw and type(rawChunk) == "function" then
                return rawChunk
            end
            return nil
        end

        local chunk = nil
        local cached = tryReadCache()
        if cached then
            chunk = compileSource(cached)
        end

        if not chunk then
            for _, url in ipairs(urls) do
                for attempt = 1, 2 do
                    local body = nil
                    if request_2 then
                        local ok, res = pcall(request_2, {
                            Url = url,
                            Method = "GET",
                            Headers = { ["User-Agent"] = "Mozilla/5.0 (Windows NT 10.0; Win64; x64)" },
                        })
                        if ok and typeof(res) == "table" and (res.Body or res.body) then
                            local b = res.Body or res.body
                            if typeof(b) == "string" and #b > 400 then
                                body = b
                            end
                        end
                    end

                    if not body then
                        local ok, res = pcall(function()
                            return game:HttpGet(url)
                        end)
                        if ok and typeof(res) == "string" and #res > 400 then
                            body = res
                        end
                    end

                    if body then
                        local compiledChunk = compileSource(body)
                        if compiledChunk then
                            chunk = compiledChunk
                            tryWriteCache(body)
                            break
                        end
                    end

                    if attempt < 2 then
                        task.wait(0.15)
                    end
                end
                if chunk then
                    break
                end
            end
        end

        if not chunk and cached then
            chunk = compileSource(cached)
        end

        if not chunk then
            error("WindUI source could not be downloaded")
        end

        return chunk()
    end

    ctx.WindUI = fn18()
    ctx.foxnameMM2Runtime.windui = ctx.WindUI

    task.spawn(function()
        local ok, cp = pcall(game.GetService, game, "ContentProvider")
        if ok and cp then
            local assets = {
                "rbxassetid://12187365364",
                "rbxassetid://111665032676235",
                "rbxassetid://108556680453287",
                "rbxassetid://95600044758841",
                "rbxassetid://8992230677",
                "rbxassetid://133245078123989",
                "rbxassetid://82503368188240",
            }
            local instances = {}
            for _, assetId in ipairs(assets) do
                local img = Instance.new("ImageLabel")
                img.Image = assetId
                table.insert(instances, img)
            end
            pcall(cp.PreloadAsync, cp, instances)
            for _, inst in ipairs(instances) do
                inst:Destroy()
            end
        end
    end)

    ctx.WindUI:AddTheme({
        Name = "Lunar Abyss",
        Accent = ctx.WindUI:Gradient({
            ["0"] = { Color = Color3.fromHex("#0D0D1A"), Transparency = 0 },
            ["50"] = { Color = Color3.fromHex("#1A1A33"), Transparency = 0 },
            ["100"] = { Color = Color3.fromHex("#2E2E5C"), Transparency = 0 },
        }, { Rotation = 90 }),
        Dialog = ctx.WindUI:Gradient({
            ["0"] = { Color = Color3.fromHex("#101026"), Transparency = 0 },
            ["50"] = { Color = Color3.fromHex("#1A1A3D"), Transparency = 0 },
            ["100"] = { Color = Color3.fromHex("#333366"), Transparency = 0 },
        }, { Rotation = 90 }),
        Outline = ctx.WindUI:Gradient({
            ["0"] = { Color = Color3.fromHex("#2E2E5C"), Transparency = 0 },
            ["50"] = { Color = Color3.fromHex("#404080"), Transparency = 0 },
            ["100"] = { Color = Color3.fromHex("#5050A0"), Transparency = 0 },
        }, { Rotation = 90 }),
        Text = ctx.WindUI:Gradient({
            ["0"] = { Color = Color3.fromHex("#A0A0FF"), Transparency = 0 },
            ["50"] = { Color = Color3.fromHex("#C0C0FF"), Transparency = 0 },
            ["100"] = { Color = Color3.fromHex("#E0E0FF"), Transparency = 0 },
        }, { Rotation = 90 }),
        Placeholder = ctx.WindUI:Gradient({
            ["0"] = { Color = Color3.fromHex("#6060A0"), Transparency = 0 },
            ["50"] = { Color = Color3.fromHex("#8080C0"), Transparency = 0 },
            ["100"] = { Color = Color3.fromHex("#A0A0E0"), Transparency = 0 },
        }, { Rotation = 90 }),
        Background = ctx.WindUI:Gradient({
            ["0"] = { Color = Color3.fromHex("#0A0A1A"), Transparency = 0 },
            ["50"] = { Color = Color3.fromHex("#1A1A33"), Transparency = 0 },
            ["100"] = { Color = Color3.fromHex("#2E2E5C"), Transparency = 0 },
        }, { Rotation = 90 }),
        Button = ctx.WindUI:Gradient({
            ["0"] = { Color = Color3.fromHex("#404080"), Transparency = 0 },
            ["50"] = { Color = Color3.fromHex("#5050A0"), Transparency = 0 },
            ["100"] = { Color = Color3.fromHex("#6060C0"), Transparency = 0 },
        }, { Rotation = 90 }),
        Icon = ctx.WindUI:Gradient({
            ["0"] = { Color = Color3.fromHex("#6060C0"), Transparency = 0 },
            ["50"] = { Color = Color3.fromHex("#8080E0"), Transparency = 0 },
            ["100"] = { Color = Color3.fromHex("#A0A0FF"), Transparency = 0 },
        }, { Rotation = 90 }),
    })

    local function fn19(arg, arg2, arg3)
        local n2 = #arg
        if n2 <= 1 then
            return string.format(
                '<font color="rgb(%d,%d,%d)">%s</font>',
                math.floor(arg2.R * 255),
                math.floor(arg2.G * 255),
                math.floor(arg2.B * 255),
                arg
            )
        end
        local n3 = n2 - 1
        local str2 = ""

        for i = 1, n2 do
            local n4 = (i - 1) / n3
            str2 ..= string.format(
                '<font color="rgb(%d,%d,%d)">%s</font>',
                math.floor(arg2.R * 255 + (arg3.R * 255 - arg2.R * 255) * n4),
                math.floor(arg2.G * 255 + (arg3.G * 255 - arg2.G * 255) * n4),
                math.floor(arg2.B * 255 + (arg3.B * 255 - arg2.B * 255) * n4),
                arg:sub(i, i)
            )
        end

        return str2
    end

    ctx.WindUI:Popup({
        Title = "Before we start",
        Icon = "circle-alert",
        Content = "Would you like to join our Discord server? I believe you'll have a lot of fun!",
        Buttons = {
            {
                Title = "Yeah sure",
                Icon = "arrow-right",
                Variant = "Primary",
                Callback = function()
                    FoxnameCopyToClipboard("https://discord.gg/v8ZPq4y2nD")

                    ctx.WindUI:Notify({
                        Title = "Success",
                        Content = "Discord invite link copied to your clipboard paste it on your browser",
                        Duration = 2.5,
                    })
                end,
            },
            {
                Title = "No fuck off",
                Icon = "x",
                Variant = "Secondary",
                Callback = function() end,
            },
        },
    })

    local color = Color3.fromRGB
    local color2 = Color3.fromHex

    ctx.Window = ctx.WindUI:CreateWindow({
        Title = fn19("Foxname - Murder Mystery 2", Color3.fromRGB(255, 64, 96), color(255, 186, 220)),
        Author = "discord.gg/v8ZPq4y2nD",
        Theme = "Rose",
        Size = UDim2.fromOffset(520, 420),
        Folder = "Foxname_MM2",
        SideBarWidth = 200,
        Enabled = true,
        Draggable = true,
        OnlyMobile = false,
        ScrollBarEnabled = true,
        Icon = "rbxassetid://133245078123989",
        Background = "rbxassetid://82503368188240",
        BackgroundImageTransparency = 0.6,
        User = { Enabled = true, Anonymous = false },
        OpenButton = {
            Title = "Open Menu",
            CornerRadius = UDim.new(1, 0),
            StrokeThickness = 2,
            Enabled = true,
            Draggable = true,
            OnlyMobile = false,
            Color = ColorSequence.new(Color3.fromHex("#ff0000"), Color3.fromHex("#b50000"), color2("#ff2929")),
        },
    })

    ctx.foxnameMM2Runtime.window = ctx.Window

    ctx.Window:Tag({ Title = "Release", Icon = "rocket", Color = Color3.fromRGB(255, 13, 49) })
    ctx.isOwner = false

    local function fn20()
        local dummyTab = setmetatable({}, {
            __index = function(self, k)
                return function()
                    return self
                end
            end,
        })
        local v11 = dummyTab
        local v12 = dummyTab

        local v13 = ctx.Window:Section({
            Title = "Info",
            Opened = true,
            Icon = "info",
            Box = true,
            BoxBorder = true,
            IconColor = Color3.fromRGB(120, 190, 255),
        })
        budgetYield()

        local discordTab = v13:Tab({ Title = "Discord", Icon = "messages-square" })
        budgetYield()
        local compatTab = v13:Tab({ Title = "UNC / sUNC", Icon = "badge-check" })
        budgetYield()
        local visualsTab = ctx.Window:Tab({ Title = "Visuals", Icon = "eye" })
        budgetYield()
        local crosshairTab = ctx.Window:Tab({ Title = "Crosshair", Icon = "crosshair" })
        budgetYield()
        local combatTab = ctx.Window:Tab({ Title = "Combat", Icon = "crosshair" })
        budgetYield()
        local miscTab = ctx.Window:Tab({ Title = "Misc", Icon = "wrench" })
        budgetYield()
        local movementTab = ctx.Window:Tab({ Title = "Player", Icon = "user" })
        budgetYield()
        local farmTab = ctx.Window:Tab({ Title = "Farm", Icon = "coins" })
        budgetYield()
        local animsTab = ctx.Window:Tab({ Title = "Anims", Icon = "play" })
        budgetYield()
        local radioTab = ctx.Window:Tab({ Title = "Radio", Icon = "radio" })
        budgetYield()
        local teleportsTab = ctx.Window:Tab({ Title = "Teleports", Icon = "navigation" })
        budgetYield()
        local settingsTab = ctx.Window:Tab({ Title = "Settings", Icon = "settings" })
        budgetYield()

        local tbl3 = {
            Messages = v11,
            Panel = v12,
            Discord = discordTab,
            Compatibility = compatTab,
            Donate = donateTab,
            Visuals = visualsTab,
            Crosshair = crosshairTab,
            Combat = combatTab,
            Misc = miscTab,
            Movement = movementTab,
            Farm = farmTab,
            Anims = animsTab,
            Radio = radioTab,
            Teleports = teleportsTab,
            Settings = settingsTab,
        }

        tbl3.ESP = tbl3.Visuals
        tbl3.LocalPlayer = tbl3.Movement
        tbl3.Aim = tbl3.Combat
        tbl3.Player = tbl3.Movement

        return tbl3
    end

    ctx.Tabs = fn20()
    game:GetService("RunService").Heartbeat:Wait()

    local HttpService2 = game:GetService("HttpService")
    local str2 = "v8ZPq4y2nD"
    local str3 = "https://discord.gg/" .. str2
    local str4 = "https://discord.com/api/v10/invites/" .. str2 .. "?with_counts=true&with_expiration=true"

    local v11 = ctx.Tabs.Discord:Paragraph({
        Title = "Foxname Community",
        Desc = "Loading Discord information...",
        Image = "messages-square",
        ImageSize = 42,
    })

    local function fn22(arg)
        return FoxnameCopyToClipboard(arg)
    end

    local function fn23()
        local ok, result = pcall(function()
            return HttpService2:JSONDecode(game:HttpGet(str4))
        end)

        if ok and type(result) == "table" and type(result.guild) == "table" then
            return result
        end
        return nil
    end

    local function fn24(arg, arg2)
        if arg then
            local guild = arg.guild
            local icon = type(guild.icon) == "string"
                    and ("https://cdn.discordapp.com/icons/" .. tostring(guild.id) .. "/" .. guild.icon .. ".png?size=1024")
                or "messages-square"

            pcall(function()
                v11:SetTitle(tostring(guild.name or "Foxname Community"))
                v11:SetDesc(
                    '<font color="#22C55E"><b>LIVE</b></font>  Foxname community server'
                        .. "\nMembers: "
                        .. tostring(arg.approximate_member_count or "?")
                        .. "  |  Online: "
                        .. tostring(arg.approximate_presence_count or "?")
                        .. '\n<font color="#94A3B8">discord.gg/'
                        .. str2
                        .. "</font>"
                )
                v11:SetImage(icon, 42)
            end)

            if arg2 then
                ctx.WindUI:Notify({
                    Title = "Discord",
                    Content = "Community information updated",
                    Icon = "refresh-cw",
                    Duration = 2,
                })
            end

            return true
        end

        pcall(function()
            v11:SetTitle("Foxname Community")
            v11:SetDesc("Live Discord information is unavailable.\n" .. str3)
            v11:SetImage("wifi-off", 34)
        end)

        if arg2 then
            ctx.WindUI:Notify({
                Title = "Discord",
                Content = "Could not refresh Discord information",
                Icon = "triangle-alert",
                Duration = 2,
            })
        end

        return false
    end

    local function fn25(arg)
        task.spawn(function()
            fn24(fn23(), arg)
        end)
    end

    ctx.Tabs.Discord:Button({
        Title = "Copy Discord Invite",
        Icon = "copy",
        Callback = function()
            if fn22(str3) then
                ctx.WindUI:Notify({
                    Title = "Discord",
                    Content = "Invite copied to clipboard",
                    Icon = "check",
                    Duration = 2,
                })
            else
                ctx.WindUI:Notify({ Title = "Discord", Content = str3, Icon = "link", Duration = 4 })
            end
        end,
    })

    budgetYield()

    ctx.Tabs.Discord:Button({
        Title = "Refresh Discord Info",
        Icon = "refresh-cw",
        Callback = function()
            fn25(true)
        end,
    })

    local str5 = tostring(genv.FOXNAME_COMPATIBILITY_REPORT_ENDPOINT or "")
    local tbl3 = {}

    for _, check in ipairs(v10.checks) do
        table.insert(tbl3, (check.ok and "[PASS] " or "[FAIL] ") .. check.name)
    end

    ctx.Tabs.Compatibility:Paragraph({
        Title = "Executor: " .. v10.executor,
        Desc = "Compatibility: " .. tostring(v10.score) .. "%\n" .. table.concat(tbl3, "\n"),
        Image = v10.score == 100 and "badge-check" or "triangle-alert",
        ImageSize = 38,
    })

    budgetYield()

    ctx.Tabs.Compatibility:Paragraph({
        Title = "Feature Support",
        Desc = #v10.unsupported == 0 and "No unsupported script features were detected."
            or "These features may not work:\n- " .. table.concat(v10.unsupported, "\n- "),
        Image = #v10.unsupported == 0 and "circle-check" or "list-x",
        ImageSize = 34,
    })

    local function foxnameSendCompatibilityReport(arg, arg2)
        if v10.score >= 100 and not arg2 then
            return true
        end
        local request_2 = resolveHttpRequest()
        if type(request_2) ~= "function" then
            return false
        end
        local tbl4 = {}
        local embeds = {}

        local tbl5 = {
            title = arg2 and "Anonymous MM2 Compatibility Test" or "Anonymous MM2 Compatibility Report",
            description = arg2 and "This report was manually triggered by the script owner."
                or "An executor compatibility problem was detected during startup.",
            color = 16753920,
        }

        local fields = {}
        local tbl6 = { name = "Executor", value = "`" .. v10.executor .. "`", inline = true }
        local tbl7 = { name = "Compatibility", value = "`" .. tostring(v10.score) .. "%`", inline = true }

        local tbl8 = {
            name = "Missing APIs",
            value = #v10.missing > 0 and table.concat(v10.missing, "\n") or "None",
            inline = false,
        }

        local tbl9 = {
            name = "Affected features",
            value = #v10.unsupported > 0 and table.concat(v10.unsupported, "\n") or "None",
            inline = false,
        }

        fields[1] = tbl6
        fields[2] = tbl7
        fields[3] = tbl8
        fields[4] = tbl9
        tbl5.fields = fields
        embeds[1] = tbl5
        tbl4.embeds = embeds

        local ok, result = pcall(request_2, {
            Url = str5,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = HttpService2:JSONEncode(tbl4),
        })

        local flag6 = ok and type(result) == "table"

        if flag6 then
            flag6 = tonumber(result.StatusCode or result.Status or result.status_code)
        end

        flag6 = flag6 or nil
        ok = ok and (flag6 == nil or flag6 >= 200 and flag6 < 300)

        if arg then
            ctx.WindUI:Notify({
                Title = "Compatibility",
                Content = ok and "Anonymous compatibility report sent" or "Compatibility report could not be sent",
                Icon = ok and "check" or "x",
                Duration = 3,
            })
        end

        return ok
    end

    genv.__FoxnameSendCompatibilityReport = foxnameSendCompatibilityReport

    task.defer(function()
        ctx.WindUI:Notify({
            Title = "Compatibility Test",
            Content = tostring(v10.score) .. "% compatible (open the UNC / sUNC tab for more information)",
            Icon = v10.score == 100 and "badge-check" or "triangle-alert",
            Duration = 5,
        })

        if v10.score < 100 then
            task.spawn(foxnameSendCompatibilityReport, false)
        end

        task.spawn(function()
            local v12 = nil

            for i = 1, 8 do
                v12 = fn23()
                if not v12 then
                    task.wait(1.5)
                    continue
                end
                break
            end

            fn24(v12, false)
        end)
    end)
end
