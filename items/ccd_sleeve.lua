local orig = CardSleeves.Sleeve.obj_table["sleeve_cry_ccd_sleeve"]
local orig_apply = orig.apply
CardSleeves.Sleeve:take_ownership("sleeve_cry_ccd_sleeve", {
    loc_vars = function(self)
        local key, vars
        if self.get_current_deck_key() == "b_cry_CCD" then
            key = self.key .. "_alt"
            vars = {}
        else
            key = self.key
            vars = {}
        end
        return { key = key, vars = vars }
    end,
    cry_credits = {
        code = { "Ai Assisted" },
        idea = { "pawPatoes" },
    },
    apply = function(self)
        if self.get_current_deck_key() ~= "b_cry_CCD" then
            self.config.voucher = nil
            return orig_apply(self)
        else
            self.config.voucher = "v_magic_trick"
            CardSleeves.Sleeve.apply(self) -- thx for the funni apply function :DDDDD
            G.GAME.modifiers.cry_shop_ccd = true
        end
    end,
    attributes = { "ccd", "shop", "playing_card", "voucher" },
    calculate = function(self, sleeve, context) -- big Cryptid.safe_get(Cryptid_config, "family_mode") == false and "ass" or "ahh" if below
        if context.modify_shop_card and Cryptid.safe_get(G, "GAME", "modifiers", "cry_shop_ccd") and context.card and (context.card.ability.set == "Default" or context.card.ability.set == "Enhanced") then
            context.card.cry_css_shop_ccd = true
            context.card:set_ability(Cryptid.random_consumable("cry_ccd", nil, nil, nil, true), true, nil)
            context.card:juice_up()
        end
    end,
}, false)
 -- make it go to the geck cuz for some reason it doesnt :(
local orig_check_buy_space = G.FUNCS.check_for_buy_space
G.FUNCS.check_for_buy_space = function(card)
    if card and card.cry_css_shop_ccd then -- lowk cryptid.safe_get could work here but its TWO checks cmon
        return true
    end
    return orig_check_buy_space(card)
end
local orig_emplace = CardArea.emplace
function CardArea:emplace(card, location, stay_flipped)
    if self == G.consumeables and card and card.cry_css_shop_ccd then
        card.cry_css_shop_ccd = nil
        G.playing_card = (G.playing_card and G.playing_card + 1) or 1
        G.deck:emplace(card, location, stay_flipped)
        card.playing_card = G.playing_card
        playing_card_joker_effects({ card })
        table.insert(G.playing_cards, card)
        return
    end
    return orig_emplace(self, card, location, stay_flipped)
end