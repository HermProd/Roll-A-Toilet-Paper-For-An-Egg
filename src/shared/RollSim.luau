-- The roll's movement, worked out step by step the same way on the server (which decides the real
-- distance and rewards) and on every player's screen (which only draws it). Nothing about it is random:
-- the same launch speed and roll always give the same run, so the server never has to trust a player.
--
-- Rolling lays the paper down on the track, so the paper left = paper length - distance. When it runs
-- out, only the cardboard tube is left and it scrapes to a stop fast.
local RollSim = {}

RollSim.Step = 1 / 60

-- opts: { Speed, PaperLength, Friction, Drag, TubeFriction, TubeDrag, MaxDistance (the end wall) }
-- Returns { X = { positions per step }, Distance, Duration, PaperOutAt (distance, or nil) }
function RollSim.Run(opts)
	local dt = RollSim.Step
	local x, v = 0, math.max(0, opts.Speed)
	local positions = { 0 }
	local paperOutAt = nil
	local steps = 0
	while v > 0 and steps < 60 * 60 do
		local onPaper = x < opts.PaperLength
		local friction = onPaper and opts.Friction or opts.TubeFriction
		local drag = onPaper and opts.Drag or opts.TubeDrag
		v = math.max(0, v - (friction + drag * v) * dt)
		x += v * dt
		if opts.MaxDistance and x >= opts.MaxDistance then
			x, v = opts.MaxDistance, 0 -- (bonk: the end wall)
		end
		if onPaper and x >= opts.PaperLength then
			paperOutAt = opts.PaperLength
		end
		steps += 1
		positions[steps + 1] = x
	end
	return { X = positions, Distance = x, Duration = steps * dt, PaperOutAt = paperOutAt }
end

-- Position and speed `t` seconds into a run
function RollSim.At(run, t)
	local f = math.clamp(t / RollSim.Step, 0, #run.X - 1)
	local i = math.floor(f)
	local a, b = run.X[i + 1], run.X[math.min(i + 2, #run.X)]
	local x = a + (b - a) * (f - i)
	return x, (b - a) / RollSim.Step
end

-- How big the roll is when `x` studs of its paper are used up (the paper is a spiral: area shrinks evenly)
function RollSim.Radius(x, paperLength, rollRadius, tubeRadius)
	local left = math.clamp(1 - x / paperLength, 0, 1)
	return math.sqrt(tubeRadius * tubeRadius + (rollRadius * rollRadius - tubeRadius * tubeRadius) * left)
end


-- The full settings for a run with this launch speed, from Config (server and players use the same)
function RollSim.Options(config, speed, paperLength)
	return {
		Speed = speed,
		PaperLength = paperLength or config.PaperLength,
		Friction = config.Friction,
		Drag = config.Drag,
		TubeFriction = config.TubeFriction,
		TubeDrag = config.TubeDrag,
		MaxDistance = config.TrackLength,
	}
end

return RollSim
