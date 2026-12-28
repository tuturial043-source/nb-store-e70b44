local E = ...
local Rick = E.Rick
local LocalPlayer = E.LocalPlayer
local isKiller = E.isKiller

return function()
    local BOOST = 1000
    local G = (getgenv and getgenv()) or _G
    if G.RICK_LUNGE_GUI then
        pcall(G.RICK_LUNGE_GUI.Destroy, G.RICK_LUNGE_GUI)
    end

    local owner, original, applied = nil, nil, false
    local conn, watch

    local function wanted()
        return not Rick._Unloaded and Rick.Settings["Infinite Lunge_Infinite Lunge"] == true
            and isKiller(LocalPlayer)
    end

    local function boost(char)
        local current = char:GetAttribute("lungeboost")
        if current ~= BOOST then
            original = current
            applied = true
            char:SetAttribute("lungeboost", BOOST)
        end
    end

    conn = game:GetService("RunService").Heartbeat:Connect(function()
        local char = LocalPlayer.Character
        if char ~= owner then
            owner, original, applied = char, nil, false
            if watch then watch:Disconnect() watch = nil end
            if char then
                -- kalau game menimpa nilainya di tengah lunge, pasang lagi saat itu juga
                watch = char:GetAttributeChangedSignal("lungeboost"):Connect(function()
                    if wanted() then boost(char) end
                end)
            end
        end
        if char then
            if wanted() then
                boost(char)
            elseif applied then
                applied = false
                char:SetAttribute("lungeboost", original)
            end
        end
        if Rick._Unloaded then
            conn:Disconnect()
            if watch then watch:Disconnect() watch = nil end
        end
    end)
    table.insert(Rick.Connections, conn)
end