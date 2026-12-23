-- Concatenate this harness, TapThrottle.luau and checks.luau in that order.
local tick, key, vehicle, seat, player, written, disabled
local function native(name, sig, ...)
    local a,b,c = ...
    if name == "PLAYER::PLAYER_PED_ID" then return player end
    if name == "PED::GET_VEHICLE_PED_IS_USING" then return vehicle end
    if name == "VEHICLE::GET_PED_IN_VEHICLE_SEAT" then assert(b == -1) return seat end
    if name == "PAD::DISABLE_CONTROL_ACTION" then
        assert(a == 0 and b == "INPUT_VEH_ACCELERATE" and c == true)
        disabled = true
        return
    end
    if name == "PAD::SET_CONTROL_VALUE_NEXT_FRAME" then
        assert(disabled and a == 0 and b == "INPUT_VEH_ACCELERATE")
        written = c
        return true
    end
    if name == "PAD::GET_CONTROL_NORMAL" or name == "ENTITY::GET_ENTITY_SPEED" then return 0 end
    error(name)
end
local vise = {
    native = {call = native, handle_valid = function(h) return h ~= nil end},
    input = {is_down = function(k) assert(k == "W") return key end},
    on_tick = function(f) tick = f end,
    joaat = function(s) return s end,
    log = function(msg) assert(not string.find(msg,"error")) end,
}

