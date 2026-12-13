local orig = CardSleeves.Sleeve.obj_table["sleeve_cry_spooky_sleeve"]
local orig_apply = orig.apply
local orig_calc = orig.calculate
CardSleeves.Sleeve:take_ownership("sleeve_cry_spooky_sleeve", {
    loc_vars = function(self)
        local key, vars
        if self.get_current_deck_key() == "b_cry_spooky" then
            key = self.key .. "_alt"
            vars = {}
        else
            key = self.key
            vars = {}
        end
        return { key = key, vars = vars }
    end,
    apply = function(self, sleeve)
        if self.get_current_deck_key() ~= "b_cry_spooky" then
            return orig_apply(self)
        end
    end,
    calculate = function(self, blind, context)
        if self.get_current_deck_key() ~= "b_cry_spooky" then
            return orig_calc(self, blind, context)
        elseif Cryptid.safe_get(G, "jokers", "cards") then
            for _, v in ipairs(G.jokers.cards) do
                if Cryptid.safe_get(v, "config", "center", "rarity") == "cry_candy" and not (v.edition and v.edition.negative) and not v.cry_css_negative_tried then
                    v.cry_css_negative_tried = true
                    v:set_edition({ negative = true }, true)
                end
            end
        end
    end,
    attributes = { "joker", "rarity", "generation", "edition" },
    cry_credits = {
        code = { "pawPatoes" },
        idea = { "pawPatoes" },
    },
}, false)
