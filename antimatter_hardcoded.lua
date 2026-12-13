local function apply_base_config(cfg)
    if cfg.voucher then
        G.GAME.used_vouchers[cfg.voucher] = true
        G.GAME.starting_voucher_count = (G.GAME.starting_voucher_count or 0) + 1
        G.E_MANAGER:add_event(Event({
            func = function()
                Card.apply_to_run(nil, G.P_CENTERS[cfg.voucher])
                return true
            end,
        }))
    end
    if cfg.vouchers then
        for _, v in ipairs(cfg.vouchers) do
            G.GAME.used_vouchers[v] = true
            G.GAME.starting_voucher_count = (G.GAME.starting_voucher_count or 0) + 1
            G.E_MANAGER:add_event(Event({
                func = function()
                    Card.apply_to_run(nil, G.P_CENTERS[v])
                    return true
                end,
            }))
        end
    end
    if cfg.hands then
        G.GAME.starting_params.hands = G.GAME.starting_params.hands + cfg.hands
    end
    if cfg.consumables then
        delay(0.4)
        G.E_MANAGER:add_event(Event({
            func = function()
                for _, v in ipairs(cfg.consumables) do
                    local card = SMODS.create_card({ key = v })
                    card:add_to_deck()
                    G.consumeables:emplace(card)
                end
                return true
            end,
        }))
    end
    if cfg.dollars then
        G.GAME.starting_params.dollars = G.GAME.starting_params.dollars + cfg.dollars
    end
    if cfg.remove_faces then
        G.GAME.starting_params.no_faces = true
    end
    if cfg.spectral_rate then
        G.GAME.spectral_rate = cfg.spectral_rate
    end
    if cfg.discards then
        G.GAME.starting_params.discards = G.GAME.starting_params.discards + cfg.discards
    end
    if cfg.reroll_discount then
        G.GAME.starting_params.reroll_cost = G.GAME.starting_params.reroll_cost - cfg.reroll_discount
    end
    if cfg.randomize_rank_suit then
        G.GAME.starting_params.erratic_suits_and_ranks = true
    end
    if cfg.joker_slot then
        G.GAME.starting_params.joker_slots = G.GAME.starting_params.joker_slots + cfg.joker_slot
    end
    if cfg.hand_size then
        G.GAME.starting_params.hand_size = G.GAME.starting_params.hand_size + cfg.hand_size
    end
    if cfg.ante_scaling then
        G.GAME.starting_params.ante_scaling = (G.GAME.starting_params.ante_scaling or 1) * cfg.ante_scaling
    end
    if cfg.consumable_slot then
        G.GAME.starting_params.consumable_slots = G.GAME.starting_params.consumable_slots + cfg.consumable_slot
    end
    if cfg.no_interest then
        G.GAME.modifiers.no_interest = true
    end
    if cfg.extra_hand_bonus then
        G.GAME.modifiers.money_per_hand = (G.GAME.modifiers.money_per_hand or 0) + cfg.extra_hand_bonus
    end
    if cfg.extra_discard_bonus then
        G.GAME.modifiers.money_per_discard = (G.GAME.modifiers.money_per_discard or 0) + cfg.extra_discard_bonus
    end
end

local abandoned_state = {}

