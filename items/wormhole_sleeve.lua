local orig = CardSleeves.Sleeve.obj_table["sleeve_cry_wormhole_sleeve"]
local orig_apply = orig.apply

CardSleeves.Sleeve:take_ownership("sleeve_cry_wormhole_sleeve", {
    loc_vars = function(self)
        local key, vars
        if self.get_current_deck_key() == "b_cry_wormhole" then
            key = self.key .. "_alt"
            vars = {}
        else
            key = self.key
            vars = {}
        end
        return { key = key, vars = vars }
    end,
    apply = function(self)
        if self.get_current_deck_key() ~= "b_cry_wormhole" then
            return orig_apply(self)
        else
            
        end
    end,
    attributes = { "rarity", "joker", "joker_slot", "edition" },
}, false)
