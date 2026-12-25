return function(ctx)
    local HttpService = ctx.HttpService
    local Hub = ctx.Hub
    local genv = ctx.genv
    local localPlayer = ctx.localPlayer
    do
        local function fn12()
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

        local function fn13()
            local str = tostring(genv.FOXNAME_COIN_FARM_WEBHOOK or "")

            if str == "" and type(isfile) == "function" and type(readfile) == "function" then
                local ok, result = pcall(isfile, "Foxname_MM2/coin_farm_webhook.txt")

                if ok and result then
                    local ok2, result2 = pcall(readfile, "Foxname_MM2/coin_farm_webhook.txt")

                    if ok2 then
                        str = tostring(result2 or "")
                    end
                end
            end

            local match = str:match("^%s*(.-)%s*$") or ""
            Hub.CoinFarm.webhookUrl = match
            Hub.CoinFarm.webhookDraft = match
        end

        Hub.CoinFarm.SaveWebhook = function(arg)
            local match = tostring(arg or ""):match("^%s*(.-)%s*$") or ""
            local match2 = match:match("^https://discord%.com/api/webhooks/")
                or match:match("^https://discordapp%.com/api/webhooks/")
                or match:match("^https://ptb%.discord%.com/api/webhooks/")
                or match:match("^https://canary%.discord%.com/api/webhooks/")
            if match ~= "" and not match2 then
                return false, "Enter a valid Discord webhook URL."
            end

            if type(isfolder) ~= "function" or type(makefolder) ~= "function" or type(writefile) ~= "function" then
                return false, "This executor does not support file storage."
            end

            if
                not pcall(function()
                    if not isfolder("Foxname_MM2") then
                        makefolder("Foxname_MM2")
                    end

                    writefile("Foxname_MM2/coin_farm_webhook.txt", match)
                end)
            then
                return false, "Webhook could not be saved."
            end

            Hub.CoinFarm.webhookUrl = match
            Hub.CoinFarm.webhookDraft = match
            genv.FOXNAME_COIN_FARM_WEBHOOK = match
            return true, match == "" and "Webhook cleared." or "Webhook saved."
        end

        local function fn14(arg)
            local n2 = math.max(0, math.floor(tonumber(arg) or 0))
            return string.format("%02d:%02d:%02d", math.floor(n2 / 3600), math.floor(n2 / 60) % 60, n2 % 60)
        end

        Hub.CoinFarm.SendWebhook = function(arg, arg2)
            local str = tostring(Hub.CoinFarm.webhookUrl or "")
            local v8 = fn12()
            if str == "" or type(v8) ~= "function" then
                return false
            end
            local flag7 = Hub.CoinFarm.sessionStartedAt > 0

            if flag7 then
                local sessionStartedAt = Hub.CoinFarm.sessionStartedAt
                flag7 = math.max(0, os.clock() - sessionStartedAt)
            end

            local n2 = flag7 or 0
            local n3 = n2 / 60
            local n4 = math.max(0, math.floor(tonumber(Hub.CoinFarm.totalCollected) or 0))
            local n5 = math.max(0, math.floor(tonumber(Hub.CoinFarm.totalEarnedXP) or 0))
            local str2 = string.format(
                "https://www.roblox.com/headshot-thumbnail/image?userId=%d&width=420&height=420&format=png",
                tonumber(localPlayer.UserId) or 0
            )

            local tbl7 = {
                Started = 5763719,
                Stopped = 15158332,
                ["15 Minute Update"] = 3447003,
                ["Bag Full"] = 16753920,
                ["Server Hop"] = 10181046,
            }

            local tbl8 = {}
            local tbl9 = { name = "Username", value = "`" .. tostring(localPlayer.Name) .. "`", inline = true }
            local tbl10 =
                { name = "Display Name", value = "`" .. tostring(localPlayer.DisplayName) .. "`", inline = true }
            local tbl11 = { name = "UserId", value = "`" .. tostring(localPlayer.UserId) .. "`", inline = true }
            local tbl12 = { name = "Report Type", value = "`" .. tostring(arg) .. "`", inline = true }
            local tbl13 = { name = "Farm Duration", value = "`" .. fn14(n2) .. "`", inline = true }

            local tbl14 = {
                name = "Server Hops",
                value = "`" .. tostring(Hub.CoinFarm.serverHopCount or 0) .. "`",
                inline = true,
            }

            local tbl15 = { name = "Collected Coins", value = "`" .. tostring(n4) .. "`", inline = true }
            local tbl16 = { name = "Earned XP", value = "`" .. tostring(n5) .. "`", inline = true }

            local tbl17 = {
                name = "Coins / Minute",
                value = "`" .. string.format("%.2f", n3 > 0 and n4 / n3 or 0) .. "`",
                inline = true,
            }

            local tbl18 = {
                name = "XP / Minute",
                value = "`" .. string.format("%.2f", n3 > 0 and n5 / n3 or 0) .. "`",
                inline = true,
            }

            local tbl19 = { name = "Mode", value = "`" .. tostring(Hub.CoinFarm.mode) .. "`", inline = true }
            local tbl20 = { name = "Position", value = "`" .. tostring(Hub.CoinFarm.position) .. "`", inline = true }
            tbl8[1] = tbl9
            tbl8[2] = tbl10
            tbl8[3] = tbl11
            tbl8[4] = tbl12
            tbl8[5] = tbl13
            tbl8[6] = tbl14
            tbl8[7] = tbl15
            tbl8[8] = tbl16
            tbl8[9] = tbl17
            tbl8[10] = tbl18
            tbl8[11] = tbl19
            tbl8[12] = tbl20
            tbl8[13] = { name = "Speed", value = "`30`", inline = true }

            if arg == "Server Hop" then
                table.insert(
                    tbl8,
                    { name = "Server Hop Reason", value = "`" .. tostring(arg2 or "Unknown") .. "`", inline = true }
                )
            end

            table.insert(tbl8, {
                name = "Date / Time",
                value = "`" .. tostring(os.date("%Y-%m-%d %H:%M:%S %Z")) .. "`",
                inline = false,
            })

            local tbl21 = {}

            tbl21.embeds = {
                {
                    title = "Coin Farm - " .. tostring(arg),
                    color = tbl7[arg] or 9807270,
                    thumbnail = { url = str2 },
                    fields = tbl8,
                },
            }

            task.spawn(function()
                pcall(v8, {
                    Url = str,
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/json" },
                    Body = HttpService:JSONEncode(tbl21),
                })
            end)

            return true
        end

        Hub.CoinFarm.ReportBagFull = function()
            if Hub.CoinFarm.bagWebhookSent then
                return
            end
            Hub.CoinFarm.bagWebhookSent = true
            Hub.CoinFarm.SendWebhook("Bag Full")
        end

        Hub.CoinFarm.ReportServerHop = function(arg)
            Hub.CoinFarm.serverHopCount = math.max(0, math.floor(tonumber(Hub.CoinFarm.serverHopCount) or 0)) + 1
            Hub.CoinFarm.SendWebhook("Server Hop", arg)
        end

        fn13()
    end
end