local function init_abandoned_allowed()
    if abandoned_state.allowed_card_centers ~= nil then
        return
    end
    abandoned_state.allowed_card_centers = {}
    abandoned_state.skip_trigger_effect = true
    for _, card_center in pairs(G.P_CARDS) do
        local card_instance = Card(0, 0, 0, 0, card_center, G.P_CENTERS.c_base)
        if not SMODS.Ranks[card_instance.base.value].face then
            abandoned_state.allowed_card_centers[#abandoned_state.allowed_card_centers + 1] = card_center
        end
        card_instance:remove()
    end
    abandoned_state.skip_trigger_effect = false
end

local misprint_targets = {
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
}

local function add_double_tag()
    G.E_MANAGER:add_event(Event({
        func = function()
            add_tag(Tag("tag_double"))
            play_sound("generic1", 0.9 + math.random() * 0.1, 0.8)
            play_sound("holo1", 1.2 + math.random() * 0.1, 0.4)
            return true
        end,
    }))
end

return {
    -- the vanila
    sleeve_casl_red = {
        normal = {
            apply = function(self)
                apply_base_config({ discards = 1 })
            end,
        },
        alt = {
            apply = function(self)
                apply_base_config({ discards = 1 })
            end,
        },
    },

    sleeve_casl_blue = {
        normal = {
            apply = function(self)
                apply_base_config({ hands = 1 })
            end,
        },
        alt = {
            apply = function(self)
                apply_base_config({ hands = 1 })
            end,
        },
    },

    sleeve_casl_yellow = {
        normal = {
            apply = function(self)
                apply_base_config({ dollars = 10 })
            end,
        },
        alt = {
            apply = function(self)
                apply_base_config({ voucher = "v_seed_money" })
            end,
        },
    },

    sleeve_casl_green = {
        normal = {
            apply = function(self)
                apply_base_config({ extra_hand_bonus = 2, extra_discard_bonus = 1 })
            end,
        },
        alt = {
            apply = function(self)
                G.E_MANAGER:add_event(Event({
                    trigger = "after",
                    func = function()
                        G.GAME.cry_css_green_added_bankrupt = 2 * (G.GAME.round_resets.discards + G.GAME.round_resets.hands)
                        G.GAME.bankrupt_at = G.GAME.bankrupt_at - G.GAME.cry_css_green_added_bankrupt
                        return true
                    end,
                }))
            end,
            calculate = function(self, context)
                if context.end_of_round and not context.individual and not context.repetition then
                    if not G.GAME.cry_css_green_added_bankrupt then
                        G.GAME.cry_css_green_added_bankrupt = 2 * (G.GAME.round_resets.discards + G.GAME.round_resets.hands)
                    end
                    G.GAME.bankrupt_at = G.GAME.bankrupt_at + G.GAME.cry_css_green_added_bankrupt
                    G.GAME.cry_css_green_added_bankrupt = 2 * (G.GAME.round_resets.discards + G.GAME.round_resets.hands)
                    G.GAME.bankrupt_at = G.GAME.bankrupt_at - G.GAME.cry_css_green_added_bankrupt
                end
            end,
        },
    },

    sleeve_casl_black = {
        normal = {
            apply = function(self)
                apply_base_config({ joker_slot = 1 })
            end,
        },
        alt = {
            apply = function(self)
                apply_base_config({ joker_slot = 1 })
            end,
        },
    },

    sleeve_casl_magic = {
        normal = {
            apply = function(self)
                apply_base_config({ voucher = "v_crystal_ball", consumables = { "c_fool", "c_fool" } })
            end,
        },
        alt = {
            apply = function(self)
                apply_base_config({ voucher = "v_omen_globe" })
            end,
        },
    },

    sleeve_casl_nebula = {
        normal = {
            apply = function(self)
                apply_base_config({ voucher = "v_telescope" })
            end,
        },
        alt = {
            apply = function(self)
                apply_base_config({ voucher = "v_observatory" })
            end,
        },
    },

    sleeve_casl_ghost = {
        normal = {
            apply = function(self)
                apply_base_config({ spectral_rate = 2, consumables = { "c_hex" } })
            end,
        },
        alt = {
            apply = function(self)
                apply_base_config({ spectral_rate = 4 })
            end,
            calculate = function(self, context)
                if context.create_card and context.card then
                    local card = context.card
                    local is_spectral_pack = card.ability and card.ability.set == "Booster" and card.ability.name:find("Spectral")
                    if is_spectral_pack then
                        card.ability.extra = card.ability.extra + 2
                    end
                end
            end,
        },
    },

    sleeve_casl_abandoned = {
        normal = {
            apply = function(self)
                apply_base_config({ remove_faces = true })
            end,
        },
        alt = {
            apply = function(self)
                init_abandoned_allowed()
            end,
            calculate = function(self, context)
                if abandoned_state.skip_trigger_effect then
                    return
                end
                if abandoned_state.allowed_card_centers == nil then
                    init_abandoned_allowed()
                end
                local card = context.card
                local is_playing_card = card and card.ability
                    and (card.ability.set == "Default" or card.ability.set == "Enhanced")
                    and card.config and card.config.card_key
                if context.before_use_consumable and card then
                    if card.ability.name == "Strength" then
                        abandoned_state.in_strength = true
                    elseif card.ability.name == "Ouija" then
                        abandoned_state.in_ouija = true
                    end
                elseif context.after_use_consumable then
                    abandoned_state.in_strength = nil
                    abandoned_state.in_ouija = nil
                    abandoned_state.ouija_rank = nil
                elseif (context.create_card or context.modify_playing_card) and card and is_playing_card then
                    if SMODS.Ranks[card.base.value].face then
                        local initial = G.GAME.blind == nil or context.create_card
                        if abandoned_state.in_strength then
                            local base_key = SMODS.Suits[card.base.suit].card_key .. "_A"
                            card:set_base(G.P_CARDS[base_key], initial)
                        elseif abandoned_state.in_ouija then
                            if abandoned_state.ouija_rank == nil then
                                local random_base = pseudorandom_element(abandoned_state.allowed_card_centers, pseudoseed("slv"))
                                local card_instance = Card(0, 0, 0, 0, random_base, G.P_CENTERS.c_base)
                                abandoned_state.ouija_rank = SMODS.Ranks[card_instance.base.value]
                                card_instance:remove()
                            end
                            local base_key = SMODS.Suits[card.base.suit].card_key .. "_" .. abandoned_state.ouija_rank.card_key
                            card:set_base(G.P_CARDS[base_key], initial)
                        else
                            local random_base = pseudorandom_element(abandoned_state.allowed_card_centers, pseudoseed("slv"))
                            card:set_base(random_base, initial)
                        end
                    end
                end
            end,
        },
    },

    sleeve_casl_checkered = {
        normal = {
            apply = function(self)
                G.E_MANAGER:add_event(Event({
                    func = function()
                        for _, v in pairs(G.playing_cards) do
                            if v.base.suit == "Clubs" then
                                v:change_suit("Spades")
                            end
                            if v.base.suit == "Diamonds" then
                                v:change_suit("Hearts")
                            end
                        end
                        return true
                    end,
                }))
            end,
        },
        alt = {
            calculate = function(self, context)
                local card = context.card
                local is_playing_card = card and card.ability
                    and (card.ability.set == "Default" or card.ability.set == "Enhanced")
                    and card.config and card.config.card_key
                if (context.create_card or context.modify_playing_card) and card and is_playing_card then
                    local force_suits = { Clubs = "Spades", Diamonds = "Hearts" }
                    for from_suit, to_suit in pairs(force_suits) do
                        if card.base.suit == from_suit then
                            local base = SMODS.Suits[to_suit].card_key .. "_" .. SMODS.Ranks[card.base.value].card_key
                            local initial = G.GAME.blind == nil or context.create_card
                            card:set_base(G.P_CARDS[base], initial)
                        end
                    end
                end
            end,
        },
    },

    sleeve_casl_zodiac = {
        normal = {
            apply = function(self)
                apply_base_config({ vouchers = { "v_tarot_merchant", "v_planet_merchant", "v_overstock_norm" } })
            end,
        },
        alt = {
            calculate = function(self, context)
                if context.create_card and context.card then
                    local card = context.card
                    local is_booster_pack = card.ability and card.ability.set == "Booster"
                    local is_arcana_pack = is_booster_pack and card.ability.name:find("Arcana")
                    local is_celestial_pack = is_booster_pack and card.ability.name:find("Celestial")
                    if is_arcana_pack or is_celestial_pack then
                        card.ability.extra = card.ability.extra + 2
                    end
                end
            end,
        },
    },

    sleeve_casl_painted = {
        normal = {
            apply = function(self)
                apply_base_config({ hand_size = 2 })
            end,
        },
        alt = {
            apply = function(self)
                G.E_MANAGER:add_event(Event({
                    trigger = "after",
                    func = function()
                        SMODS.change_play_limit(1)
                        SMODS.change_discard_limit(1)
                        return true
                    end,
                }))
            end,
            calculate = function(self, context)
                if context.press_play then
                    if G.play.T.w < 6.2 * G.CARD_W then
                        G.play.T.w = 6.2 * G.CARD_W
                        G.play.T.x = G.play.T.x - 0.25 * G.CARD_W
                    end
                end
            end,
        },
    },

    sleeve_casl_anaglyph = {
        normal = {
            calculate = function(self, context)
                if context.round_eval and G.GAME.last_blind and G.GAME.last_blind.boss then
                    add_double_tag()
                end
            end,
        },
        alt = {
            calculate = function(self, context)
                if context.round_eval and G.GAME.last_blind and not G.GAME.last_blind.boss then
                    add_double_tag()
                end
            end,
        },
    },

    sleeve_casl_plasma = {
        normal = {
            calculate = function(self, context)
                if context.context == "final_scoring_step" then
                    local tot = context.chips + context.mult
                    context.chips = math.floor(tot / 2)
                    context.mult = math.floor(tot / 2)
                    update_hand_text({ delay = 0 }, { mult = context.mult, chips = context.chips })

                    G.E_MANAGER:add_event(Event({
                        func = function()
                            play_sound("gong", 0.94, 0.3)
                            play_sound("gong", 0.94 * 1.5, 0.2)
                            play_sound("tarot1", 1.5)
                            ease_colour(G.C.UI_CHIPS, { 0.8, 0.45, 0.85, 1 })
                            ease_colour(G.C.UI_MULT, { 0.8, 0.45, 0.85, 1 })
                            attention_text({
                                scale = 1.4,
                                text = localize("k_balanced"),
                                hold = 2,
                                align = "cm",
                                offset = { x = 0, y = -2.7 },
                                major = G.play,
                            })
                            G.E_MANAGER:add_event(Event({
                                trigger = "after",
                                blockable = false,
                                blocking = false,
                                delay = 4.3,
                                func = function()
                                    ease_colour(G.C.UI_CHIPS, G.C.BLUE, 2)
                                    ease_colour(G.C.UI_MULT, G.C.RED, 2)
                                    return true
                                end,
                            }))
                            G.E_MANAGER:add_event(Event({
                                trigger = "after",
                                blockable = false,
                                blocking = false,
                                no_delete = true,
                                delay = 6.3,
                                func = function()
                                    G.C.UI_CHIPS[1], G.C.UI_CHIPS[2], G.C.UI_CHIPS[3], G.C.UI_CHIPS[4] = G.C.BLUE[1], G.C.BLUE[2], G.C.BLUE[3], G.C.BLUE[4]
                                    G.C.UI_MULT[1], G.C.UI_MULT[2], G.C.UI_MULT[3], G.C.UI_MULT[4] = G.C.RED[1], G.C.RED[2], G.C.RED[3], G.C.RED[4]
                                    return true
                                end,
                            }))
                            return true
                        end,
                    }))

                    delay(0.6)
                    return context.chips, context.mult
                end
            end,
        },
        alt = {
            calculate = function(self, context)
                if context.starting_shop or context.reroll_shop then
                    local hold = 0.6
                    G.CONTROLLER.locks.shop_reroll = true
                    if G.CONTROLLER:save_cardarea_focus("shop_jokers") then
                        G.CONTROLLER.interrupt.focus = true
                    end

                    G.E_MANAGER:add_event(Event({
                        delay = 0.01,
                        blockable = true,
                        trigger = "after",
                        func = function()
                            local cardareas = {}
                            for _, obj in pairs(G) do
                                if type(obj) == "table" and obj.is and obj:is(CardArea) and obj.config.type == "shop" then
                                    cardareas[#cardareas + 1] = obj
                                end
                            end
                            local total_cost, total_items_for_sale = 0, 0
                            for _, cardarea in pairs(cardareas) do
                                for _, card in pairs(cardarea.cards) do
                                    card:set_cost()
                                    local has_coupon_tag = card.ability and card.ability.couponed and card.area
                                        and (card.area == G.shop_jokers or card.area == G.shop_booster)
                                    if has_coupon_tag then
                                        card.cost = 0
                                        card.ability.couponed = false
                                    end
                                    total_cost = total_cost + card.cost
                                    total_items_for_sale = total_items_for_sale + 1
                                end
                            end
                            if total_items_for_sale > 0 then
                                local avg_cost = math.floor((total_cost - 1) / total_items_for_sale)
                                for _, cardarea in pairs(cardareas) do
                                    for _, card in pairs(cardarea.cards) do
                                        card.cost = math.max(card.cost, card.base_cost)
                                        local mod = avg_cost - card.cost
                                        ease_value(card, "cost", mod, nil, nil, true, hold, "quad")
                                    end
                                end
                                G.E_MANAGER:add_event(Event({
                                    func = function()
                                        play_sound("gong", 1.2, 0.2)
                                        play_sound("gong", 1.2 * 1.5, 0.1)
                                        play_sound("tarot1", 1.6, 0.8)
                                        attention_text({
                                            scale = 1.3,
                                            colour = G.C.GOLD,
                                            text = localize("k_balanced"),
                                            hold = 1.5,
                                            align = "cm",
                                            offset = { x = 0, y = -3.5 },
                                            major = G.play,
                                        })
                                        return true
                                    end,
                                }))
                            end
                            G.E_MANAGER:add_event(Event({
                                trigger = "after",
                                delay = hold,
                                func = function()
                                    G.CONTROLLER.interrupt.focus = false
                                    G.CONTROLLER.locks.shop_reroll = false
                                    G.CONTROLLER:recall_cardarea_focus("shop_jokers")
                                    return true
                                end,
                            }))
                            return true
                        end,
                    }))
                end
            end,
        },
    },

    sleeve_casl_erratic = {
        normal = {
            apply = function(self)
                apply_base_config({ randomize_rank_suit = true })
            end,
        },
        alt = {
            apply = function(self)
                apply_base_config({ randomize_rank_suit = true })
                local function get_random()
                    return pseudorandom("slv", 3, 6)
                end
                G.GAME.starting_params.hands = math.max(G.GAME.starting_params.hands, get_random())
                G.GAME.starting_params.discards = math.max(G.GAME.starting_params.discards, get_random())
                G.GAME.starting_params.dollars = math.max(G.GAME.starting_params.dollars, get_random())
                G.GAME.starting_params.joker_slots = math.max(G.GAME.starting_params.joker_slots, get_random())
            end,
        },
    },

    -- cryptid
    sleeve_cry_very_fair_sleeve = {
        normal = {},
        alt = {},
    },

    sleeve_cry_infinite_sleeve = {
        normal = {
            apply = function(self)
                G.GAME.infinitedeck = true
                G.E_MANAGER:add_event(Event({
                    trigger = "after",
                    delay = 0.7,
                    func = function()
                        SMODS.change_play_limit(1e6)
                        SMODS.change_discard_limit(1e6)
                        return true
                    end,
                }))
            end,
        },
        alt = {
            apply = function(self)
                local asc_level = 2
                G.GAME.sunlevel = (G.GAME.sunlevel or 1) + asc_level
                G.GAME.sunnumber = G.GAME.sunnumber or { modest = 0, not_modest = 0 }
                G.GAME.sunnumber.modest = G.GAME.sunnumber.modest + 0.1 * asc_level
                G.GAME.sunnumber.not_modest = G.GAME.sunnumber.not_modest + 0.05 * asc_level
            end,
        },
    },

    sleeve_cry_equilibrium_sleeve = {
        normal = {
            apply = function(self)
                change_shop_size(2)
                G.GAME.modifiers.cry_equilibrium = true
            end,
        },
        alt = {
            apply = function(self)
                G.GAME.modifiers.cry_fix_prob = true
                G.GAME.banned_keys["j_oops"] = true
            end,
            calculate = function(self, context)
                if context.fix_probability then
                    return {
                        numerator = 1,
                        denominator = 3,
                    }
                end
            end,
        },
    },

    sleeve_cry_misprint_sleeve = {
        normal = {
            apply = function(self)
                G.GAME.modifiers.cry_misprint_min = 1
                G.GAME.modifiers.cry_misprint_max = (G.GAME.modifiers.cry_misprint_max or 1) * 10
            end,
        },
        alt = {
            apply = function(self)
                for _, v in ipairs(misprint_targets) do
                    local t = v.tbl()
                    local val = Cryptid.misprintize_val(t[v.key], { min = 1, max = 2 })
                    if v.round then val = math.floor(val + 0.5) end
                    if v.max then val = math.min(v.max, val) end
                    t[v.key] = math.max(v.min, val)
                end
            end,
        },
    },

    sleeve_cry_ccd_sleeve = {
        normal = {
            apply = function(self)
                G.GAME.modifiers.cry_ccd = true
            end,
        },
        alt = {
            apply = function(self)
                apply_base_config({ voucher = "v_magic_trick" })
                G.GAME.modifiers.cry_shop_ccd = true
            end,
            calculate = function(self, context)
                if context.modify_shop_card and Cryptid.safe_get(G, "GAME", "modifiers", "cry_shop_ccd")
                    and context.card and (context.card.ability.set == "Default" or context.card.ability.set == "Enhanced")
                then
                    context.card.cry_css_shop_ccd = true
                    context.card:set_ability(Cryptid.random_consumable("cry_ccd", nil, nil, nil, true), true, nil)
                    context.card:juice_up()
                end
            end,
        },
    },

    sleeve_cry_wormhole_sleeve = {
        normal = {
            apply = function(self)
                G.E_MANAGER:add_event(Event({
                    func = function()
                        if G.jokers then
                            local card = create_card("Joker", G.jokers, nil, "cry_exotic", nil, nil, nil, "cry_wormholesleeve")
                            card:add_to_deck()
                            card:start_materialize()
                            G.jokers:emplace(card)
                            return true
                        end
                    end,
                }))
                G.GAME.modifiers.cry_negative_rate = (G.GAME.modifiers.cry_negative_rate or 1) * 20
            end,
        },
        alt = {}, -- Gateway override handled already
    },

    sleeve_cry_conveyor_sleeve = {
        normal = {
            apply = function(self)
                G.GAME.modifiers.cry_antimatter_conveyor = true
            end,
        },
        alt = {
            calculate = function(self, context)
                if #G.jokers.cards == 0 then
                    return
                end
                if context.ante_change and context.ante_end then
                    local modify
                    if (#G.jokers.cards % 2) == 0 then
                        modify = G.jokers.cards[#G.jokers.cards / 2 + pseudorandom("sleeve_cry_conveyor_sleeve", 0, 1)]
                    else
                        modify = G.jokers.cards[math.ceil(#G.jokers.cards / 2)]
                    end
                    if Cryptid.manipulate(modify, { value = 1.75 }) then
                        SMODS.calculate_effect({
                            message = localize("k_upgrade_ex"),
                            colour = G.C.FILTER,
                        }, modify)
                    end
                end
            end,
        },
    },

    sleeve_cry_redeemed_sleeve = {
        normal = {
            apply = function(self)
                G.GAME.modifiers.cry_redeemed = true
            end,
        },
        alt = {
            apply = function(self)
                G.GAME.modifiers.cry_voucher_restock_round = true
            end,
        },
    },

    sleeve_cry_glowing_sleeve = {
        normal = {
            calculate = function(self, context)
                if context.context == "eval" and Cryptid.safe_get(G.GAME, "last_blind", "boss") then
                    for i = 1, #G.jokers.cards do
                        if not Card.no(G.jokers.cards[i], "immutable", true) then
                            Cryptid.manipulate(G.jokers.cards[i], { value = 1.25 })
                        end
                    end
                end
            end,
        },
        alt = {
            calculate = function(self, context)
                if context.context == "eval" and Cryptid.safe_get(G.GAME, "last_blind", "boss") then
                    for i = 1, #G.jokers.cards do
                        if not Card.no(G.jokers.cards[i], "immutable", true) then
                            if Cryptid.manipulate(G.jokers.cards[i], { value = 1.5 }) then
                                SMODS.calculate_effect({ message = localize("k_upgrade_ex") }, G.jokers.cards[i])
                            end
                        end
                    end
                end
            end,
        },
    },

    sleeve_cry_critical_sleeve = {
        normal = {
            trigger_effect = function(self, args)
                if args.context == "final_scoring_step" then
                    local crit_hit = SMODS.pseudorandom_probability(self, "cry_critical", 1, 4, "Critical Sleeve")
                    if crit_hit then
                        args.mult = args.mult ^ 2
                        update_hand_text({ delay = 0 }, { mult = args.mult, chips = args.chips })
                        G.E_MANAGER:add_event(Event({
                            func = function()
                                play_sound("talisman_emult", 1)
                                attention_text({
                                    scale = 1.4,
                                    text = localize("cry_critical_hit_ex"),
                                    hold = 2,
                                    align = "cm",
                                    offset = { x = 0, y = -2.7 },
                                    major = G.play,
                                })
                                return true
                            end,
                        }))
                        delay(0.6)
                    end
                    return args.chips, args.mult
                end
            end,
        },
        alt = {
            trigger_effect = function(self, args)
                if args.context == "final_scoring_step" then
                    local crit_hit_chips = SMODS.pseudorandom_probability(self, "cry_critical", 1, 4, "Critical Sleeve")
                    if crit_hit_chips then
                        args.chips = args.chips ^ 2
                        update_hand_text({ delay = 0 }, { mult = args.mult, chips = args.chips })
                        G.E_MANAGER:add_event(Event({
                            func = function()
                                play_sound("talisman_echip", 1)
                                attention_text({
                                    scale = 1.4,
                                    text = localize("cry_critical_chip_ex"),
                                    hold = 2,
                                    align = "cm",
                                    offset = { x = 0, y = -1.5 },
                                    major = G.play,
                                })
                                return true
                            end,
                        }))
                        delay(0.6)
                    end
                    return args.chips, args.mult
                end
            end,
        },
    },

    sleeve_cry_encoded_sleeve = {
        normal = {
            apply = function(self)
                G.E_MANAGER:add_event(Event({
                    func = function()
                        if G.jokers then
                            if G.P_CENTERS["j_cry_CodeJoker"] and (G.GAME.banned_keys and not G.GAME.banned_keys["j_cry_CodeJoker"]) then
                                local card = create_card("Joker", G.jokers, nil, nil, nil, nil, "j_cry_CodeJoker")
                                card:add_to_deck()
                                card:start_materialize()
                                G.jokers:emplace(card)
                            end
                            if G.P_CENTERS["j_cry_copypaste"] and (G.GAME.banned_keys and not G.GAME.banned_keys["j_cry_copypaste"]) then
                                local card = create_card("Joker", G.jokers, nil, nil, nil, nil, "j_cry_copypaste")
                                card:add_to_deck()
                                card:start_materialize()
                                G.jokers:emplace(card)
                            end
                            return true
                        end
                    end,
                }))
                G.GAME.code_rate = 1e100
            end,
        },
        alt = {
            apply = function(self)
                apply_base_config({
                    vouchers = {
                        "v_cry_command_prompt",
                        "v_cry_satellite_uplink",
                        "v_cry_quantum_computing",
                    },
                })
            end,
        },
    },

    sleeve_cry_beta_sleeve = {
        normal = {
            apply = function(self)
                G.GAME.modifiers.cry_antimatter_beta = true
            end,
        },
        alt = {
            apply = function(self)
                G.GAME.modifiers.cry_upgrade_shop = true
            end,
        },
    },

    sleeve_cry_bountiful_sleeve = {
        normal = {
            calculate = function(self, context)
                if context.drawing_cards
                    and (G.GAME.current_round.hands_played ~= 0 or G.GAME.current_round.discards_used ~= 0)
                then
                    return { cards_to_draw = 5 }
                end
            end,
        },
        alt = {
            apply = function(self)
                G.GAME.modifiers.cry_keep_shop_jokers = true
            end,
            calculate = function(self, context)
                if context.drawing_cards
                    and (G.GAME.current_round.hands_played ~= 0 or G.GAME.current_round.discards_used ~= 0)
                then
                    return { cards_to_draw = 5 }
                end
            end,
        },
    },

    sleeve_cry_beige_sleeve = {
        normal = {
            apply = function(self)
                G.GAME.modifiers.cry_common_value_quad = true
            end,
        },
        alt = {
            apply = function(self)
                G.GAME.modifiers.cry_uncommon_value_quad = true
            end,
        },
    },

    sleeve_cry_legendary_sleeve = {
        normal = {
            apply = function(self)
                G.E_MANAGER:add_event(Event({
                    func = function()
                        if G.jokers then
                            local card = create_card("Joker", G.jokers, true, 4, nil, nil, nil, "")
                            card:add_to_deck()
                            card:start_materialize()
                            G.jokers:emplace(card)
                            return true
                        end
                    end,
                }))
            end,
            trigger_effect = function(self, args)
                if args.context == "eval" and G.GAME.last_blind and Cryptid.is_boss_blind(G.GAME.last_blind) then
                    if G.jokers then
                        if #G.jokers.cards < G.jokers.config.card_limit then
                            if SMODS.pseudorandom_probability(self, "cry_legendary", 1, 5, "Legendary Sleeve") then
                                local card = create_card("Joker", G.jokers, true, 4, nil, nil, nil, "")
                                card:add_to_deck()
                                card:start_materialize()
                                G.jokers:emplace(card)
                                return true
                            else
                                card_eval_status_text(G.jokers, "jokers", nil, nil, nil, {
                                    message = localize("k_nope_ex"),
                                    colour = G.C.RARITY[4],
                                })
                            end
                        else
                            card_eval_status_text(G.jokers, "jokers", nil, nil, nil, {
                                message = localize("k_no_room_ex"),
                                colour = G.C.RARITY[4],
                            })
                        end
                    end
                end
            end,
        },
        alt = {
            apply = function(self)
                G.GAME.modifiers.cry_legendary_shop = true
            end,
            trigger_effect = function(self, args)
                if args.context == "eval" and G.GAME.last_blind and Cryptid.is_boss_blind(G.GAME.last_blind) then
                    if G.jokers then
                        if #G.jokers.cards < G.jokers.config.card_limit then
                            if SMODS.pseudorandom_probability(self, "cry_legendary", 1, 5, "Legendary Sleeve") then
                                local card = create_card("Joker", G.jokers, true, 4, nil, nil, nil, "")
                                card:add_to_deck()
                                card:start_materialize()
                                G.jokers:emplace(card)
                                return true
                            else
                                card_eval_status_text(G.jokers, "jokers", nil, nil, nil, {
                                    message = localize("k_nope_ex"),
                                    colour = G.C.RARITY[4],
                                })
                            end
                        else
                            card_eval_status_text(G.jokers, "jokers", nil, nil, nil, {
                                message = localize("k_no_room_ex"),
                                colour = G.C.RARITY[4],
                            })
                        end
                    end
                end
            end,
        },
    },

    sleeve_cry_spooky_sleeve = {
        normal = {
            apply = function(self)
                G.E_MANAGER:add_event(Event({
                    func = function()
                        if G.jokers then
                            local card = create_card("Joker", G.jokers, nil, nil, nil, nil, "j_cry_chocolate_dice")
                            card:add_to_deck()
                            card:start_materialize()
                            card:set_eternal(true)
                            G.jokers:emplace(card)
                            return true
                        end
                    end,
                }))
            end,
            calculate = function(self, context)
                if context.modify_ante and context.ante_end then
                    local card = create_card("Joker", G.jokers, nil, "cry_candy", nil, nil, nil, "cry_spooky")
                    card:add_to_deck()
                    card:start_materialize()
                    G.jokers:emplace(card)
                end
            end,
        },
        alt = {
            calculate = function(self, context)
                if (context.card_added or context.setting_blind or context.end_of_round or context.buying_card or context.cry_creating_card
                    or (G.jokers and G.jokers.cards and #G.jokers.cards ~= G.GAME.cry_css_last_spooky_count))
                    and Cryptid.safe_get(G, "jokers", "cards")
                then
                    G.GAME.cry_css_last_spooky_count = #G.jokers.cards
                    for _, v in ipairs(G.jokers.cards) do
                        if Cryptid.safe_get(v, "config", "center", "rarity") == "cry_candy"
                            and not (v.edition and v.edition.negative)
                            and not v.cry_css_negative_tried
                        then
                            v.cry_css_negative_tried = true
                            v:set_edition({ negative = true }, true)
                        end
                    end
                end
            end,
        },
    },
}
