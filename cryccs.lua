SMODS.Atlas({
    key = "modicon",
    path = "cry_icon.png",
    px = 34,
    py = 34,
})
local mod_path = SMODS.current_mod.path
if not CryptidXCardsleeves then -- if it works it works
    CryptidXCardsleeves = {}
end
CryptidXCardsleeves.is_alt_sleeve = function(sleeve, back)
    return Cryptid.safe_get(G, "GAME", "selected_sleeve") == sleeve and Cryptid.safe_get(G, "GAME", "selected_back", "effect", "center", "key") == back
end
-- u find ts in all my mods
local function load_items(dir)
    local full_dir = mod_path .. dir
    local dir_info = NFS.getInfo(full_dir)
    if not dir_info or dir_info.type ~= "directory" then
        return
    end

    local files = NFS.getDirectoryItems(full_dir)
    table.sort(files)
    for _, file in ipairs(files) do
        local rel_path = dir .. "/" .. file
        local info = NFS.getInfo(mod_path .. rel_path)
        if info and info.type == "directory" then
            load_items(rel_path)
        elseif string.match(file, "%.lua$") then
            local f, err = SMODS.load_file(rel_path)
            if err then
                error(err)
            elseif f then
                f()
            end
        end
    end
end

load_items("items")