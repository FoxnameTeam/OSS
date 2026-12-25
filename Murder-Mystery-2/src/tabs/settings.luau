return function(ctx)
    local HttpService = ctx.HttpService
    local Hub = ctx.Hub
    local budgetYield = ctx.budgetYield
    local function fn39()
        ctx.Tabs.Settings:Section({
            Title = "Mobile Button Style",
            TextXAlignment = "Center",
            TextSize = 17,
            Opened = true,
        })

        ctx.Tabs.Settings:Colorpicker({
            Title = "Mobile Button Icon Color",
            Desc = "Changes the icon, divider and outer outline color of every action button.",
            Flag = "Settings_MobileButtonAccent",
            Default = Hub.TouchButtons.Theme.accentColor,
            Callback = function(arg)
                Hub.TouchButtons.SetThemeColor("outlineColor", arg)
            end,
        })

        ctx.Tabs.Settings:Divider()

        local function fn40(arg)
            if type(arg) ~= "string" then
                return nil
            end
            local match = arg:match("^%s*(.-)%s*$")
            if match == "" then
                return ""
            end

            if match:match("^%d+$") then
                return "rbxassetid://" .. match
            end

            if match:match("^rbxassetid://") or match:match("^https?://") then
                return match
            end
            return nil
        end

        local tbl7 = {}

        for k in pairs(ctx.WindUI:GetThemes()) do
            table.insert(tbl7, k)
        end

        local nowUsingTheme = tbl7[1]
        budgetYield()

        ctx.Tabs.Settings:Section({
            Title = "Theme / Background",
            TextXAlignment = "Center",
            TextSize = 17,
            Opened = true,
        })

        ctx.Tabs.Settings:Dropdown({
            Title = "Select Theme",
            Flag = "Settings_Theme",
            Values = tbl7,
            Value = tbl7[1],
            Callback = function(arg)
                nowUsingTheme = arg
            end,
        })

        ctx.Tabs.Settings:Button({
            Title = "Apply Theme",
            Callback = function()
                if nowUsingTheme then
                    ctx.WindUI:SetTheme(nowUsingTheme)
                    ctx.WindUI:Notify({
                        Title = "Theme Applied",
                        Content = "Now using theme: " .. nowUsingTheme,
                        Duration = 2,
                    })
                else
                    ctx.WindUI:Notify({ Title = "Error", Content = "No theme selected!", Icon = "x", Duration = 2 })
                end
            end,
        })

        local tbl8 = {
            ["No Background"] = "rbxassetid://0",
            Main = "rbxassetid://82503368188240",
            Extra = "rbxassetid://75141440720375",
            ["Extra 1"] = "rbxassetid://131127340766745",
            Furina = "rbxassetid://133222171266319",
            ["Extra 2"] = "rbxassetid://103408204293875",
        }

        local main = tbl8.Main

        ctx.Tabs.Settings:Dropdown({
            Title = "Select Background",
            Flag = "Settings_Background",
            Values = { "No Background", "Main", "Extra", "Extra 1", "Extra 2", "Furina" },
            Value = "Main",
            Callback = function(arg)
                main = tbl8[arg]

                pcall(function()
                    ctx.Window:SetBackgroundImage(main)
                end)
            end,
        })

        ctx.Tabs.Settings:Input({
            Title = "Background ID / URL",
            Flag = "Settings_CustomBackground",
            Type = "Input",
            Placeholder = "rbxassetid://1234567890 or https://...",
            Callback = function(arg)
                local v9 = fn40(tostring(arg or ""))

                if v9 == nil then
                    ctx.WindUI:Notify({
                        Title = "Invalid URL",
                        Content = "Use rbxassetid://<id> or https:// URL",
                        Icon = "alert-triangle",
                        Duration = 2,
                    })

                    return
                end

                if v9 == "" then
                    return
                end
                main = v9

                pcall(function()
                    ctx.Window:SetBackgroundImage(main)
                end)
            end,
        })

        budgetYield()

        ctx.Tabs.Settings:Section({ Title = "Keybind", TextXAlignment = "Center", TextSize = 17, Opened = true })

        ctx.Tabs.Settings:Keybind({
            Title = "Keybind",
            Flag = "Settings_MenuKeybind",
            Value = "H",
            Callback = function()
                ctx.Window:Toggle()
            end,
        })

        ctx.Tabs.Settings:Divider()
        budgetYield()

        ctx.Tabs.Settings:Section({ Title = "Configs", TextXAlignment = "Center", TextSize = 17, Opened = true })
        local configManager = ctx.Window.ConfigManager
        local str = "default"
        local v9 = nil
        local v10 = nil
        local v11 = nil
        local str2 = "FoxnameAutoLoad"
        local str3 = "FoxnameButtonPositions"
        local str4 = "FoxnameCoinFarmState"
        local flag7 = false
        local str5 = "default"

        local function fn41(arg)
            local str6 = tostring(arg or "")
                :match("^%s*(.-)%s*$")
                :gsub("%.json$", "")
                :gsub("[^%w_%-]", "_")
                :gsub("_+", "_")
                :sub(1, 48)

            if str6 == "" then
                str6 = "default"
            end

            return str6
        end

        local function fn42(arg)
            if typeof(arg) ~= "UDim2" then
                return nil
            end
            return { arg.X.Scale, arg.X.Offset, arg.Y.Scale, arg.Y.Offset }
        end

        local function fn43(arg)
            if type(arg) ~= "table" then
                return nil
            end
            local num = tonumber(arg[1])
            local num2 = tonumber(arg[2])
            local num3 = tonumber(arg[3])
            local num4 = tonumber(arg[4])
            if not num or not num2 or not num3 or not num4 then
                return nil
            end
            return UDim2.new(num, num2, num3, num4)
        end

        local function fn44()
            for _, v12 in ipairs({
                Hub.XRayButtonState,
                Hub.AimlockButtonState,
                Hub.GetGunButtonState,
                Hub.BombJumpButtonState,
                Hub.ThrowKnifeButtonState,
                Hub.WallPhaseButtonState,
                Hub.FlyButtonState,
                Hub.NoclipButtonState,
                Hub.QuickMenuState,
            }) do
                if v12.button and v12.button.Parent then
                    v12.position = v12.button.Position
                end
            end

            if Hub.AutoShootTouchButton and Hub.AutoShootTouchButton.Parent then
                Hub.AutoShootDragState.buttonPos = Hub.AutoShootTouchButton.Position
            end
        end

        local function fn45()
            fn44()

            return {
                xray = fn42(Hub.XRayButtonState.position),
                aimlock = fn42(Hub.AimlockButtonState.position),
                getGun = fn42(Hub.GetGunButtonState.position),
                bombJump = fn42(Hub.BombJumpButtonState.position),
                throwKnife = fn42(Hub.ThrowKnifeButtonState.position),
                wallPhase = fn42(Hub.WallPhaseButtonState.position),
                fly = fn42(Hub.FlyButtonState.position),
                noclip = fn42(Hub.NoclipButtonState.position),
                quickMenu = fn42(Hub.QuickMenuState.position),
                autoShoot = fn42(Hub.AutoShootDragState.buttonPos),
            }
        end

        local function fn46(arg, arg2)
            if type(arg) ~= "table" then
                return false
            end

            if type(arg.CustomData) ~= "table" then
                arg.CustomData = {}
            end

            arg.CustomData[str3] = fn45()

            arg.CustomData[str4] = {
                enabled = Hub.CoinFarm.enabled == true,
                xpFarm = Hub.CoinFarm.xpFarmEnabled == true,
                endRound = Hub.CoinFarm.endRoundEnabled == true,
                mode = Hub.CoinFarm.lobbyFarmEnabled and "Lobby" or Hub.CoinFarm.mode,
                position = Hub.CoinFarm.position,
                movementMode = Hub.CoinFarm.movementMode or "Stop and Go",
                targetingMethod = Hub.CoinFarm.targetingMethod or "Advanced method",
                autoExecute = Hub.AutoExecuteOnTeleport ~= false,
                autoSaveConfig = Hub.AutoSaveConfig == true,
                speed = math.clamp(math.floor(tonumber(Hub.CoinFarm.speed) or 28), 10, 60),
                lobbyFarm = Hub.CoinFarm.lobbyFarmEnabled == true,
                serverHopLowPlayers = Hub.CoinFarm.serverHopLowPlayers == true,
                serverHopThreshold = Hub.CoinFarm.serverHopPlayerThreshold,
                serverHopTimerEnabled = Hub.CoinFarm.serverHopTimerEnabled == true,
                serverHopTimerMinutes = Hub.CoinFarm.serverHopTimerMinutes,
                antiBot = Hub.CoinFarm.antiBotEnabled == true,
                autoPrestige = Hub.AutoPrestige.enabled == true,
                autoClaimRewards = Hub.AutoClaimReward.enabled == true,
                blackScreen = Hub.CoinFarm.blackScreenEnabled == true,
                disable3D = Hub.CoinFarm.disable3DRendering == true,
                eventBox = Hub.EventBox and Hub.EventBox.selectedBox or nil,
                eventCurrency = Hub.EventBox and Hub.EventBox.selectedCurrency or nil,
                autoBuyBoxes = Hub.EventBox and Hub.EventBox.autoBuy == true or false,
            }

            arg.CustomData[str2] = flag7 and fn41(str5) == fn41(arg2)
            return true
        end

        local function fn47(arg)
            local customData = type(arg) == "table" and arg.CustomData
            local flag8 = type(customData) == "table" and customData[str4]
            if type(flag8) ~= "table" then
                return false
            end
            local endRoundEnabled = flag8.endRound == true
            local xpFarmEnabled = flag8.xpFarm == true and endRoundEnabled
            local mode = flag8.mode == "Tween" and "Tween"
                or (flag8.mode == "Stealth" and "Stealth")
                or (flag8.mode == "Lobby" and "Lobby" or "CFrame")
            local position = flag8.position == "Under" and "Under" or "Normal"
            local movementMode = flag8.movementMode == "Continuous" and "Continuous" or "Stop and Go"
            local targetingMethod = flag8.targetingMethod == "Simple method" and "Simple method" or "Advanced method"
            Hub.CoinFarm.lobbyFarmEnabled = flag8.lobbyFarm == true or flag8.mode == "Lobby"
            Hub.CoinFarm.targetingMethod = targetingMethod
            if flag8.autoExecute ~= nil then
                Hub.AutoExecuteOnTeleport = flag8.autoExecute == true
            end
            if flag8.autoSaveConfig ~= nil then
                Hub.AutoSaveConfig = flag8.autoSaveConfig == true
            end
            Hub.CoinFarm.endRoundEnabled = endRoundEnabled
            Hub.CoinFarm.xpFarmEnabled = xpFarmEnabled
            Hub.CoinFarm.mode = mode
            Hub.CoinFarm.position = position
            Hub.CoinFarm.movementMode = movementMode
            Hub.CoinFarm.serverHopLowPlayers = flag8.serverHopLowPlayers == true
            Hub.CoinFarm.serverHopPlayerThreshold =
                math.clamp(math.floor(tonumber(flag8.serverHopThreshold) or 4), 1, 6)
            Hub.CoinFarm.serverHopTimerEnabled = flag8.serverHopTimerEnabled == true
            Hub.CoinFarm.serverHopTimerMinutes =
                math.clamp(math.floor(tonumber(flag8.serverHopTimerMinutes) or 15), 10, 30)
            Hub.CoinFarm.antiBotEnabled = flag8.antiBot == true
            local speed = math.clamp(math.floor(tonumber(flag8.speed) or 28), 10, 60)
            Hub.CoinFarm.speed = speed
            Hub.CoinFarm.currentCoin = nil
            Hub.CoinFarm.CancelTween()

            if position ~= "Under" then
                Hub.CoinFarm.DisableUnder()
            end

            local function fn48(arg2, arg3)
                if arg2 and type(arg2.Set) == "function" then
                    pcall(function()
                        arg2:Set(arg3)
                    end)
                end
            end

            local function fn49(arg2, arg3)
                if arg2 and type(arg2.Select) == "function" then
                    pcall(function()
                        arg2:Select(arg3)
                    end)
                else
                    fn48(arg2, arg3)
                end
            end

            fn48(Hub.CoinFarm.endRoundControl, endRoundEnabled)

            if type(Hub.CoinFarm.UpdateXPFarmLock) == "function" then
                Hub.CoinFarm.UpdateXPFarmLock()
            end

            fn48(Hub.CoinFarm.xpFarmControl, xpFarmEnabled)
            fn49(Hub.CoinFarm.modeControl, Hub.CoinFarm.lobbyFarmEnabled and "Lobby" or mode)
            fn49(Hub.CoinFarm.positionControl, position)
            fn49(Hub.CoinFarm.movementModeControl, movementMode)
            fn49(Hub.CoinFarm.targetingMethodControl, targetingMethod)
            if Hub.AutoExecuteControl then
                fn48(Hub.AutoExecuteControl, Hub.AutoExecuteOnTeleport)
            end
            if Hub.AutoSaveConfigControl then
                fn48(Hub.AutoSaveConfigControl, Hub.AutoSaveConfig)
            end
            budgetYield()
            fn48(Hub.CoinFarm.serverHopControl, Hub.CoinFarm.serverHopLowPlayers)
            fn48(Hub.CoinFarm.serverHopThresholdControl, Hub.CoinFarm.serverHopPlayerThreshold)
            fn48(Hub.CoinFarm.serverHopTimerToggle, Hub.CoinFarm.serverHopTimerEnabled)
            fn48(Hub.CoinFarm.serverHopTimerControl, Hub.CoinFarm.serverHopTimerMinutes)
            fn48(Hub.CoinFarm.speedControl, speed)
            fn48(Hub.CoinFarm.lobbyFarmControl, Hub.CoinFarm.lobbyFarmEnabled)
            fn48(Hub.CoinFarm.antiBotControl, Hub.CoinFarm.antiBotEnabled)
            budgetYield()
            Hub.AutoPrestige.SetEnabled(flag8.autoPrestige == true)
            fn48(Hub.AutoPrestige.control, Hub.AutoPrestige.enabled)
            Hub.AutoClaimReward.SetEnabled(flag8.autoClaimRewards ~= false)
            fn48(Hub.AutoClaimReward.control, Hub.AutoClaimReward.enabled)
            Hub.CoinFarm.SetBlackScreen(flag8.blackScreen == true, true)
            Hub.CoinFarm.Set3DRenderingDisabled(flag8.disable3D == true, true)
            fn48(Hub.CoinFarm.blackScreenControl, flag8.blackScreen == true)
            fn48(Hub.CoinFarm.renderingControl, flag8.disable3D == true)
            local eventBox = Hub.EventBox

            if type(eventBox) == "table" then
                if type(flag8.eventBox) == "string" and eventBox.boxes[flag8.eventBox] then
                    eventBox.selectedBox = flag8.eventBox
                    fn49(eventBox.boxDropdown, flag8.eventBox)
                end

                if type(flag8.eventCurrency) == "string" then
                    eventBox.selectedCurrency = flag8.eventCurrency
                    fn49(eventBox.currencyDropdown, flag8.eventCurrency)
                end

                fn48(eventBox.autoBuyControl, flag8.autoBuyBoxes == true)
            end

            fn48(Hub.CoinFarm.toggleControl, flag8.enabled == true)

            if flag8.enabled == true and not Hub.CoinFarm.enabled then
                Hub.CoinFarm.SetEnabled(true)
            end

            return true
        end

        local function fn48(arg, arg2)
            local v12 = fn43(arg2)
            if not v12 then
                return
            end
            arg.position = v12

            if arg.button and arg.button.Parent then
                arg.button.Position = v12
            end
        end

        local function fn49(arg)
            local flag8 = type(arg) == "table" and type(arg.CustomData) == "table" and arg.CustomData[str3] or nil
            if type(flag8) ~= "table" then
                return false
            end
            fn48(Hub.XRayButtonState, flag8.xray)
            fn48(Hub.AimlockButtonState, flag8.aimlock)
            fn48(Hub.GetGunButtonState, flag8.getGun)
            fn48(Hub.BombJumpButtonState, flag8.bombJump)
            fn48(Hub.ThrowKnifeButtonState, flag8.throwKnife)
            fn48(Hub.WallPhaseButtonState, flag8.wallPhase)
            fn48(Hub.FlyButtonState, flag8.fly)
            fn48(Hub.NoclipButtonState, flag8.noclip)
            fn48(Hub.QuickMenuState, flag8.quickMenu)
            local v12 = fn43(flag8.autoShoot)

            if v12 then
                Hub.AutoShootDragState.buttonPos = v12

                if Hub.AutoShootTouchButton and Hub.AutoShootTouchButton.Parent then
                    Hub.AutoShootTouchButton.Position = v12
                end
            end

            return true
        end

        local initConfigsCache = nil
        local useInitConfigCache = true

        local function fn50()
            if useInitConfigCache and initConfigsCache then
                return initConfigsCache
            end
            local tbl9 = {}
            local tbl10 = {}
            if type(configManager) ~= "table" or type(configManager.AllConfigs) ~= "function" then
                return tbl9
            end

            local ok, result = pcall(function()
                return configManager:AllConfigs()
            end)

            if ok and type(result) == "table" then
                for k, v12 in pairs(result) do
                    if type(v12) ~= "string" then
                        v12 = nil

                        if type(k) == "string" then
                            v12 = k
                        end
                    end

                    if v12 then
                        v12 = v12:match("([^/\\]+)$") or v12
                        local v13 = fn41(v12)

                        if not tbl10[v13] then
                            tbl10[v13] = true
                            table.insert(tbl9, v13)
                        end
                    end
                end
            end

            table.sort(tbl9)
            if useInitConfigCache then
                initConfigsCache = tbl9
            end
            return tbl9
        end

        local function fn51()
            return fn50()
        end

        local function fn52(arg)
            local path = type(configManager) == "table" and type(configManager.Path) == "string" and configManager.Path
                or "WindUI/Foxname_MM2/config/"

            if not path:match("[/\\]$") then
                path ..= "/"
            end

            return path .. fn41(arg) .. ".json"
        end

        local function fn53()
            local path = type(configManager) == "table" and type(configManager.Path) == "string" and configManager.Path
                or "WindUI/Foxname_MM2/config/"

            if not path:match("[/\\]$") then
                path ..= "/"
            end

            return path .. "_foxname_autoload.txt"
        end

        local function fn54()
            local match = fn53():match("^(.*)[/\\][^/\\]+$")
            if not match or match == "" then
                return true
            end

            if type(isfolder) == "function" then
                local ok, result = pcall(isfolder, match)
                if ok and result then
                    return true
                end
            end

            if type(makefolder) ~= "function" then
                return false
            end
            return pcall(makefolder, match)
        end

        local function fn55(arg)
            if type(readfile) ~= "function" then
                return nil
            end
            local v12 = fn52(arg)

            if type(isfile) == "function" then
                local ok, result = pcall(isfile, v12)
                if not ok or not result then
                    return nil
                end
            end

            local ok, result = pcall(readfile, v12)
            if not ok or type(result) ~= "string" then
                return nil
            end
            local ok2, result2 = pcall(HttpService.JSONDecode, HttpService, result)
            return ok2 and type(result2) == "table" and result2 or nil
        end

        local function fn56(arg, arg2)
            if type(writefile) ~= "function" or type(arg2) ~= "table" then
                return false
            end
            local ok, result = pcall(HttpService.JSONEncode, HttpService, arg2)
            if not ok then
                return false
            end
            return pcall(writefile, fn52(arg), result)
        end

        local function fn57(arg)
            if type(arg) ~= "string" then
                return nil
            end
            local match, v12 = arg:match("^%s*([01])%s*\r?\n%s*(.-)%s*$")
            if not match then
                return nil
            end
            local v13 = fn41(v12)
            if match ~= "1" or v13 == "None" or v13 == "Disabled" then
                return false, "default"
            end
            return true, v13
        end

        local function fn58(arg)
            if type(readfile) ~= "function" then
                return nil
            end

            if type(isfile) == "function" then
                local ok, result = pcall(isfile, arg)
                if not ok or not result then
                    return nil
                end
            end

            local ok, result = pcall(readfile, arg)
            if not ok then
                return nil
            end
            return fn57(result)
        end

        local function fn59()
            if type(writefile) ~= "function" then
                return false
            end

            if not fn54() then
                return false
            end
            local flag8 = flag7 == true
            local str6 = flag8 and fn41(str5) or "default"
            return pcall(writefile, fn53(), (flag8 and "1" or "0") .. "\n" .. str6)
        end

        local function fn60(arg)
            local v12 = fn41(arg)

            for _, v13 in ipairs(fn50()) do
                if fn41(v13) == v12 then
                    return true
                end
            end

            return false
        end

        local function fn61()
            flag7 = false
            str5 = "default"
            local txt, v12 = fn58(fn53())
            local flag8 = false

            if txt == nil then
                txt, v12 = fn58("FoxnameMM2/auto_load_config.txt")
                flag8 = txt ~= nil
            end

            if txt ~= nil then
                if txt and fn60(v12) then
                    flag7 = true
                    str5 = fn41(v12)
                    v9 = str5
                elseif txt then
                    fn59()
                end

                if flag8 then
                    fn59()
                end

                return flag7
            end

            for _, v13 in ipairs(fn50()) do
                local v14 = fn55(v13)
                local custom = v14 and v14.__custom

                if type(custom) == "table" and custom[str2] == true then
                    flag7 = true
                    str5 = fn41(v13)
                    v9 = str5
                    fn59()
                    return true
                end
            end

            return false
        end

        local function fn62()
            local v12 = flag7 and fn41(str5) or nil
            local flag8 = v12 == nil or fn60(v12)

            for _, v13 in ipairs(fn50()) do
                local v14 = fn55(v13)

                if v14 then
                    if type(v14.__custom) ~= "table" then
                        v14.__custom = {}
                    end

                    v14.__custom[str2] = v12 ~= nil and fn41(v13) == v12
                    fn56(v13, v14)
                end
            end

            return fn59() and flag8
        end

        fn61()

        local function fn63(arg)
            local v12 = fn41(arg)

            for _, v13 in ipairs(fn50()) do
                if v13 == v12 then
                    return true
                end
            end

            return false
        end

        local function fn64()
            local tbl9 = { "None" }

            for _, v12 in ipairs(fn50()) do
                table.insert(tbl9, v12)
            end

            local str6 = "None"

            if flag7 and fn63(str5) then
                str6 = fn41(str5)
            elseif flag7 then
                flag7 = false
                str5 = "default"
                fn62()
            end

            if v11 then
                pcall(function()
                    v11:Refresh(tbl9)
                end)

                pcall(function()
                    v11:Select(str6)
                end)
            end

            if Hub.AutoLoadConfigControl and type(Hub.AutoLoadConfigControl.Set) == "function" then
                pcall(function()
                    Hub.AutoLoadConfigControl:Set(flag7, false, true)
                end)
            end
        end

        local function fn65(arg)
            local v12 = fn51()
            arg = arg or v9
            arg = arg and fn41(arg) or nil
            local flag8 = false

            for _, v13 in ipairs(v12) do
                if v13 == arg then
                    flag8 = true
                    break
                end
            end

            v9 = flag8 and arg or v12[1]

            if v10 then
                pcall(function()
                    v10:Refresh(v12)
                end)

                pcall(function()
                    v10:Select(v9)
                end)
            end
        end

        local function fn66(arg)
            if type(configManager) ~= "table" or type(configManager.CreateConfig) ~= "function" then
                return nil
            end

            local ok, result = pcall(function()
                return configManager:CreateConfig(fn41(arg))
            end)

            return ok and result or nil
        end

        local function fn67(arg)
            if not arg then
                return false, "Config manager is unavailable"
            end

            local ok, result = pcall(function()
                return arg:Save()
            end)

            if ok and result ~= false then
                return true
            end

            if
                type(writefile) ~= "function"
                or type(arg.Path) ~= "string"
                or type(configManager) ~= "table"
                or type(configManager.Parser) ~= "table"
            then
                return false, tostring(result)
            end

            if type(ctx.Window.PendingFlags) == "table" and type(arg.Register) == "function" then
                for k, pendingFlag in pairs(ctx.Window.PendingFlags) do
                    pcall(function()
                        arg:Register(k, pendingFlag)
                    end)
                end
            end

            local tbl9 = {
                __version = tonumber(arg.Version) or 1.2,
                __elements = {},
                __autoload = arg.AutoLoad == true,
                __custom = type(arg.CustomData) == "table" and arg.CustomData or {},
            }

            local v12 = pairs
            local elements = arg.Elements or {}

            for k, element in v12(elements) do
                local flag8 = type(element) == "table" and configManager.Parser[element.__type] or nil

                if flag8 and type(flag8.Save) == "function" then
                    local ok2, result2 = pcall(flag8.Save, element)

                    if ok2 then
                        local HttpService2 = game:GetService("HttpService")

                        if pcall(HttpService2.JSONEncode, HttpService2, result2) then
                            tbl9.__elements[tostring(k)] = result2
                        end
                    end
                end
            end

            local HttpService2 = game:GetService("HttpService")
            local ok2, result2 = pcall(HttpService2.JSONEncode, HttpService2, tbl9)
            if not ok2 then
                return false, tostring(result2)
            end
            local ok3, result3 = pcall(writefile, arg.Path, result2)
            return ok3, ok3 and nil or tostring(result3)
        end

        ctx.Tabs.Settings:Input({
            Title = "Config Name",
            Value = "default",
            Placeholder = "default",
            Callback = function(arg)
                str = fn41(arg)
            end,
        })

        v10 = ctx.Tabs.Settings:Dropdown({
            Title = "Selected Config",
            Values = fn51(),
            Value = v9,
            AllowNone = true,
            Callback = function(arg)
                if arg then
                    v9 = fn41(arg)
                else
                    v9 = nil
                end
            end,
        })

        Hub.AutoExecuteControl = ctx.Tabs.Settings:Toggle({
            Title = "Auto Execute",
            Flag = "Settings_AutoExecute",
            Default = Hub.AutoExecuteOnTeleport ~= false,
            Callback = function(val)
                Hub.AutoExecuteOnTeleport = val and true or false
            end,
        })

        Hub.AutoLoadConfigControl = ctx.Tabs.Settings:Toggle({
            Title = "Auto Load Config",
            Flag = "Settings_AutoLoadConfig",
            Default = flag7,
            Callback = function(val)
                flag7 = val and true or false
                if flag7 then
                    if not str5 or str5 == "None" or str5 == "default" then
                        str5 = v9 or "default"
                    end
                end
                fn62()
                fn64()
            end,
        })

        local autoSaveLoopRunning = false
        Hub.AutoSaveConfig = false
        Hub.AutoSaveConfigControl = ctx.Tabs.Settings:Toggle({
            Title = "Auto Save Config",
            Flag = "Settings_AutoSaveConfig",
            Default = false,
            Callback = function(val)
                Hub.AutoSaveConfig = val and true or false
                if Hub.AutoSaveConfig then
                    local targetName = fn41(v9 or str or "default")
                    local conf = fn66(targetName)
                    if conf then
                        fn46(conf, targetName)
                        fn67(conf)
                    end
                    if not autoSaveLoopRunning then
                        autoSaveLoopRunning = true
                        task.spawn(function()
                            while ctx.foxnameMM2Runtime.alive and not ctx.isTerminated and Hub.AutoSaveConfig do
                                task.wait(30)
                                if ctx.foxnameMM2Runtime.alive and not ctx.isTerminated and Hub.AutoSaveConfig then
                                    local name = fn41(v9 or str or "default")
                                    local c = fn66(name)
                                    if c then
                                        fn46(c, name)
                                        fn67(c)
                                    end
                                end
                            end
                            autoSaveLoopRunning = false
                        end)
                    end
                end
            end,
        })

        local function fn68()
            local str6 = flag7 and fn63(str5) and fn41(str5) or "None"
            local tbl9 = { "None" }

            for _, v12 in ipairs(fn50()) do
                table.insert(tbl9, v12)
            end

            v11 = ctx.Tabs.Settings:Dropdown({
                Title = "Auto Load Config",
                Values = tbl9,
                Value = str6,
                AllowNone = false,
                Callback = function(arg)
                    if type(arg) == "table" then
                        arg = arg[1] or next(arg)
                    end

                    local str7 = tostring(arg or "None")

                    if str7 == "None" or str7 == "Disabled" then
                        flag7 = false
                        str5 = "default"
                    else
                        flag7 = true
                        str5 = fn41(str7)
                    end

                    if Hub.AutoLoadConfigControl and type(Hub.AutoLoadConfigControl.Set) == "function" then
                        pcall(function()
                            Hub.AutoLoadConfigControl:Set(flag7, false, true)
                        end)
                    end

                    if not fn62() and flag7 then
                        flag7 = false
                        str5 = "default"
                        task.defer(fn64)

                        ctx.WindUI:Notify({
                            Title = "Config Error",
                            Content = "Executor file storage is unavailable",
                            Icon = "x",
                            Duration = 2,
                        })
                    end
                end,
            })
        end

        fn68()

        ctx.Tabs.Settings:Button({
            Title = "Save Config",
            Callback = function()
                local v12 = fn41(str)
                local v13 = fn66(v12)
                local v14 = fn46(v13, v12)
                local v15, v16 = fn67(v13)

                if v15 then
                    v9 = v12
                    fn65(v12)
                    fn64()

                    ctx.WindUI:Notify({
                        Title = "Config Saved",
                        Content = v14 and v12 or v12 .. " (custom data could not be saved)",
                        Icon = v14 and "check" or "triangle-alert",
                        Duration = 2,
                    })
                else
                    ctx.WindUI:Notify({
                        Title = "Config Error",
                        Content = "Could not save config: " .. tostring(v16 or "unknown error"),
                        Icon = "x",
                        Duration = 3,
                    })
                end
            end,
        })

        ctx.Tabs.Settings:Button({
            Title = "Load Selected Config",
            Callback = function()
                if not v9 then
                    ctx.WindUI:Notify({
                        Title = "Config Error",
                        Content = "No config selected",
                        Icon = "x",
                        Duration = 2,
                    })
                    return
                end
                local v12 = fn41(v9)
                local v13 = fn66(v12)
                local result = nil
                local flag8 = false

                if v13 then
                    flag8, result = pcall(function()
                        return v13:Load()
                    end)
                end

                if flag8 and result ~= false then
                    fn49(v13)
                    fn47(v13)

                    task.defer(function()
                        fn49(v13)
                    end)

                    task.defer(function()
                        if Hub.SyncConfigColorValues then
                            Hub.SyncConfigColorValues()
                        end
                    end)

                    if nowUsingTheme then
                        pcall(function()
                            ctx.WindUI:SetTheme(nowUsingTheme)
                        end)
                    end

                    ctx.WindUI:Notify({ Title = "Config Loaded", Content = v12, Icon = "check", Duration = 2 })
                else
                    ctx.WindUI:Notify({
                        Title = "Config Error",
                        Content = "Could not load config",
                        Icon = "x",
                        Duration = 2,
                    })
                end
            end,
        })

        ctx.Tabs.Settings:Button({
            Title = "Delete Selected Config",
            Callback = function()
                if not v9 then
                    ctx.WindUI:Notify({
                        Title = "Config Error",
                        Content = "No config selected",
                        Icon = "x",
                        Duration = 2,
                    })
                    return
                end
                local v12 = fn41(v9)
                local v13 = fn66(v12)
                local flag8 = flag7 and fn41(str5) == v12
                local result = nil
                local flag9 = false

                if v13 then
                    flag9, result = pcall(function()
                        return v13:Delete()
                    end)
                end

                if flag9 and result == true then
                    v9 = nil
                    fn65(nil)

                    if flag8 then
                        flag7 = false
                        str5 = "default"
                    end

                    fn64()
                    ctx.WindUI:Notify({ Title = "Config Deleted", Content = v12, Icon = "trash-2", Duration = 2 })
                else
                    ctx.WindUI:Notify({
                        Title = "Config Error",
                        Content = "Could not delete config",
                        Icon = "x",
                        Duration = 2,
                    })
                end
            end,
        })

        ctx.Tabs.Settings:Button({
            Title = "Refresh Config List",
            Callback = function()
                fn65(v9)
                fn64()
            end,
        })

        Hub.ApplyAutoLoadConfig = function()
            if not flag7 then
                return false
            end
            local v12 = fn41(str5)

            if v12 == "None" or v12 == "Disabled" then
                flag7 = false
                str5 = "default"
                fn62()
                fn64()
                return false
            end

            local v13 = fn66(v12)
            local result = nil
            local flag8 = false

            if v13 then
                flag8, result = pcall(function()
                    return v13:Load()
                end)
            end

            budgetYield()
            if flag8 and result ~= false then
                fn49(v13)
                budgetYield()
                fn47(v13)
                budgetYield()

                task.defer(function()
                    fn49(v13)
                end)

                task.defer(function()
                    if Hub.SyncConfigColorValues then
                        Hub.SyncConfigColorValues()
                    end
                end)

                v9 = v12
                fn65(v12)
                budgetYield()

                if nowUsingTheme and ctx.WindUI.GetCurrentTheme and ctx.WindUI:GetCurrentTheme() ~= nowUsingTheme then
                    pcall(function()
                        ctx.WindUI:SetTheme(nowUsingTheme)
                    end)
                    budgetYield()
                end

                fn64()
                ctx.WindUI:Notify({ Title = "Config Auto Loaded", Content = v12, Icon = "check", Duration = 2 })
                return true
            end

            flag7 = false
            str5 = "default"
            fn62()
            fn64()
            ctx.WindUI:Notify({
                Title = "Config Error",
                Content = "Auto-load config not found: " .. v12,
                Icon = "x",
                Duration = 2,
            })
            return false
        end

        budgetYield()
        fn65(v9)
        budgetYield()
        fn64()
        useInitConfigCache = false
        initConfigsCache = nil
    end

    budgetYield()
    fn39()
    budgetYield()
end
