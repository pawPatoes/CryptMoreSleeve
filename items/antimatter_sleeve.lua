local HARDCODED = assert(SMODS.load_file("antimatter_hardcoded.lua"))()

local function is_supported_sleeve(k, sleeve)
    return k ~= "sleeve_cry_antimatter_sleeve" and k ~= "sleeve_casl_none"
end

local function is_selected_sleeve(k, sleeve)
    if not is_supported_sleeve(k, sleeve) then
        return false
    end
    if G.GAME and G.GAME.cry_css_antimatter_sleeves then
        return G.GAME.cry_css_antimatter_sleeves[k] == true
    end
    return true
end

local function safe_pcall(fn, ...)
    local ok, a, b, c = pcall(fn, ...)
    if ok then
        return a, b, c
    end
end

local function has_custom_antimatter(sleeve)
    return type(sleeve.cry_antimatter_apply) == "function"
        or type(sleeve.cry_antimatter_apply_alt) == "function"
        or type(sleeve.cry_antimatter_calculate) == "function"
        or type(sleeve.cry_antimatter_calculate_alt) == "function"
        or type(sleeve.cry_antimatter_trigger_effect) == "function"
        or type(sleeve.cry_antimatter_trigger_effect_alt) == "function"
end

local function get_custom_antimatter_fn(sleeve, fn_name, is_alt)
    if is_alt and type(sleeve["cry_antimatter_" .. fn_name .. "_alt"]) == "function" then
        return sleeve["cry_antimatter_" .. fn_name .. "_alt"]
    end
    if type(sleeve["cry_antimatter_" .. fn_name]) == "function" then
        return sleeve["cry_antimatter_" .. fn_name]
    end
end

local function find_alt_deck(sleeve)
    local decks = sleeve.stacked_effects or sleeve.auto_stacked_effects
    if decks and decks[1] then
        return decks[1]
    end
    if not sleeve.loc_vars then
        return nil
    end
    local orig_get = sleeve.get_current_deck_key
    for _, back in ipairs(G.P_CENTER_POOLS.Back or {}) do
        sleeve.get_current_deck_key = function()
            return back.key
        end
        local ok, res = pcall(sleeve.loc_vars, sleeve, {}, sleeve)
        if ok and res and res.key and res.key ~= sleeve.key then
            sleeve.get_current_deck_key = orig_get
            return back.key
        end
    end
    sleeve.get_current_deck_key = orig_get
    return nil
end

