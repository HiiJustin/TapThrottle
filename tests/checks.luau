local frames, cases = 0, 0
local function frame(dt, down, expected)
    key, disabled, written = down, false, nil
    tick(dt)
    frames += 1
    assert(written == expected and disabled == (expected ~= nil),
        string.format("frame %d expected %s got %s",frames,tostring(expected),tostring(written)))
end
local function start()
    player, seat, vehicle = "me","me","car"
    frame(1,false)
    cases += 1
end
for _,hz in {18, 20, 25, 30, 35, 40, 60, 90, 120, 144} do
    local dt = 1/hz
    for count=1,5 do
        start()
        local value
        for tap=1,count do
            if tap>1 then value = math.min(3,tap-1)*0.25 end
            for i=1,math.max(1,math.floor(hz*.065)) do frame(dt,true,value) end
            if tap<count then
                for i=1,math.max(1,math.floor(hz*.065)) do frame(dt,false) end
            end
        end
        for i=1,hz*3 do frame(dt,true,value) end
        frame(dt,false)
        frame(dt,true)
    end
end
for _,ms in {249,250,251,400} do
    start()
    frame(.02,true)
    frame(.05,false)
    frame((ms-50)/1000,true,if ms<=250 then .25 else nil)
end
for _,mode in {"passenger","foot","switch","missing"} do
    start()
    frame(.03,true)
    frame(.03,false)
    frame(.03,true,.25)
    if mode=="passenger" then seat="other"
    elseif mode=="foot" then vehicle=nil
    elseif mode=="missing" then player=nil
    else vehicle="other" end
    frame(.03,true)
    frame(.03,false)
    frame(.03,true,if mode=="switch" then .25 else nil)
end
print("PASS",cases,"sequences",frames,"frames")
