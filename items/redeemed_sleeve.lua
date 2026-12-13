local orig = CardSleeves.Sleeve.obj_table["sleeve_cry_redeemed_sleeve"]
local orig_apply = orig.apply
CardSleeves.Sleeve:take_ownership("sleeve_cry_redeemed_sleeve", {
    loc_vars = function(self)
        local key, vars
        if self.get_current_deck_key() == "b_cry_redeemed" then
            key = self.key .. "_alt"
            vars = {}
        else
            key = self.key
            vars = {}
        end
        return { key = key, vars = vars }
    end,
    apply = function(self)
        if self.get_current_deck_key() ~= "b_cry_redeemed" then
            return orig_apply(self)
        else
            G.GAME.modifiers.cry_voucher_restock_round = true
        end
    end,
    attributes = { "voucher" },
    cry_credits = {
        code = { "pawPatoes" },
        idea = { "pawPatoes" },
    },
}, false)
