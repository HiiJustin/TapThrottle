-- Tap Throttle for VISE Luau. No changes to VODKA required.
local diagnostics = false
local sampleAt = 0
local accepted = nil
local carAccel = vise.joaat("INPUT_VEH_CAR_ACCELERATE")
vise.log("TapThrottle preview ready")
local accel = vise.joaat("INPUT_VEH_ACCELERATE")
local taps, elapsed, wasDown = 0, 1, false
local car = nil
local function reset()
    taps, elapsed, wasDown, car = 0, 1, false, nil
end
vise.on_tick(function(dt)
    elapsed += dt
    local down = vise.input.is_down("W")
    if not down then
        sampleAt = 0
        accepted = nil
        wasDown = false
        if elapsed > 0.25 then reset() end
        return
    end
    local ped = vise.native.call("PLAYER::PLAYER_PED_ID", "->h")
    if not vise.native.handle_valid(ped) then reset() return end
    local veh = vise.native.call("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", ped, false)
    if not vise.native.handle_valid(veh) then reset() return end
    local driver = vise.native.call("VEHICLE::GET_PED_IN_VEHICLE_SEAT", "h,i32->h", veh, -1)
    if driver ~= ped then reset() return end
    if car ~= veh then reset() car = veh end
    if not wasDown then
        sampleAt = 0
        accepted = nil
        taps = elapsed <= 0.25 and math.min(4, taps + 1) or 1
        elapsed = 0
    end
    wasDown = true
    if diagnostics and elapsed >= sampleAt then
        sampleAt += 0.50
        local ok, msg = pcall(function()
            local read = vise.native.call("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, accel)
            local carRead = vise.native.call("PAD::GET_CONTROL_NORMAL", "i32,u32->f32", 0, carAccel)
            local speed = vise.native.call("ENTITY::GET_ENTITY_SPEED", "h->f32", veh)
            return string.format("taps=%d hold=%.2f priorSet=%s generic=%.3f car=%.3f speed_mps=%.2f",
                taps, elapsed, tostring(accepted), read, carRead, speed)
        end)
        vise.log("TapThrottle " .. tostring(msg))
        if not ok then diagnostics = false end
    end
    if taps == 1 then return end
    local pressure = (taps - 1) * 0.25
    vise.native.call("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, accel, true)
    accepted = vise.native.call("PAD::SET_CONTROL_VALUE_NEXT_FRAME", "i32,u32,f32->b", 0, accel, pressure)
end)
