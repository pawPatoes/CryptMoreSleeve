local orig = CardSleeves.Sleeve.obj_table["sleeve_cry_beta_sleeve"]
local orig_apply = orig.apply
CardSleeves.Sleeve:take_ownership("sleeve_cry_beta_sleeve", {
    loc_vars = function(self)
        local key, vars
        if self.get_current_deck_key() == "b_cry_beta" then
            key = self.key .. "_alt"
            vars = {}
        else
            key = self.key
            vars = {}
        end
        return { key = key, vars = vars }
    end,
    apply = function(self)
        if self.get_current_deck_key() ~= "b_cry_beta" then
            return orig_apply(self)
        else
            G.GAME.modifiers.cry_upgrade_shop = true
        end
    end,
    attributes = { "joker_slot", "consumable_slot", "boss_blind" },
    cry_credits = {
        code = { "Ai Assisted" },
        idea = { "pawPatoes" },
    },
}, false)
-- put the cost on G.GAME cuz why not :D
local function get_upgrade_cost()
    G.GAME.cry_css_upgrade_cost = G.GAME.cry_css_upgrade_cost or 5
    return G.GAME.cry_css_upgrade_cost
end

-- make it blue and also make it be gray if u cant afford (poor)
G.FUNCS.can_upgrade_shop_rarity = function(e)
    local cost = get_upgrade_cost()
    if (G.GAME.dollars - G.GAME.bankrupt_at) < cost then
        e.config.colour = G.C.UI.BACKGROUND_INACTIVE
        e.config.button = nil
    else
        e.config.colour = G.C.BLUE
        e.config.button = "upgrade_shop_rarity"
    end
end
-- What happens when u click it
G.FUNCS.upgrade_shop_rarity = function(e)
    local cost = get_upgrade_cost()
    if (G.GAME.dollars - G.GAME.bankrupt_at) < cost then return end -- POOR
    ease_dollars(-cost)
    G.GAME.cry_css_upgrade_cost = cost + 5
    G.GAME.uncommon_mod = (G.GAME.uncommon_mod or 1) + 0.2
    G.GAME.rare_mod = (G.GAME.rare_mod or 1) + 0.1
    G.GAME.cry_css_upgrade_count = (G.GAME.cry_css_upgrade_count or 0) + 1
    local count = G.GAME.cry_css_upgrade_count
    play_sound('gong', 0.94 + ((count - 1) % 15) * 0.08, 0.3)
    play_sound('gong', (0.94 * 1.5) + ((count - 1) % 15) * 0.08, 0.2)
    play_sound('tarot1', 1.5)
    attention_text({
        scale = 1.4 + (count -1) % 3,
        text = localize("k_upgrade_ex"),
        hold = 2,
        align = 'cm',
        offset = {
            x = -0.2,
            y = -2.7
        },
        major = G.play
    })
end

local function find_button_col(node)
    if type(node) ~= "table" or not node.nodes then return nil end
    for _, child in ipairs(node.nodes) do
        if child.config and child.config.id == "next_round_button" then
            return node
        end
        local found = find_button_col(child)
        if found then return found end
    end
end

-- add the button under reroll
local orig_shop_uidef = G.UIDEF.shop
function G.UIDEF.shop()
    local t = orig_shop_uidef()
    if not Cryptid.safe_get(G, "GAME", "modifiers", "cry_upgrade_shop") then
        return t
    end
    get_upgrade_cost()

    -- Left button column
    local button_col = find_button_col(t)
    if not button_col then return t end
    -- Shrink next round and reroll
    button_col.nodes[1].config.minh = 1.05
    button_col.nodes[2].config.minh = 1.05

    button_col.nodes[#button_col.nodes + 1] = {
        n = G.UIT.R,
        config = {
            align = "cm",
            minw = 2.8,
            minh = 1.05,
            r = 0.15,
            colour = G.C.BLUE,
            button = "upgrade_shop_rarity",
            func = "can_upgrade_shop_rarity",
            hover = true,
            shadow = true,
        },
        nodes = {
            {
                n = G.UIT.R,
                config = { align = "cm", padding = 0.05 },
                nodes = {
                    {
                        n = G.UIT.R,
                        config = { align = "cm", maxw = 1.6 },
                        nodes = {
                            { n = G.UIT.T, config = { text = "Upgrade", scale = 0.38, colour = G.C.WHITE, shadow = true } },
                        },
                    },
                    {
                        n = G.UIT.R,
                        config = { align = "cm", maxw = 1.3, minw = 1 },
                        nodes = {
                            { n = G.UIT.T, config = { text = localize("$"), scale = 0.6, colour = G.C.WHITE, shadow = true } },
                            { n = G.UIT.T, config = { ref_table = G.GAME, ref_value = "cry_css_upgrade_cost", scale = 0.65, colour = G.C.WHITE, shadow = true } },
                        },
                    },
                },
            },
        },
    }
    return t
end