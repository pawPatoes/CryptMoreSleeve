local orig = CardSleeves.Sleeve.obj_table["sleeve_cry_equilibrium_sleeve"]
local orig_apply = CardSleeves.Sleeve.obj_table["sleeve_cry_equilibrium_sleeve"].apply
orig.config.extra = { num = 1, denom = 3 }
CardSleeves.Sleeve:take_ownership("sleeve_cry_equilibrium_sleeve", {
    loc_vars = function(self)
        local key, vars
        if self.get_current_deck_key() == "b_cry_equilibrium" then
            key = self.key .. "_alt"
            vars = {
                self.config.extra.num,
                self.config.extra.denom,
            }
        else
            key = self.key
            vars = {}
        end
        return { key = key, vars = vars }
    end,
    apply = function(self)
        if self.get_current_deck_key() ~= "b_cry_equilibrium" then
            return orig_apply(self)
        end
        G.GAME.modifiers.cry_fix_prob = true
        G.GAME.banned_keys["j_oops"] = true
    end,
    attributes = { "shop", "voucher", "mod_chance" },
    calculate = function(self, sleeve, context)
        if self.get_current_deck_key() ~= "b_cry_equilibrium" then return end
        if context.fix_probability then
            return {
                numerator = sleeve.config.extra.num or 1,
                denominator = sleeve.config.extra.denom or 3,
            }
        end
    end,
    cry_credits = {
        code = { "pawPatoes" },
        idea = { "pawPatoes" },
    },
}, false)
local orig_get_prob_vars = SMODS.get_probability_vars
function SMODS.get_probability_vars(...)
    if Cryptid.safe_get(G, "GAME", "modifiers", "cry_fix_prob") then
        return 1, 3
    end
    return orig_get_prob_vars(...)
end