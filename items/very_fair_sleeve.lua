local orig_apply = CardSleeves.Sleeve.obj_table["sleeve_cry_very_fair_sleeve"].apply
CardSleeves.Sleeve.obj_table["sleeve_cry_very_fair_sleeve"].config.booster = -1
CardSleeves.Sleeve:take_ownership("sleeve_cry_very_fair_sleeve", {
    loc_vars = function(self)
        local key, vars
        if self.get_current_deck_key() == "b_cry_very_fair" then
            key = self.key .. "_alt"
            vars = {
                self.config.booster
            }
        else
            key = self.key
            vars = {
                self.config.hands,
                self.config.discards
            }
        end
        return { key = key, vars = vars }
    end,
    apply = function(self, sleeve)
        if self.get_current_deck_key() ~= "b_cry_very_fair" then
            return orig_apply(self, sleeve)
        else
            SMODS.change_booster_limit(self.config.booster)
        end
    end,
    attributes = { "hands", "discard", "voucher", "booster", "shop" },
    cry_credits = {
        code = { "pawPatoes" },
        idea = { "pawPatoes" },
    },
}, false)