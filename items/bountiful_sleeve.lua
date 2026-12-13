local orig = CardSleeves.Sleeve.obj_table["sleeve_cry_bountiful_sleeve"]
CardSleeves.Sleeve:take_ownership("sleeve_cry_bountiful_sleeve", {
    loc_vars = function(self)
        local key, vars
        if self.get_current_deck_key() == "b_cry_bountiful" then
            key = self.key .. "_alt"
            vars = {}
        else
            key = self.key
            vars = {}
        end
        return { key = key, vars = vars }
    end,
    apply = function(self)
        if self.get_current_deck_key() == "b_cry_bountiful" then
            G.GAME.modifiers.cry_keep_shop_jokers = true
        end
    end,
    cry_credits = {
        code = { "pawPatoes" },
        idea = { "pawPatoes" },
    },
}, false)
---@diagnostic disable
G.FUNCS.reroll_shop = function(e)
  stop_use()
  G.CONTROLLER.locks.shop_reroll = true
  if G.CONTROLLER:save_cardarea_focus('shop_jokers') then G.CONTROLLER.interrupt.focus = true end
  local reroll_cost = G.GAME.current_round.reroll_cost
  if G.GAME.current_round.reroll_cost > 0 then
    inc_career_stat('c_shop_dollars_spent', G.GAME.current_round.reroll_cost)
    inc_career_stat('c_shop_rerolls', 1)
    ease_dollars(-G.GAME.current_round.reroll_cost)
  end
  G.E_MANAGER:add_event(Event({
    trigger = 'immediate',
    func = function()
      local final_free = G.GAME.current_round.free_rerolls > 0
      G.GAME.current_round.free_rerolls = math.max(G.GAME.current_round.free_rerolls - 1, 0)
      G.GAME.round_scores.times_rerolled.amt = G.GAME.round_scores.times_rerolled.amt + 1

      calculate_reroll_cost(final_free)
      if not Cryptid.safe_get(G, "GAME", "modifiers", "cry_keep_shop_jokers") then
        for i = #G.shop_jokers.cards, 1, -1 do
            local c = G.shop_jokers:remove_card(G.shop_jokers.cards[i])
            c:remove()
            c = nil
        end
      end

      play_sound('coin2')
      play_sound('other1')

      local to_spawn = Cryptid.safe_get(G, "GAME", "modifiers", "cry_keep_shop_jokers") and G.GAME.shop.joker_max or (G.GAME.shop.joker_max - #G.shop_jokers.cards)
        for i = 1, to_spawn do
        local new_shop_card = create_card_for_shop(G.shop_jokers)
        G.shop_jokers:emplace(new_shop_card)
        new_shop_card:juice_up()
      end
      return true
    end
  }))
  G.E_MANAGER:add_event(Event({
    trigger = 'after',
    delay = 0.3,
    func = function()
      G.E_MANAGER:add_event(Event({
        func = function()
          G.CONTROLLER.interrupt.focus = false
          G.CONTROLLER.locks.shop_reroll = false
          G.CONTROLLER:recall_cardarea_focus('shop_jokers')
          SMODS.calculate_context({reroll_shop = true, cost = reroll_cost})
          return true
        end
      }))
      return true
    end
  }))
  G.E_MANAGER:add_event(Event({ func = function() save_run(); return true end}))
end
local orig_shop_uidef = G.UIDEF.shop
function G.UIDEF.shop()
    local t = orig_shop_uidef() -- make it big if it is true so that jokers dont just clamp together
    if Cryptid.safe_get(G, "GAME", "modifiers", "cry_keep_shop_jokers") and G.shop_jokers then
        G.shop_jokers.T.w = 4.08 * G.CARD_W
    end
    return t
end