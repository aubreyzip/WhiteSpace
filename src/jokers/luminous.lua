SMODS.Joker({
    key = 'luminous',
    atlas = 'aws_luminous',
    pos = { x = 0, y = 0 },

    rarity = 2,
    cost = 6,

    blueprint_compat = true,

    calculate = function(self, card, context)
        if context.using_consumeable
            and context.consumeable
            and context.consumeable.ability
            and context.consumeable.ability.set == 'Planet' then

            -- Vanilla and most modded Planets store one hand in hand_type,
            -- multi-hand Planets (e.g. Cryptid) store a list in hand_types
            local consumeable = context.consumeable.ability.consumeable or {}
            local hands, seen = {}, {}
            local function add(hand)
                if type(hand) == 'string' and not seen[hand] and G.GAME.hands[hand] then
                    seen[hand] = true
                    hands[#hands + 1] = hand
                end
            end
            add(consumeable.hand_type)
            if type(consumeable.hand_types) == 'table' then
                for _, hand in ipairs(consumeable.hand_types) do
                    add(hand)
                end
            end
            if #hands == 0 then return end

            -- The Planet is still on screen here (its dissolve is queued after this
            -- context), so the extra level-up animates on the Planet, not on this Joker.
            -- Levels the hand directly rather than re-using the Planet, so no
            -- consumable contexts fire again
            local planet = context.consumeable
            return {
                message = localize('k_level_up_ex'),
                message_card = planet,
                func = function()
                    -- Small nudge so it's clear Luminous (or a Blueprint copy) caused it
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            card:juice_up(0.3, 0.4)
                            return true
                        end
                    }))
                    for _, hand in ipairs(hands) do
                        SMODS.smart_level_up_hand(planet, hand, nil, 1)
                    end
                    -- Clear the hand display afterwards, like a vanilla Planet does
                    update_hand_text(
                        { sound = 'button', volume = 0.7, pitch = 1.1, delay = 0 },
                        { mult = 0, chips = 0, handname = '', level = '' }
                    )
                end
            }
        end
    end
})
