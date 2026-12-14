function love.load()
  -- Runs once when the game starts.
  player = {}
  bullets = {}
  enemies = {}
  bulletspeed = 300
  player.x=400
  player.y = 200
  x, y = 400, 300
  player.sprite = love.graphics.newImage("sprites/sprite.png")
  background = love.graphics.newImage("sprites/background.png")
  spawntimer = 3
  score = 0
end

function love.update(dt)
  -- Runs every frame. dt is the time since the last frame, in seconds.
  local speed = 150
  spawntimer = spawntimer - dt
  if spawntimer < 0 then
    spawnenemy()
    spawntimer = 1
  end

  if love.keyboard.isDown("left") then player.x = player.x - speed * dt end
  if love.keyboard.isDown("right") then player.x = player.x + speed * dt end
  if love.keyboard.isDown("up") then player.y = player.y - speed * dt end
  if love.keyboard.isDown("down") then player.y = player.y + speed * dt end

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
  end
end

function love.draw()
  -- Runs every frame after update. Draw everything here.
  love.graphics.draw(background, 0,0, 0, 2,2,0,0)
  love.graphics.draw(player.sprite,player.x,player.y, angle, 3,3,8,8)
  love.graphics.print("Use the arrow keys to move, click to shoot", 10, 10)
  love.graphics.print(score,10,50,0,3,3)
  for index, bullet in ipairs(bullets) do
    love.graphics.circle("fill",bullet.x, bullet.y, 5)
  end
  for index, enemy in ipairs(enemies) do
    love.graphics.circle("fill",enemy.x,enemy.y,15)
  end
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
  end
end

function spawnenemy()
  enemy = {
    x= math.random(0,800),
    y = math.random(0,600),
    speed = 100,
    health = 100,
  }
  table.insert(enemies,enemy)
end
