return function(ctx)
    local Hub = ctx.Hub
    local ReplicatedStorage = ctx.ReplicatedStorage
    local budgetYield = ctx.budgetYield
    local canRequireAtGameIdentity = ctx.canRequireAtGameIdentity
    local safeRequire = ctx.safeRequire
    local waitForGameUIReady = ctx.waitForGameUIReady
    do
        local eventBox = {
            selectedBox = nil,
            selectedCurrency = nil,
            autoBuy = false,
            busy = false,
            generation = 0,
            boxes = {},
            shopData = nil,
            profileData = nil,
            boxDropdown = nil,
            currencyDropdown = nil,
        }

        Hub.EventBox = eventBox

        local function fn38()
            if not eventBox.shopData then
                local database = ReplicatedStorage:FindFirstChild("Database")
                database = database and database:FindFirstChild("Sync")

                if database then
                    local result = safeRequire(database)

                    if type(result) == "table" then
                        eventBox.shopData = result.NewShop
                    end
                end
            end

            return eventBox.shopData
        end

        local function fn39()
            if not eventBox.profileData then
                local modules = ReplicatedStorage:FindFirstChild("Modules")
                modules = modules and modules:FindFirstChild("ProfileData")

                if modules then
                    local profileData = safeRequire(modules)

                    if type(profileData) == "table" then
                        eventBox.profileData = profileData
                    end
                end
            end

            return eventBox.profileData
        end

        local function fn40(arg)
            local v9 = pairs
            local tbl7 = arg or {}

            for k in v9(tbl7) do
                if k ~= "Coins" and k ~= "Gems" and k ~= "Key" and k ~= "Robux" then
                    return true
                end
            end

            return false
        end

        local function fn41()
            local tbl7 = fn38()
            local tbl8 = {}
            eventBox.boxes = {}
            local v9 = pairs
            tbl7 = type(tbl7) == "table" and tbl7 or {}

            for k, v10 in v9(tbl7) do
                if
                    type(v10) == "table"
                    and v10.Type == "MysteryBox"
                    and v10.Hidden ~= true
                    and type(v10.Price) == "table"
                then
                    eventBox.boxes[k] = v10
                    table.insert(tbl8, k)
                end
            end

            table.sort(tbl8, function(arg, arg2)
                local v10 = fn40(eventBox.boxes[arg].Price)
                if v10 ~= fn40(eventBox.boxes[arg2].Price) then
                    return v10
                end
                return string.lower(arg) < string.lower(arg2)
            end)

            return tbl8
        end

        local function fn42(arg)
            local price = eventBox.boxes[arg]
            local tbl7 = {}
            local v9 = pairs
            price = price and price.Price or {}

            for k in v9(price) do
                if k ~= "Robux" then
                    table.insert(tbl7, k)
                end
            end

            table.sort(tbl7, function(arg2, arg3)
                local flag7 = arg2 ~= "Coins" and arg2 ~= "Gems" and arg2 ~= "Key"
                if flag7 ~= (arg3 ~= "Coins" and arg3 ~= "Gems" and arg3 ~= "Key") then
                    return flag7
                end
                local tbl8 = { Coins = 1, Gems = 2, Key = 3 }
                return (tbl8[arg2] or 10) < (tbl8[arg3] or 10)
            end)

            return tbl7
        end

        local function fn43(arg)
            local v9 = fn39()
            local owned = v9 and v9.Materials and v9.Materials.Owned
            local owned2 = v9 and v9.Weapons and v9.Weapons.Owned
            local num = tonumber(owned and owned[arg])
            local num2

            if num then
                num2 = num
            else
                num2 = tonumber(owned2 and owned2[arg])
            end

            return num2 or 0
        end

        local function setDropdownOptions(dropdown, values, chosen)
            if not dropdown then
                return
            end
            local updated = false
            if dropdown.SetValues then
                updated = pcall(function()
                    dropdown:SetValues(values)
                end)
            end
            if not updated and dropdown.Refresh then
                pcall(function()
                    dropdown:Refresh(values)
                end)
            end
            if chosen ~= nil then
                pcall(function()
                    dropdown:Select(chosen)
                end)
            end
        end

        local function fn44(arg, arg2)
            local tbl7 = fn42(arg)

            if #tbl7 == 0 then
                tbl7 = { "Unavailable" }
            end

            local v9 = table.find(tbl7, arg2) and arg2 or tbl7[1]
            eventBox.selectedCurrency = v9 ~= "Unavailable" and v9 or nil
            setDropdownOptions(eventBox.currencyDropdown, tbl7, v9)
        end

        local function fn45(arg)
            if eventBox.busy then
                return false
            end
            local selectedBox = eventBox.selectedBox
            local selectedCurrency = eventBox.selectedCurrency
            local v9 = selectedBox and eventBox.boxes[selectedBox]
            local price = v9 and v9.Price and v9.Price[selectedCurrency]

            if not selectedBox or not selectedCurrency or type(price) ~= "number" then
                if not arg then
                    ctx.WindUI:Notify({
                        Title = "Box Purchase",
                        Content = "Select a valid box and currency",
                        Icon = "x",
                        Duration = 2.5,
                    })
                end

                return false
            end

            local v10 = fn43(selectedCurrency)

            if v10 < price then
                if not arg then
                    ctx.WindUI:Notify({
                        Title = "Box Purchase",
                        Content = string.format("Not enough %s (%d/%d)", selectedCurrency, v10, price),
                        Icon = "x",
                        Duration = 2.5,
                    })
                end

                return false
            end

            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            remotes = remotes and remotes:FindFirstChild("Shop")
            local openCrate = remotes and remotes:FindFirstChild("OpenCrate")

            if not openCrate or not openCrate:IsA("RemoteFunction") then
                if not arg then
                    ctx.WindUI:Notify({
                        Title = "Box Purchase",
                        Content = "OpenCrate remote is unavailable",
                        Icon = "x",
                        Duration = 2.5,
                    })
                end

                return false
            end

            eventBox.busy = true

            local ok, result = pcall(function()
                return openCrate:InvokeServer(selectedBox, "MysteryBox", selectedCurrency)
            end)

            ok = ok and result ~= nil and result ~= false
            local flag7 = false

            if ok then
                local boxController = remotes:FindFirstChild("BoxController")

                if boxController and boxController:IsA("BindableEvent") then
                    flag7 = pcall(function()
                        boxController:Fire({ { MysteryBoxId = selectedBox, RewardedItemId = result } })
                    end)
                end
            end

            if flag7 then
                task.delay(4.6, function()
                    eventBox.busy = false
                end)
            else
                eventBox.busy = false
            end

            if not arg and (not ok or not flag7) then
                ctx.WindUI:Notify({
                    Title = ok and "Box Opened" or "Box Purchase Failed",
                    Content = ok and "Received: " .. tostring(result) or "The server rejected the purchase",
                    Icon = ok and "gift" or "x",
                    Duration = 3,
                })
            end

            return ok
        end

        local tbl7 = { "Unavailable" }
        eventBox.selectedBox = nil
        local selectedBox = { "Unavailable" }
        eventBox.selectedCurrency = nil
        budgetYield()

        ctx.Tabs.Farm:Section({ Title = "Event Boxes", TextXAlignment = "Center", TextSize = 17, Opened = true })

        eventBox.boxDropdown = ctx.Tabs.Farm:Dropdown({
            Title = "Box",
            Flag = "Farm_EventBox",
            Values = tbl7,
            Value = tbl7[1],
            Callback = function(selectedBox2)
                if selectedBox2 == "Unavailable" or not eventBox.boxes[selectedBox2] then
                    return
                end
                eventBox.selectedBox = selectedBox2
                fn44(selectedBox2, eventBox.selectedCurrency)
            end,
        })

        eventBox.currencyDropdown = ctx.Tabs.Farm:Dropdown({
            Title = "Box Currency",
            Flag = "Farm_EventBoxCurrency",
            Values = selectedBox,
            Value = selectedBox[1],
            Callback = function(selectedCurrency)
                if selectedCurrency ~= "Unavailable" then
                    eventBox.selectedCurrency = selectedCurrency
                end
            end,
        })

        task.spawn(function()
            if not canRequireAtGameIdentity() then
                return
            end
            waitForGameUIReady(6)
            if not ctx.foxnameMM2Runtime.alive or ctx.isTerminated then
                return
            end
            local boxes = fn41()
            if #boxes == 0 then
                return
            end
            local chosenBox = (eventBox.selectedBox and eventBox.boxes[eventBox.selectedBox]) and eventBox.selectedBox
                or boxes[1]
            eventBox.selectedBox = chosenBox
            setDropdownOptions(eventBox.boxDropdown, boxes, chosenBox)
            fn44(chosenBox, eventBox.selectedCurrency)
        end)

        ctx.Tabs.Farm:Button({
            Title = "Buy Box",
            Callback = function()
                task.spawn(fn45, false)
            end,
        })

        eventBox.autoBuyControl = ctx.Tabs.Farm:Toggle({
            Title = "Auto Buy Boxes",
            Flag = "Farm_AutoBuyBoxes",
            Default = false,
            Callback = function(arg)
                eventBox.autoBuy = arg and true or false
                eventBox.generation = eventBox.generation + 1
                if not eventBox.autoBuy then
                    return
                end
                local generation = eventBox.generation

                task.spawn(function()
                    while
                        ctx.foxnameMM2Runtime.alive
                        and not ctx.isTerminated
                        and eventBox.autoBuy
                        and eventBox.generation == generation
                    do
                        task.wait(fn45(true) and 4.75 or 1.75)
                    end
                end)
            end,
        })

        Hub.CleanupEventBox = function()
            eventBox.autoBuy = false
            eventBox.generation = eventBox.generation + 1
            eventBox.busy = false
        end
    end
end
