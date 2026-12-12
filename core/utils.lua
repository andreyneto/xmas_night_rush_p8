cartdata("xmas_nigth_rush_f")
debug=false
global=_ENV
noop=function()end

languages={
	{"EN",11},
	{"BR",9},
}

flags={
	floor=0,
	ceiling=1,
	snow=2,
	slip=3,
}

function language()
	return dget(0) == 0 and 1 or dget(0)
end
function high_score() return dget(1) end
function high_distance() return dget(2) end
function high_coins() return dget(3) end
function total_coins() return {dget(4),dget(5)} end
-- slot 6: unlocked achievements (bit i = achievement_list[i]), 7: runs played
function unlocked() return dget(6) end
function runs() return dget(7) end
			
strings={
	achievements={"achievements", "conquistas"},
	language={"language", "idioma"},
	high_scores={"high scores", "recordes"},
	start_game={"start game", "comecar"},
	
	score={"score", "pontos"},
	coins={"coins", "moedas"},
	distance={"distance", "distancia"},
	
	SCORE={"SCORE", "PONTOS"},
	COINS={"COINS", "MOEDAS"},
	DISTANCE={"DISTANCE", "DISTANCIA"},

	back={"back", "voltar"},
	menu={"main menu", "menu"},
	play_again={"play again", "jogar novamente"},

	new_high_score={"new high score","novo recorde"},
	-- \#8: red background, the flag of the best-distance pole
	best={"\#8BEST","\#8RECORDE"},
	game_over={"game over","valeu natalina"},
	achievement_unlocked={"ACHIEVEMENT UNLOCKED","CONQUISTA DESBLOQUEADA"}
}

-- name en, name pt, goal en, goal pt, stat, target
-- names fit the badge (22 chars), goals fit the list (28 chars)
-- stats are built in achievement_manager:update. append only:
-- the position is the saved bit
achievement_list={
	split"sleigh ride,passeio de treno,run 100m,corra 100m,d,100",
	split"long night,noite longa,run 500m,corra 500m,d,500",
	split"around the world,volta ao mundo,run 1500m,corra 1500m,d,1500",
	split"pocket money,trocados,50 coins in one run,50 moedas numa corrida,c,50",
	split"golden sack,saco de ouro,300 coins in one run,300 moedas numa corrida,c,300",
	split"nice list,lista dos bonzinhos,1000 points in one run,1000 pontos numa corrida,p,1000",
	split"busy elf,elfo ocupado,10 gifts in one run,10 presentes numa corrida,g,10",
	split"golden gift,presente de ouro,grab a 1000 gift,pegue um presente de 1000,b,1000",
	split"reindeer speed,velocidade de rena,reach top speed,chegue na velocidade maxima,s,2.45",
	split"brain freeze,cabeca congelada,get hit by a snowball,leve uma bolada de neve,h,1",
	split"piggy bank,cofrinho,1000 coins in total,1000 moedas no total,t,1000",
	split"stubborn elf,elfo teimoso,play 25 runs,jogue 25 corridas,r,25",
}

function log(str, override)
	if (debug) printh(time()..": "..str, "log", override)
end

function printc(str,y,clr,s)
	local x=64-(#str*4)/2
	if(s) then prints(str,x,y,clr) else print(str,x,y,clr) end
end

function prints(str,x,y,clr)
	print(str,x+1,y+1,0)
	print(str,x,y,clr)
end

function fill_number(number, limit)
    local numberString = "" .. number
	
    while #numberString < (limit or 5) do
        numberString = "0" .. numberString
    end

    return numberString
end

function pad(str,len,char)
	char=char or "."
	if (#str>=len) return str
	return pad(str, len-1, char)..char
end