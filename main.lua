function love.load()
  -- Runs once when the game starts.
  player = {}
  bullets = {}
  enemies = {}
  bulletspeed = 300
  player.x=400
  player.y = 200
  player.hp = 100
  maxhp = 100
  x, y = 400, 300
  player.sprite = love.graphics.newImage("sprites/sprite.png")
  background = love.graphics.newImage("sprites/background.png")
  enemies.sprite = love.graphics.newImage("sprites/enemy.png")
  enemies.bigsprite = love.graphics.newImage("sprites/bigenemy.png")
  bullets.sprite = love.graphics.newImage("sprites/bullet.png")
  cursor = love.graphics.newImage("sprites/cursor.png")
  spawntimer = 3
  score = 0
  hpbar_fullwidth = 200
  hpbar_width = 200
  vulnertimer = 0.5
  paused = false

  shot = love.audio.newSource("sfx/shot.wav","static")
  shot:setVolume(0.1)
  hurt = love.audio.newSource("sfx/hurt.wav", "static")
  hurt:setVolume(0.1)
  soundtrack = love.audio.newSource("music/soundtrack.wav", "stream")
  soundtrack:setVolume(0.1)
  soundtrack:setLooping(true)
  soundtrack:play()

  cursor_angle = 0

end

function love.update(dt)
  if paused then
    return
  end
  -- Runs every frame. dt is the time since the last frame, in seconds.
  local speed = 150
  spawntimer = spawntimer - dt
  if spawntimer < 0 then
    bigenemychance = math.random(1,100)
    if bigenemychance > 10 then
      spawnenemy()
    else
      bigenemy = true
      spawnenemy()
    end
    spawntimer = 0.5
  end

  if love.keyboard.isDown("left") or love.keyboard.isDown("a") then player.x = player.x - speed * dt end
  if love.keyboard.isDown("right") or love.keyboard.isDown("d") then player.x = player.x + speed * dt end
  if love.keyboard.isDown("up") or love.keyboard.isDown("w") then player.y = player.y - speed * dt end
  if love.keyboard.isDown("down") or love.keyboard.isDown("s") then player.y = player.y + speed * dt end

  mousedx = love.mouse.getX() - player.x
  mousedy = love.mouse.getY() - player.y
  angle = math.atan2(mousedy, mousedx)

  dirbulletx = math.cos(angle)
  dirbullety = math.sin(angle)

  velocityx = dirbulletx * bulletspeed
  velocityy = dirbullety * bulletspeed

  for index, bullet in ipairs(bullets) do
    bullet.x = bullet.x + bullet.vx *dt
    bullet.y = bullet.y + bullet.vy *dt
  end

  for i = #bullets, 1, -1 do
    local bullet = bullets[i]
    if bullet.x <0 or bullet.x > love.graphics.getWidth() or bullet.y <0 or bullet.y > love.graphics.getHeight() then
      table.remove(bullets, i)
    end
    for j = #enemies, 1, -1 do
      local enemy = enemies[j]
      local dx = bullet.x - enemy.x
      local dy = bullet.y - enemy.y
      local distance = math.sqrt(dx^2 + dy^2)
      if distance < 20 then
        table.remove(enemies,j)
        table.remove(bullets,i)
        score = score+1
      end
    end
  end
  for index, enemy in ipairs(enemies) do
    enemdx = player.x - enemy.x
    enemdy = player.y -enemy.y
    distance = math.sqrt(enemdx^2 + enemdy^2)
    enemdirx = enemdx/distance
    enemdiry = enemdy/distance
    enemy.x = enemy.x + enemdirx * enemy.speed * dt
    enemy.y = enemy.y + enemdiry * enemy.speed * dt
    enemy.dir = math.atan2(enemdiry,enemdirx)

    if distance< 30 and vulnertimer < 0 then
      player.hp = player.hp-20
      hpbar_width = (player.hp/maxhp)*hpbar_fullwidth
      vulnertimer = 1
      love.audio.play(hurt)
      if player.hp < 0 or player.hp == 0 then
        game_end()
      end
    end
    vulnertimer = vulnertimer - dt

  end

  if player.hp > 75 then
    hpcolor = {0,1,0,1}
  elseif player.hp > 25 then
    hpcolor = {1,1,0,1}
  else
    hpcolor = {1,0,0,1}
  end

  cursor_angle = cursor_angle + 0.01
  if cursor_angle > 360 then
    cursor_angle = 0
  end
end

function love.draw()
  -- Runs every frame after update. Draw everything here.
  love.graphics.draw(background, 0,0, 0, 2,2,0,0)
  love.graphics.draw(player.sprite,player.x,player.y, angle, 3,3,8,8)
  love.graphics.print("Use the arrow keys to move, click to shoot", 10, 10)
  love.graphics.print(score,10,50,0,3,3)
  love.graphics.setColor(hpcolor)
  love.graphics.rectangle("fill",400,20,hpbar_width,30)
  love.graphics.setColor(0,0,0,1)
  love.graphics.rectangle("line", 400,20,200,30)
  love.graphics.setColor(1,1,1,1)
  for index, bullet in ipairs(bullets) do
    love.graphics.draw(bullets.sprite,bullet.x, bullet.y,bullet.dir,2,2,8,8)
  end
  for index, enemy in ipairs(enemies) do
    if isbig then
      love.graphics.draw(enemies.bigsprite,enemy.x,enemy.y,enemy.dir,3,3,16,16)
    else
      love.graphics.draw(enemies.sprite,enemy.x,enemy.y,enemy.dir,3,3,8,8)
    end
  end

  love.graphics.draw(cursor, love.mouse.getX(), love.mouse.getY(),cursor_angle, 3,3,16,16)
end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  end
end

function love.mousepressed(x, y, button, istouch, presses)
  local bullet ={
    x = player.x,
    y = player.y,
    vx= math.cos(angle)* bulletspeed,
    vy= math.sin(angle) * bulletspeed,
  }
  if button == 1 then
    table.insert(bullets, bullet)
    bullet.dir = math.atan2(bullet.vy,bullet.vx)
    love.audio.play(shot)
  end
end

function spawnenemy()
  if bigenemy then
    enemy = {
      isbig = true,
      x= math.random(0,800),
      y = math.random(0,600),
      speed = 150,
      health = 200
    }
    bigenemy = false
  else
    enemy = {
      isbig = false,
      x= math.random(0,800),
      y = math.random(0,600),
      speed = 100,
      health = 100,
    }
  end
  table.insert(enemies,enemy)
end

function game_end()
  paused = true
  love.graphics.setColor(0,0,0,1)
  love.graphics.rectangle("fill", 0,0,800,600)
  love.graphics.print("!GAME OVER!", 400, 300,0,5,5)
end