local antimatter_setup_done = false
local function run_antimatter_setup()
    if antimatter_setup_done then
        return
    end
    antimatter_setup_done = true
    safe_pcall(function()
        if G.localization and G.localization.descriptions and G.localization.descriptions.Sleeve then
            local function set_sleeve_loc(loc_key, name, text)
                local entry = {
                    name = name,
                    text = text,
                    name_parsed = { loc_parse_string(name) },
                    text_parsed = {},
                }
                for _, line in ipairs(text) do
                    entry.text_parsed[#entry.text_parsed + 1] = loc_parse_string(line)
                end
                G.localization.descriptions.Sleeve[loc_key] = entry
            end
            set_sleeve_loc("sleeve_cry_antimatter_sleeve", "Antimatter Sleeve", {
                "Applies the {C:attention}Effects{}",
                "of selected deck sleeves",
                "{C:inactive,s:0.8}(Downsides removed){}",
            })
            set_sleeve_loc("sleeve_cry_antimatter_sleeve_alt", "Antimatter Sleeve", {
                "Applies the {C:attention}Special Effects{}",
                "of selected deck sleeves",
                "{C:inactive,s:0.8}(Downsides removed){}",
            })
        end
        local antimatter = CardSleeves.Sleeve.obj_table["sleeve_cry_antimatter_sleeve"]
        if antimatter and antimatter.config then
            for k, sleeve in pairs(CardSleeves.Sleeve.obj_table) do
                if is_supported_sleeve(k, sleeve) and not HARDCODED[k] and not has_custom_antimatter(sleeve) then
                    if sleeve.config then
                        for ck, cv in pairs(sleeve.config) do
                            if type(cv) == "table" and type(antimatter.config[ck]) == "table" then
                                for tk, tv in pairs(cv) do
                                    if antimatter.config[ck][tk] == nil then
                                        antimatter.config[ck][tk] = tv
                                    end
                                end
                            elseif antimatter.config[ck] == nil then
                                antimatter.config[ck] = cv
                            end
                        end
                    end
                    local alt_deck = find_alt_deck(sleeve)
                    if alt_deck then
                        local orig_get = sleeve.get_current_deck_key
                        sleeve.get_current_deck_key = function()
                            if CryptidXCardsleeves.is_alt_sleeve("sleeve_cry_antimatter_sleeve", "b_cry_antimatter") then
                                return alt_deck
                            end
                            return safe_pcall(orig_get) or "b_red"
                        end
                    end
                end
            end
        end
    end)
end

if G.E_MANAGER then
    G.E_MANAGER:add_event(Event({
        func = function()
            run_antimatter_setup()
            return true
        end,
    }))
end

local cached_game, cached_is_alt, cached_calcs, cached_triggers
local function get_active_lists(is_alt)
    if cached_game == G.GAME and cached_is_alt == is_alt and cached_calcs then
        return cached_calcs, cached_triggers
    end
    cached_game = G.GAME
    cached_is_alt = is_alt
    cached_calcs = {}
    cached_triggers = {}
    for k, s in pairs(CardSleeves.Sleeve.obj_table) do
        if is_selected_sleeve(k, s) then
            if has_custom_antimatter(s) then
                local cfn = get_custom_antimatter_fn(s, "calculate", is_alt)
                if cfn then
                    cached_calcs[#cached_calcs + 1] = { fn = cfn, arg = s, pass_alt = true }
                end
                local tfn = get_custom_antimatter_fn(s, "trigger_effect", is_alt)
                if tfn then
                    cached_triggers[#cached_triggers + 1] = { fn = tfn, arg = s, pass_alt = true }
                end
            elseif HARDCODED[k] then
                local entry = is_alt and HARDCODED[k].alt or HARDCODED[k].normal
                if entry and entry.calculate then
                    cached_calcs[#cached_calcs + 1] = { fn = entry.calculate, use_self = true }
                end
                if entry and entry.trigger_effect then
                    cached_triggers[#cached_triggers + 1] = { fn = entry.trigger_effect, use_self = true }
                end
            else
                if s.calculate then
                    cached_calcs[#cached_calcs + 1] = { fn = s.calculate, arg = s }
                end
                if s.trigger_effect then
                    cached_triggers[#cached_triggers + 1] = { fn = s.trigger_effect, arg = s }
                end
            end
        end
    end
    return cached_calcs, cached_triggers
end

CardSleeves.Sleeve:take_ownership("sleeve_cry_antimatter_sleeve", {
    -- yo WHAT am i doing
    loc_vars = function(self, info_queue, center)
        run_antimatter_setup()
        local key = self.get_current_deck_key() == "b_cry_antimatter" and (self.key .. "_alt") or self.key
        return { key = key, vars = {} }
    end,
    apply = function(self)
        if not G.GAME.cry_css_antimatter_sleeves
            and SMODS.RunSelect
            and SMODS.RunSelect.Setup
            and SMODS.RunSelect.Setup.choices
            and SMODS.RunSelect.Setup.choices.cry_css_antimatter_sleeves
        then
            G.GAME.cry_css_antimatter_sleeves = SMODS.shallow_copy(SMODS.RunSelect.Setup.choices.cry_css_antimatter_sleeves)
        end
        local is_alt = self.get_current_deck_key() == "b_cry_antimatter"
            or Cryptid.safe_get(G, "GAME", "selected_back", "effect", "center", "key") == "b_cry_antimatter"
        for k, sleeve in pairs(CardSleeves.Sleeve.obj_table) do
            if is_selected_sleeve(k, sleeve) then
                if has_custom_antimatter(sleeve) then
                    local fn = get_custom_antimatter_fn(sleeve, "apply", is_alt)
                    if fn then
                        pcall(fn, sleeve, is_alt)
                    end
                elseif HARDCODED[k] then
                    local entry = is_alt and HARDCODED[k].alt or HARDCODED[k].normal
                    if entry and entry.apply then
                        pcall(entry.apply, self)
                    end
                else
                    if sleeve.loc_vars then
                        pcall(sleeve.loc_vars, sleeve, {}, sleeve)
                    end
                    if sleeve.apply then
                        pcall(sleeve.apply, sleeve, sleeve)
                    end
                end
            end
        end
        if is_alt then
            pcall(check_for_unlock, {
                type = "unlock_crime"
            })
        end
    end,
    calculate = function(self, sleeve, context)
        local is_alt = self.get_current_deck_key() == "b_cry_antimatter"
            or (G.GAME and G.GAME.selected_back and G.GAME.selected_back.effect and G.GAME.selected_back.effect.center.key == "b_cry_antimatter")
        local calcs = get_active_lists(is_alt)
        local effects = {}
        local final_chips, final_mult
        for i = 1, #calcs do
            local item = calcs[i]
            local ok, res, res2
            if item.pass_alt then
                ok, res, res2 = pcall(item.fn, item.arg, context, is_alt)
            elseif item.use_self then
                ok, res, res2 = pcall(item.fn, self, context)
            else
                ok, res, res2 = pcall(item.fn, item.arg, item.arg, context)
            end
            if ok then
                if context.context == "final_scoring_step" and (res ~= nil or res2 ~= nil) then
                    context.chips = res or context.chips
                    context.mult = res2 or context.mult
                    final_chips, final_mult = context.chips, context.mult
                elseif type(res) == "table" then
                    effects[#effects + 1] = res
                end
            end
        end
        if final_chips ~= nil or final_mult ~= nil then
            return final_chips, final_mult
        end
        if #effects == 1 then
            return effects[1]
        elseif #effects > 1 then
            return safe_pcall(SMODS.merge_effects, effects) -- https://www.youtube.com/watch?v=0Tu0i9dDkwQ
        end
    end,
    trigger_effect = function(self, args)
        local is_alt = self.get_current_deck_key() == "b_cry_antimatter"
            or (G.GAME and G.GAME.selected_back and G.GAME.selected_back.effect and G.GAME.selected_back.effect.center.key == "b_cry_antimatter")
        local _, triggers = get_active_lists(is_alt)
        for i = 1, #triggers do
            local item = triggers[i]
            local ok, c, m
            if item.pass_alt then
                ok, c, m = pcall(item.fn, item.arg, args, is_alt)
            elseif item.use_self then
                ok, c, m = pcall(item.fn, self, args)
            else
                ok, c, m = pcall(item.fn, item.arg, args)
            end
            if ok and args.context == "final_scoring_step" then
                args.chips = c or args.chips
                args.mult = m or args.mult
            end
        end
        if args.context == "final_scoring_step" then
            return args.chips, args.mult
        end
    end,
    cry_credits = {
        code = { "Ai Assisted" },
        idea = { "Cryptid" },
    },
}, false)

if SMODS.DrawStep then
    SMODS.DrawStep({
        key = "cry_css_antimatter_sleeve_debuff",
        order = 40,
        func = function(card, layer)
            local params = card.params
            if not params then return end
            local rsc = params.run_select_selection_choice
            if not rsc or rsc[2] ~= "cry_css_antimatter_sleeves" then return end
            local choices = SMODS.RunSelect and SMODS.RunSelect.Setup and SMODS.RunSelect.Setup.choices
                and SMODS.RunSelect.Setup.choices.cry_css_antimatter_sleeves
            if choices and not choices[card.config.center_key] then
                card.children.back:draw_shader("debuff", nil, card.ARGS.send_to_shader, true)
            end
        end,
    })
end

if SMODS.RunSelectPage then
    local function stick(card)
        card.children.back.states.hover = card.states.hover
        card.children.back.states.click = card.states.click
        card.children.back.states.drag = card.states.drag
        card.children.back.states.collide.can = false
        card.children.back:set_role({ major = card, role_type = "Glued", draw_major = card })
    end

    SMODS.RunSelectPage({ -- copied from cryptid yippe!
        key = "antimatter_sleeves",
        type = "Sleeve",
        include_deck_preview = true,
        random_select = true,
        page = 3,
        inject = function(self)
            local stake = SMODS.RunSelect and SMODS.RunSelect.Pages and SMODS.RunSelect.Pages.stake_choice
            if stake and type(stake.page) == "number" then
                self.page = stake.page
            end
            return SMODS.RunSelectPage.inject(self)
        end,
        area_type = "deck",
        card_hover = function(self, card)
            local sleeve_page = SMODS.RunSelect and SMODS.RunSelect.Pages and SMODS.RunSelect.Pages.casl_sleeve_choice
            if sleeve_page and sleeve_page.card_hover then
                return safe_pcall(sleeve_page.card_hover, sleeve_page, card)
            end
        end,
        generate_pool = function(self)
            local pool = {}
            for _, c in ipairs(G.P_CENTER_POOLS.Sleeve) do
                if is_supported_sleeve(c.key, c) then
                    pool[#pool + 1] = c
                end
            end
            return pool
        end,
        set_default = function(self, choice)
            local selected = {}
            if choice then
                for k in pairs(choice) do
                    local c = G.P_CENTERS[k]
                    if c and is_supported_sleeve(k, c) and choice[k] then
                        selected[k] = true
                    end
                end
            else
                for _, c in ipairs(G.P_CENTER_POOLS.Sleeve) do
                    if is_supported_sleeve(c.key, c) then
                        selected[c.key] = true
                    end
                end
            end
            return selected
        end,
        create_selection_card = function(self, card_key, card_number, area)
            local center = G.P_CENTERS[card_key] or G.P_CENTERS.sleeve_casl_none
            local card = Card(area.T.x, area.T.y, G.CARD_W, G.CARD_H, nil, center, { sleeve_card = true })
            card.sprite_facing = "back"
            card.facing = "back"
            card.children.back:remove()
            card.children.back = SMODS.create_sprite(
                card.T.x,
                card.T.y,
                card.T.w,
                card.T.h,
                G.ASSET_ATLAS[center.atlas or "centers"],
                center.pos or { x = 4, y = 0 }
            )
            stick(card)
            return card
        end,
        handle_choice = function(self, choice, remove)
            safe_pcall(function()
                SMODS.RunSelect.Setup.choices[self.key] = SMODS.RunSelect.Setup.choices[self.key] or {}
                local choices = SMODS.RunSelect.Setup.choices[self.key]
                local key = choice and choice.config and choice.config.center and choice.config.center.key
                if key and is_supported_sleeve(key, choice.config.center) then
                    choices[key] = not choices[key]
                    play_sound("paper1", math.random() * 0.2 + 0.9, 0.35)
                    if choice.juice_up then
                        choice:juice_up(0.05, 0.03)
                    end
                end
            end)
        end,
        start_run = function(self, choice)
            safe_pcall(function()
                G.GAME.cry_css_antimatter_sleeves = choice and SMODS.shallow_copy(choice) or nil
            end)
        end,
        optional = function(self)
            return safe_pcall(function()
                local choices = SMODS.RunSelect and SMODS.RunSelect.Setup and SMODS.RunSelect.Setup.choices
                return choices and (choices.casl_sleeve_choice == "sleeve_cry_antimatter_sleeve"
                    or choices.sleeve_choice == "sleeve_cry_antimatter_sleeve")
            end) or false
        end,
        choose_random = function(self)
            safe_pcall(function()
                SMODS.RunSelect.Setup.choices[self.key] = SMODS.RunSelect.Setup.choices[self.key] or {}
                local choices = SMODS.RunSelect.Setup.choices[self.key]
                for _, sleeve in ipairs(self.pool or {}) do
                    if is_supported_sleeve(sleeve.key, sleeve) then
                        choices[sleeve.key] = math.random() > 0.5
                    end
                end
            end)
        end,
    })
end
