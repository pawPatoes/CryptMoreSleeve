local funny_numbers_i_shouldnt_mess_with = {
    { tbl = function() return G.GAME end,                 key = "dollars",          min = 0, max = 20, round = true },
    { tbl = function() return G.GAME end,                 key = "interest_cap",     min = 5, max = 50, round = true },
    { tbl = function() return G.GAME end,                 key = "interest_amount",  min = 1, max = 3,  round = true },
    { tbl = function() return G.GAME end,                 key = "base_reroll_cost", min = 3, max = 8,  round = true },
    { tbl = function() return G.GAME end,                 key = "joker_rate",       min = 0 },
    { tbl = function() return G.GAME end,                 key = "tarot_rate",       min = 0 },
    { tbl = function() return G.GAME end,                 key = "planet_rate",      min = 0 },
    { tbl = function() return G.GAME end,                 key = "spectral_rate",    min = 0 },
    { tbl = function() return G.GAME.starting_params end, key = "hands",            min = 3, max = 8,  round = true },
    { tbl = function() return G.GAME.starting_params end, key = "discards",         min = 3, max = 8,  round = true },
    { tbl = function() return G.GAME.starting_params end, key = "hand_size",        min = 5, max = 10, round = true },
    { tbl = function() return G.GAME.starting_params end, key = "joker_slots",      min = 1, max = 10, round = true },
    { tbl = function() return G.GAME.starting_params end, key = "consumable_slots", min = 1, max = 15, round = true },
    { tbl = function() return G.GAME.shop end,            key = "joker_max",        min = 2, max = 5,  round = true },
} -- tbl = to be loaded and not table :D
local orig = CardSleeves.Sleeve.obj_table["sleeve_cry_misprint_sleeve"]
local orig_apply = orig.apply
CardSleeves.Sleeve:take_ownership("sleeve_cry_misprint_sleeve", {
    loc_vars = function(self)
        local key, vars
        if self.get_current_deck_key() == "b_cry_misprint" then
            key = self.key .. "_alt"
            vars = {
                Cryptid.safe_get(Cryptid_config, "family_mode") == false and "shit" or "stuff"
            }
        else
            key = self.key
            vars = {}
        end
        return { key = key, vars = vars }
    end,
    apply = function(self)
        if self.get_current_deck_key() ~= "b_cry_misprint" then
            return orig_apply(self)
        else
            for _, v in ipairs(funny_numbers_i_shouldnt_mess_with) do
                local t = v.tbl()
                local val = Cryptid.misprintize_val(t[v.key], { min = 0.5, max = 2 })
                if v.round then val = math.floor(val + 0.5) end
                if v.max then val = math.min(v.max, val) end
                t[v.key] = math.max(v.min, val)
            end
        end
    end,
    attributes = { "value_manip" },
    cry_credits = {
        code = { "pawPatoes" },
        idea = { "pawPatoes" },
    },
}, false)