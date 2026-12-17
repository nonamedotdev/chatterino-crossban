-- Auto-detection needs a Chatterino Nightly build.
-- Commands: /cross <user>, /show, /add <channel>, /remove <channel>, /setinfochannel <channel>
c2.log(c2.LogLevel.Warning, "Crossban script active")

local account = c2.current_account()
if not account:is_valid() or account:is_anon() then
    c2.log(c2.LogLevel.Warning, "No account linked to Chatterino. Add one and reload the plugin.")
    return
end

local SCAN_MS = 10000
local info = c2.Channel.by_name("/whispers")

local function say(text)
    if not info:is_valid() then
        info = c2.Channel.by_name("/whispers")
    end
    info:add_system_message(text)
end

-- channel lists are sets (name -> true), so there are no duplicates
local function load_set(path)
    local set = {}
    local file = io.open(path, "r")
    if file then
        for line in file:lines() do
            local name = line:match("^%s*(%S+)%s*$")
            if name then set[name:lower()] = true end
        end
        file:close()
    end
    return set
end

local function sorted(set)
    local names = {}
    for name in pairs(set) do names[#names + 1] = name end
    table.sort(names)
    return names
end

local function save_set(path, set)
    local file = assert(io.open(path, "w"))
    for _, name in ipairs(sorted(set)) do file:write(name, "\n") end
    file:close()
end

local channels = load_set("channels.txt")
local excluded = load_set("excluded.txt") -- /remove'd, never auto-added again

local function add(name)
    if channels[name] then return false end
    channels[name] = true
    save_set("channels.txt", channels)
    return true
end

local function can_ban(channel)
    return channel:is_mod() or channel:is_broadcaster()
end

local function is_twitch(channel)
    return channel ~= nil and channel:is_valid()
        and channel:get_type() == c2.ChannelType.Twitch
end

-- only nightly
local function scan()
    if not c2.windows then return end
    for _, window in ipairs(c2.windows:all()) do
        local notebook = window.notebook
        for i = 0, notebook.page_count - 1 do
            local page = notebook:page_at(i)
            for _, split in ipairs(page and page:splits() or {}) do
                local channel = split.channel
                if is_twitch(channel) and can_ban(channel) then
                    local name = channel:get_name():lower()
                    if not excluded[name] and add(name) then
                        say("Crossban: added " .. name)
                    end
                end
            end
        end
    end
end

local function auto_scan()
    local ok, err = pcall(scan)
    if not ok then c2.log(c2.LogLevel.Warning, "Channel scan failed:", err) end
    c2.later(auto_scan, SCAN_MS)
end

local function argument(ctx)
    local word = ctx.words[2]
    return word and word:gsub("^[@#]", ""):lower()
end

c2.register_command("/cross", function(ctx)
    local person = argument(ctx)
    if not person or not person:match("^[%w_]+$") then
        say("Usage: /cross <user>")
        return
    end
    scan()
    for _, name in ipairs(sorted(channels)) do
        local channel = c2.Channel.by_name(name)
        if not channel then
            say(name .. ": not open, skipped")
        elseif not can_ban(channel) then
            say(name .. ": no mod privilages, skipped")
        else
            channel:send_message("/ban " .. person, true)
            say("Sent ban for " .. person .. " in " .. name)
        end
    end
end)

c2.register_command("/add", function(ctx)
    local name = argument(ctx)
    if not name then
        say("Usage: /add <channel>")
        return
    end
    local channel = c2.Channel.by_name(name)
    if not is_twitch(channel) then
        say("Channel " .. name .. " could not be found. Add it to your channels first.")
    elseif not can_ban(channel) then
        say("You are not a moderator in " .. name .. ".")
    else
        excluded[name] = nil
        save_set("excluded.txt", excluded)
        say(add(name) and ("Channel " .. name .. " added.") or ("Channel " .. name .. " already exists."))
    end
end)

c2.register_command("/remove", function(ctx)
    local name = argument(ctx)
    if not name then
        say("Usage: /remove <channel>")
        return
    end
    channels[name] = nil
    excluded[name] = true
    save_set("channels.txt", channels)
    save_set("excluded.txt", excluded)
    say("Channel " .. name .. " removed.")
end)

c2.register_command("/show", function()
    scan()
    say("=================")
    say("Added channels:")
    for _, name in ipairs(sorted(channels)) do say(name) end
    say("=================")
end)

c2.register_command("/setinfochannel", function(ctx)
    local channel = ctx.words[2] and c2.Channel.by_name(ctx.words[2])
    if channel then
        info = channel
    else
        say("Usage: /setinfochannel <channel> (Default: /whispers")
    end
end)

if not excluded[account:login()] then add(account:login()) end

-- Check nightly build
if c2.windows then
    c2.later(auto_scan, 3000)
else
    say("This Chatterino version cant automatically list open channels. Use /add <channel>. \n Install Chatterino Nightly for auto-detecting channels.")
end
