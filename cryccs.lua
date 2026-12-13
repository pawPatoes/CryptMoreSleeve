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
    if Cryptid.safe_get(G, "GAME", "selected_sleeve") == "sleeve_cry_antimatter_sleeve"
        and Cryptid.safe_get(G, "GAME", "selected_back", "effect", "center", "key") == "b_cry_antimatter" then
        if sleeve == "sleeve_cry_antimatter_sleeve"
            or not G.GAME.cry_css_antimatter_sleeves
            or G.GAME.cry_css_antimatter_sleeves[sleeve] == true then
            return true -- force it to return true, LIE TO MY OWN FUNCTION >:)
        end
    end
    return Cryptid.safe_get(G, "GAME", "selected_sleeve") == sleeve
        and Cryptid.safe_get(G, "GAME", "selected_back", "effect", "center", "key") == back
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

local orig_create_mod_badges = SMODS.create_mod_badges
function SMODS.create_mod_badges(obj, badges)
    orig_create_mod_badges(obj, badges) -- man i love copying and changing 2 words :333333333333333333
    if not SMODS.config.no_mod_badges and obj and obj.cry_credits and obj.set == "Sleeve" then
        if obj.cry_credits.art or obj.cry_credits.code or obj.cry_credits.idea then
            local function calc_scale_fac(text)
                local size = 0.9
                local font = G.LANG.font
                local max_text_width = 2 - 2 * 0.05 - 4 * 0.03 * size - 2 * 0.03
                local calced_text_width = 0
                for _, c in utf8.chars(text) do
                    local tx = font.FONT:getWidth(c) * (0.33 * size) * G.TILESCALE * font.FONTSCALE
                        + 2.7 * 1 * G.TILESCALE * font.FONTSCALE
                    calced_text_width = calced_text_width + tx / (G.TILESIZE * G.TILESCALE)
                end
                return calced_text_width > max_text_width and max_text_width / calced_text_width or 1
            end

            local min_scale_fac = 1
            local strings = { "CryXCardSleeves" }
            for _, v in ipairs({ "idea", "art", "code" }) do
                if obj.cry_credits[v] then
                    for i = 1, #obj.cry_credits[v] do
                        local loc = localize({ type = "variable", key = "cry_" .. v, vars = { obj.cry_credits[v][i] } })
                        strings[#strings + 1] = type(loc) == "table" and loc[1] or loc
                    end
                end
            end
            for i = 1, #strings do
                min_scale_fac = math.min(min_scale_fac, calc_scale_fac(strings[i]))
            end
            local ct = {}
            for i = 1, #strings do
                ct[i] = { string = strings[i] }
            end
            local mod_badge_colour = SMODS.Mods.CryXCardSleeves.badge_colour
            local cry_badge = {
                n = G.UIT.R,
                config = { align = "cm" },
                nodes = {
                    {
                        n = G.UIT.R,
                        config = {
                            align = "cm",
                            colour = mod_badge_colour,
                            r = 0.1,
                            minw = 2 / min_scale_fac,
                            minh = 0.36,
                            emboss = 0.05,
                            padding = 0.03 * 0.9,
                        },
                        nodes = {
                            { n = G.UIT.B, config = { h = 0.1, w = 0.03 } },
                            {
                                n = G.UIT.O,
                                config = {
                                    object = DynaText({
                                        string = ct,
                                        colours = { obj.cry_credits.text_colour or G.C.WHITE },
                                        silent = true,
                                        float = true,
                                        shadow = true,
                                        offset_y = -0.03,
                                        spacing = 1,
                                        scale = 0.33 * 0.9,
                                    }),
                                },
                            },
                            { n = G.UIT.B, config = { h = 0.1, w = 0.03 } },
                        },
                    },
                },
            }
            local replaced = false
            for i = 1, #badges do
                local dt = badges[i].nodes and badges[i].nodes[1] and badges[i].nodes[1].nodes
                    and badges[i].nodes[1].nodes[2] and badges[i].nodes[1].nodes[2].config
                    and badges[i].nodes[1].nodes[2].config.object
                local text = dt and dt.strings and dt.strings[1] and dt.strings[1].string
                if badges[i].nodes[1].config.colour == mod_badge_colour
                    or text == "Cryptid X CardSleeves"
                    or text == "CryXCardSleeves"
                then
                    if dt then dt:remove() end
                    badges[i] = cry_badge
                    replaced = true
                    break
                end
            end
            if not replaced then
                table.insert(badges, 1, cry_badge)
            end
        end
    end
end