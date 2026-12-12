game_scene=scene:extend({
	logo_x=16,
	go_time=0,
	shake=0,
	init=function(_ENV)
		log("_init Game")
		score.reset()
		global.friction=0.5
		player=santa()
		chunk()
		chunk.spawn(chunk.def[2],128)
		global.speed=0
		go_time=0
		shake=0
		logo_x=16
		music(1)
	end,

	update=function(_ENV)
		if(global.speed == 0 and btnp(1) and not player.is_dead) then
			global.speed = 1
		end
		if #snowball.pool == 0 and global.speed >= 1.2 and
		(score.distance%100 == 0 or score.points % 1000 == 0 or score.coins %50 == 0)
		-- start height: about 2 in 3 at y=80 (ground lane), the rest
		-- above; the warning then aims at santa. above speed 2, 1 in 3
		-- spawns are a burst: 2 balls (3 at max speed) that share one
		-- aim and lock, fired 0.3s apart (one held jump clears them)
		-- (same start y, so the burst moves and locks as one)
		then
			local y=mid(16,rnd(256),80)
			for i=0,speed>2.05 and rnd()<0.33 and (speed>2.45 and 2 or 1) or 0 do
				snowball({x=130,y=y,dl=i*0.3})
			end
		end
		logo_x-=speed
		chunk:each("update")
		entity:each("update")
		entity:each("animate")
		if not player.is_dead then
			snowball:each("detect",player,function(obj)
				player.is_dead = true
				player.ball = true
				global.speed = 0
				obj.spd = 0
				for i=1,8 do dust({
					x=obj.x+2,y=obj.y+2,
					sx=rnd(2)-1,sy=rnd(2)-1.5,
					clr=rnd{7,6,13},frames=8+rnd(6),
				}) end
			end)
		end
		-- no pickups after death (death anim still moves santa)
		if not player.is_dead then
			coin:each("detect",player,function(obj)
				obj:destroy()
				sfx(5)
				score.addcoin()
				for i=1,4 do
					obj:create_spark()
				end
			end)
			gift:each("detect",player,function(obj)
				point_label({value=obj.value,x=obj.x,y=obj.y-8})
				score.addpoints(obj.value)
				score.gifts+=1
				score.gift=max(score.gift,obj.value)
				obj:destroy()
				sfx(9)
			end)
		end
		score.adddistance()
		if shake>0 then
			shake-=1
			-- 2px, then 1px, last frame back to 0
			local a=(shake+3)\4
			camera(rnd{-a,a},player.y_offset+rnd{-a,a})
		end
		if player.is_dead and go_time == 0 then
			go_time = time()
			setmusicspeed(16)
			music(-1)
			sfx(10)
			-- snowball: 4f hit-stop, 1 white frame, then 8f shake
			-- wall: white frame only. pit: nothing
			if player.ball then
				global.hitstop=4
				shake=8
			end
			flash=player.ball or player.wall
		end
		if go_time > 0 and time()-go_time>=3 then
			log("game over")
			music_speed=16
			scene:load(game_over_scene)
		end
	end,

	-- called from _draw after the foreground snow: hud on top
	hud=function(_ENV)
		local locky = player.y_offset
		counterh(5,4+locky,strings.DISTANCE,score.getdistance())
		counterh(86,4+locky,strings.SCORE,score.getpoints(),48)
		counterh(42,4+locky,strings.COINS,score.getcoins(),1)
	end,

	draw=function(_ENV)
		local locky = player.y_offset
		-- coin sprites 1..8 at 7.5fps (old per-coin timer: every 4 frames)
		coin.frame=1+t()*7.5\1%8
		-- keep player last in the pool (drawn on top). this also makes
		-- santa update after the other entities, which matters on the
		-- death frame (santa sets speed=0 mid-pass), so the pool order
		-- is kept; the o(n) del is only skipped when already last
		local pool=entity.pool
		if(pool[#pool]!=player) add(pool,del(pool,player))
		-- best distance: a candy-cane pole with a flag, drawn behind
		-- the level so the ground hides its foot (map rows 0-2 are
		-- empty: the flag always shows). it crosses x=32, santa's
		-- start, the frame score.distance reaches the record. only
		-- drawn near the screen: d*8 wraps when d is far away
		local d=high_distance()-score.distance
		local x=32+d*8-score.steps
		if high_distance()>0 and d>-9 and d<16 then
			fillp(0xff00)
			rectfill(x,-16,x+1,127,0x78)
			fillp()
			print(strings.best[language()],x+2,17,7)
		end
		chunk:each("draw")
		entity:each("draw")
		if(logo_x > -128) then
			spr(128,logo_x,32+locky,12,3)
			spr(16,logo_x-8,56+locky,14,2)
		end
		if(flash) cls(7) flash=false
	end,
})
