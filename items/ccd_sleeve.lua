local orig = CardSleeves.Sleeve.obj_table["sleeve_cry_ccd_sleeve"]
local orig_apply = orig.apply
CardSleeves.Sleeve:take_ownership("sleeve_cry_ccd_sleeve", {
    loc_vars = function(self)
        local key, vars
        if self.get_current_deck_key() == "b_cry_CCD" then
            key = self.key .. "_alt"
            vars = {}
            self.config.voucher = "v_magic_trick"
        else
            key = self.key
            vars = {}
            self.config.voucher = nil
        end
        return { key = key, vars = vars }
    end,
    apply = function(self)
        if self.get_current_deck_key() ~= "b_cry_CCD" then
            return orig_apply(self)
        else
            CardSleeves.Sleeve.apply(self) -- thx for the funni apply function :DDDDD
            G.GAME.modifiers.cry_shop_ccd = true
        end
    end,
    attributes = { "ccd", "shop" },
}, false)
local orig_create_card_for_shop = create_card_for_shop
---@diagnostic disable-next-line: lowercase-global
function create_card_for_shop(area)
    local card = orig_create_card_for_shop(area)
    if Cryptid.safe_get(G, "GAME", "modifiers", "cry_shop_ccd") and card and (card.ability.set == "Default" or card.ability.set == "Enhanced")
    then
        card:set_ability(Cryptid.random_consumable("cry_ccd", nil, nil, nil, true), true, nil) -- thx cry for peak easy func :DD
    end
    return card
end