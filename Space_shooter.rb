require 'gosu'

# Player's spaceship
class Player
  attr_reader :x, :y

  def initialize(window)
    @image = Gosu::Image.new("spaceship.png")
    @x = 320
    @y = 1100
    @speed_x = 8
    @speed_y = 6
    @window = window
    @integrity = 100.0
    @has_shield = false
    @shield_image = Gosu::Image.new("shield_effect.png")  
  end

  def integrity
    @integrity
  end

  def reduce_integrity(amount)
    @integrity -= amount
    @integrity = 0 if @integrity < 0
  end

  def destroyed?
    @integrity <= 0
  end

  def move_left
    @x -= @speed_x if @x > 0
  end

  def move_right
    @x += @speed_x if @x < @window.width - @image.width
  end

  def move_up
    @y -= @speed_y if @y > 1000
  end

  def move_down
    @y += @speed_y if @y < @window.height - @image.height
  end

  def draw
    @image.draw(@x, @y, 1)
    if @has_shield
      shield_x = @x + (@image.width - @shield_image.width) / 2 + 165
      shield_y = @y + (@image.height - @shield_image.height) / 2 + 170
      @shield_image.draw(shield_x, shield_y, 0, 0.3, 0.3)
    end
  end

  def increase_integrity(amount)
    @integrity += amount
    @integrity = 100 if @integrity > 100
  end

  def activate_shield
    @has_shield = true
  end

  def shield_active?
    @has_shield
  end

  def consume_shield
    @has_shield = false
  end

end

# Player's Bullet
class Bullet
  attr_reader :x, :y

  SPEED = 15

  def initialize(x, y)
    @image = Gosu::Image.new("bullet.png")
    @x = x
    @y = y
  end

  def move
    @y -= SPEED
  end

  def draw
    @image.draw(@x, @y, 1)
  end

  def off_screen?
    @y < -@image.height
  end
end

# Enemy's Bullet
class EnemyBullet
  SPEED = 6
  attr_reader :x, :y

  def initialize(x, y)
    @image = Gosu::Image.new("enemy_bullet.png")
    @x = x
    @y = y
  end

  def move
    @y += SPEED
  end

  def draw
    @image.draw(@x, @y, 1)
  end

  def off_screen?(window)
    @y > window.height
  end
end

# Enemy's Spaceship
class Enemy
  attr_reader :x, :y

  SPEED = 2

  def initialize(window)
    @image = Gosu::Image.new("enemy.png")
    @x = rand(window.width - @image.width)
    @y = -@image.height
    @last_shot_time = Gosu.milliseconds
    @shot_delay = rand(1500..4000)

  end

  def move
    @y += SPEED
  end

  def draw
    @image.draw(@x, @y, 1)
  end

  def shoot(enemy_bullets)
    current_time = Gosu.milliseconds
    if @y >= 0 && (current_time - @last_shot_time > @shot_delay)
      bullet_x = @x + @image.width / 2 - 9
      bullet_y = @y + @image.height
      enemy_bullets << EnemyBullet.new(bullet_x, bullet_y)
      @last_shot_time = current_time
    end
  end

  def off_screen?(window)
    @y > window.height
  end
end

# Explosion effect
class Explosion
  FRAME_WIDTH = 341
  FRAME_HEIGHT = 383
  FRAME_COUNT = 3
  FRAME_DURATION = 5

  def initialize(x, y, scale = 0.5)
    @x = x
    @y = y
    @scale = scale
    @sprite = Gosu::Image.load_tiles("explosion.png", FRAME_WIDTH, FRAME_HEIGHT, retro: true)
    @current_frame = 0
    @frame_timer = 0
    @done = false
  end

  def update
    return if @done

    @frame_timer += 1
    if @frame_timer >= FRAME_DURATION
      @frame_timer = 0
      @current_frame += 1
      @done = true if @current_frame >= FRAME_COUNT
    end
  end

  def draw
    return if @done
    @sprite[@current_frame].draw(@x, @y, 2, @scale, @scale)
  end

  def finished?
    @done
  end
end

# Floating text effect
class FloatingText
  DURATION = 60  

  def initialize(text, x, y, font)
    @text = text
    @x = x
    @y = y
    @timer = DURATION
    @font = font
  end

  def update
    @y -= 0.5 
    @timer -= 1
  end

  def draw
    alpha = (@timer.to_f / DURATION * 255).to_i
    color = Gosu::Color.rgba(255, 255, 255, alpha)
    @font.draw_text(@text, @x, @y, 10, 0.5, 0.5, color)
  end

  def expired?
    @timer <= 0
  end
end

# Buff
class Buff
  attr_reader :x, :y, :type

  SPEED = 4

  def initialize(x, y)
    @type = ([:heal] * 4 + [:shield] * 4 + [:infinite_ammo] * 1 + [:explosive_shot] * 1).sample
    @image = Gosu::Image.new("#{type}.png")
    @x = x
    @y = y
  end

  def move
    @y += SPEED
  end

  def draw
    @image.draw(@x, @y, 1)
  end

  def off_screen?(window)
    @y > window.height
  end
end

# Missiles
class ExplosiveMissile
  attr_reader :x, :y

  SPEED = 12

  def initialize(x, y)
    @image = Gosu::Image.new("missile.png")  
    @x = x
    @y = y
  end

  def move
    @y -= SPEED
  end

  def draw
    @image.draw(@x, @y, 1, 0.1, 0.1)
  end

  def off_screen?
    @y < -@image.height
  end
end

# Big Explosion
class ExplosionBig
  FRAME_WIDTH = 270
  FRAME_HEIGHT = 215
  FRAME_COUNT = 5
  FRAME_DURATION = 5

  def initialize(window, x, y, scale = 2.0)
    @x = x
    @y = y
    @scale = scale
    @sprite = Gosu::Image.load_tiles("explosion_big.png", FRAME_WIDTH, FRAME_HEIGHT, retro:true)
    @current_frame = 0
    @frame_timer = 0
    @done = false
  end

  def update
    return if @done
    @frame_timer += 1
    if @frame_timer >= FRAME_DURATION
      @frame_timer = 0
      @current_frame += 1
      @done = true if @current_frame >= FRAME_COUNT
    end
  end

  def draw
    return if @done
    frame = @sprite[@current_frame]
    frame.draw(@x - frame.width * @scale / 2, @y - frame.height * @scale / 2, 2, @scale, @scale)
  end

  def finished?
    @done
  end
end

# Main game window
class GameWindow < Gosu::Window
  def initialize
    super 1280, 1920
    self.caption = "Ruby Space Shooter"
    @state = :menu
    @background = Gosu::Image.new("background.png", tileable: true)
    @player = Player.new(self)
    @bullets = []
    @enemy_bullets = []
    @last_shot_time = 0
    @shoot_delay_normal = 300
    @background_y = 0
    @enemies = []
    @enemy_spawn_timer = 0
    @spawn_min = 120
    @spawn_max = 240
    @next_spawn_time = rand(@spawn_min..@spawn_max)
    @explosions = []
    @font = Gosu::Font.new(64, name: "Audiowide-Regular.ttf")
    @score = 0
    @floating_texts = []
    @combo_count = 0
    @spawn_level = 0
    @buffs = []
    @flash_timer = 0
    @flash_color = nil
    @survival_frames = 0
    @ammo = 10
    @ammo_max = 20
    @ammo_reload_timer = 0
    @infinite_ammo_timer = 0
    @shoot_delay_fast = 100
    @shoot_delay = @shoot_delay_normal
    @explosive_active = false
    @explosive_timer = 0
    @explosive_shots_left = 0
    @shoot_sound = Gosu::Sample.new("shoot.wav")
    @missile_sound = Gosu::Sample.new("missile.wav")
    @explosion_sound = Gosu::Sample.new("explosion.wav")
    @explosion_big_sound = Gosu::Sample.new("explosion_big.wav")
    @heal_sound = Gosu::Sample.new("heal.wav")
    @shield_sound = Gosu::Sample.new("shield.wav")
    @damage_sound = Gosu::Sample.new("damage.wav")
    @shield_block_sound = Gosu::Sample.new("shield_block.wav")
    @bgm = Gosu::Song.new("background_music.wav")
    @bgm.volume = 1.0
  end

  def button_down(id)
    if @state == :menu
      @state = :playing if id == Gosu::KB_RETURN
      return
    end

    if @state == :playing && id == Gosu::KB_ESCAPE
      @state = :paused
      return
    end

    if @state == :paused && id == Gosu::KB_ESCAPE
      @state = :playing
      return
    end
  end



  # Restart game
  def restart_game
    @player = Player.new(self)
    @bullets.clear
    @enemy_bullets.clear
    @enemies.clear
    @explosions.clear
    @enemy_spawn_timer = 0
    @spawn_level = 0
    @spawn_min = 120
    @spawn_max = 240
    @next_spawn_time = rand(@spawn_min..@spawn_max)
    @background_y = 0
    @last_shot_time = 0
    @score = 0
    @buffs.clear
    @flash_timer = 0
    @flash_color = nil
    @survival_frames = 0
    @ammo = 10
    @ammo_reload_timer = 0
    @infinite_ammo_timer = 0
    @shoot_delay = @shoot_delay_normal
    @explosive_active = false
    @explosive_timer = 0
    @explosive_shots_left = 0
    @state = :playing 
  end

  # Gradient border
  def draw_border_gradient(color)
    0.upto(100) do |i|
      alpha = ((100 - i).to_f / 100 * 150).to_i
      fade_color = Gosu::Color.rgba(color.red, color.green, color.blue, alpha)

      Gosu.draw_rect(i, 0, 1, height, fade_color, 10) # Left
      Gosu.draw_rect(width - 1 - i, 0, 1, height, fade_color, 10) # Right
      Gosu.draw_rect(0, i, width, 1, fade_color, 10) # Top
      Gosu.draw_rect(0, height - 1 - i, width, 1, fade_color, 10) # Bottom
    end
  end

  # AOE Explosion
  def explode_aoe(x, y, exclude_enemy)
    radius = 350
    destroyed = 0
    @enemies.reject! do |enemy|
      next false if enemy == exclude_enemy
      if Gosu.distance(enemy.x + 48, enemy.y + 48, x, y) < radius
        @explosions << Explosion.new(enemy.x, enemy.y)
        @score += 100
        destroyed += 1
        @floating_texts << FloatingText.new("+100 Pts", enemy.x, enemy.y - 10, @font)
        true
      else
        false
      end
    end
    @combo_count += destroyed
  end



  def update
    case @state
    when :menu
      return
    when :paused
      return
    when :game_over
      restart_game if Gosu.button_down?(Gosu::KB_RETURN)
      return 
    when :playing
      # Check if game is over
      if @state == :game_over
        restart_game if Gosu.button_down?(Gosu::KB_RETURN)
        return
      end

      # Movement
      @player.move_left if Gosu.button_down? Gosu::KB_LEFT
      @player.move_right if Gosu.button_down? Gosu::KB_RIGHT
      @player.move_up if Gosu.button_down? Gosu::KB_UP
      @player.move_down if Gosu.button_down? Gosu::KB_DOWN

      # Shooting
      current_time = Gosu.milliseconds
      holding_space = Gosu.button_down?(Gosu::KB_SPACE)
      can_autofire = @infinite_ammo_timer > 0 && !@explosive_active
      if ((can_autofire || holding_space) && (current_time - @last_shot_time > @shoot_delay) && (@ammo > 0 || @infinite_ammo_timer > 0))
        bullet_x = @player.x + 58
        bullet_y = @player.y - 23
        @ammo -= 1 if @infinite_ammo_timer <= 0
        if @explosive_active
          @bullets << ExplosiveMissile.new(bullet_x, bullet_y)
          @explosive_shots_left -= 1
          @missile_sound.play
        else
          @bullets << Bullet.new(bullet_x, bullet_y)
          @shoot_sound.play
        end
        @last_shot_time = current_time
      end

      # Background scroll speed
      if Gosu.button_down?(Gosu::KB_UP) && (Gosu.button_down?(Gosu::KB_LEFT) || Gosu.button_down?(Gosu::KB_RIGHT))
        @scroll_speed = 4
      elsif Gosu.button_down?(Gosu::KB_DOWN) && (Gosu.button_down?(Gosu::KB_LEFT) || Gosu.button_down?(Gosu::KB_RIGHT))
        @scroll_speed = 2
      elsif Gosu.button_down? Gosu::KB_UP
        @scroll_speed = 5
      elsif Gosu.button_down? Gosu::KB_DOWN
        @scroll_speed = 1
      else
        @scroll_speed = 3
      end

      @background_y += @scroll_speed
      @background_y = 0 if @background_y >= 1920

      # Update bullets
      @bullets.each(&:move)
      @bullets.reject!(&:off_screen?)
      @enemy_bullets.each(&:move)
      @enemy_bullets.reject! { |b| b.off_screen?(self) }

      # Spawn enemies
      @enemy_spawn_timer += 1
      if @enemy_spawn_timer > @next_spawn_time
        @enemies << Enemy.new(self)
        @enemy_spawn_timer = 0
        @next_spawn_time = rand(@spawn_min..@spawn_max)
      end

      # Move & shoot enemies
      @enemies.reject! do |enemy|
        if enemy.off_screen?(self)
          @player.reduce_integrity(5)
          @combo_count = 0
          @flash_timer = 10
          @flash_color = Gosu::Color::RED
          true
        else
          enemy.move
          enemy.shoot(@enemy_bullets)
          false
        end
      end



      # Collision: player bullet hits enemy
      @bullets.each do |bullet|
        @enemies.each do |enemy|
          if Gosu.distance(bullet.x + 6, bullet.y, enemy.x + 48, enemy.y + 48) < 48
            if bullet.is_a?(ExplosiveMissile)
              @explosion_big_sound.play
              @explosions << ExplosionBig.new(self, enemy.x + 48, enemy.y + 48)
              explode_aoe(enemy.x + 48, enemy.y + 48, enemy)
              bonus = 100 + (@combo_count) * 10
              @score += bonus
              @floating_texts << FloatingText.new("+#{bonus} Pts", enemy.x, enemy.y - 10, @font)
              @enemies.delete(enemy)
            else
              @explosion_sound.play
              @explosions << Explosion.new(enemy.x, enemy.y)
              bonus = 100 + (@combo_count) * 10
              @score += bonus
              @floating_texts << FloatingText.new("+#{bonus} Pts", enemy.x, enemy.y - 10, @font)
              @enemies.delete(enemy)
            end

            @buffs << Buff.new(enemy.x + 16, enemy.y + 16) if rand < 0.5

            @combo_count += 1

            if @score >= (@spawn_level + 1) * 1000
              @spawn_level += 1
              @spawn_min = [40, @spawn_min - 20].max
              @spawn_max = [80, @spawn_max - 40].max
            end

            @bullets.delete(bullet)
            break
          end
        end
      end

      # Collision: enemy bullet hits player
      @enemy_bullets.each do |bullet|
        if Gosu.distance(bullet.x, bullet.y, @player.x + 64, @player.y + 64) < 70
          if @player.shield_active?
            @shield_block_sound.play
            @player.consume_shield
            @floating_texts << FloatingText.new("Shield Blocked!", @player.x + 20, @player.y - 30, @font)
          else
            @player.reduce_integrity(20)
            @flash_timer = 10
            @flash_color = Gosu::Color::RED
            @combo_count = 0
            @damage_sound.play
          end
          @explosions << Explosion.new(bullet.x - 16, bullet.y, 0.15)
          @enemy_bullets.delete(bullet)
          break
        end
      end

      # Collision: buffs hit player
      @buffs.each do |buff|
        if Gosu.distance(buff.x, buff.y, @player.x + 64, @player.y + 64) < 60
          case buff.type
          when :heal
            @heal_sound.play
            @player.increase_integrity(20)
            @flash_timer = 10
            @flash_color = Gosu::Color::GREEN
            @floating_texts << FloatingText.new("Healed +20%", @player.x + 30, @player.y - 40, @font)
          when :shield
            @shield_sound.play
            @player.activate_shield
            @flash_timer = 10
            @flash_color = Gosu::Color::BLUE
            @floating_texts << FloatingText.new("Shielded", @player.x + 30, @player.y - 40, @font)
          when :infinite_ammo
            @infinite_ammo_timer = 300  
            @shoot_delay = @shoot_delay_fast
            @floating_texts << FloatingText.new("Infinite Ammo!", @player.x + 40, @player.y - 40, @font)
            @flash_timer = 10
            @flash_color = Gosu::Color::FUCHSIA
          when :explosive_shot
            @explosive_active = true
            @explosive_timer = 600  
            @explosive_shots_left = 5
            @flash_timer = 10
            @flash_color = Gosu::Color::YELLOW
            @floating_texts << FloatingText.new("Explosive Shot!", @player.x + 30, @player.y - 40, @font)
          end
          @buffs.delete(buff)
          break
        end
      end

      #Reload ammo
      @ammo_reload_timer += 1 if @state == :playing
      if @ammo_reload_timer >= 120
        @ammo += 1 if @ammo < @ammo_max
        @ammo_reload_timer = 0
      end

      # Update explosions
      @explosions.each(&:update)
      @floating_texts.each(&:update)
      @floating_texts.reject!(&:expired?)
      @explosions.reject!(&:finished?)
      
      # Flash timer
      @flash_timer -= 1 if @flash_timer > 0

      # Draw buff
      @buffs.each(&:move)
      @buffs.reject! { |buff| buff.off_screen?(self) }

      # Timer
      @survival_frames += 1 if @state == :playing

      # Infinite ammo timer
      if @infinite_ammo_timer > 0
        @infinite_ammo_timer -= 1
        if @infinite_ammo_timer == 0
          @shoot_delay = @shoot_delay_normal
        end
      end

      # Explosive shot timer
      if @explosive_active
        @explosive_timer -= 1
        if @explosive_timer <= 0 || @explosive_shots_left <= 0
          @explosive_active = false
        end
      end

      # Check if player is destroyed
      @state = :game_over if @player.destroyed?
    end

    # Theme song playing
    if @state == :playing
      @bgm.play(true) unless @bgm.playing?
    else
      @bgm.stop if @bgm.playing?
    end

  end
    
  def draw
    
    @background.draw(0, @background_y - 1920, 0)
    @background.draw(0, @background_y, 0)

    case @state
    when :menu
      draw_border_gradient(Gosu::Color::BLACK)
      @font.draw_text("SPACE SHOOTER", 10, 50, 10, 2.5, 2.5, Gosu::Color::RED)
      @font.draw_text("Press ENTER to Start", 150, 800, 10, 1.5, 1.5, Gosu::Color::WHITE)
      Gosu.draw_rect(width / 2 - 100, height / 2 + 50, 200, 80, Gosu::Color::GRAY, 9)
      @font.draw_text("Exit", width / 2 - 85, height / 2 + 42, 10, 1.5, 1.5, Gosu::Color::BLACK)
    when :paused
      @font.draw_text("PAUSED", width / 2 - 230, height / 2 - 100, 10, 2.0, 2.0, Gosu::Color::RED)
      @font.draw_text("Press ESC to Resume", width / 2 - 350, height / 2 + 50, 10, 1.2, 1.2, Gosu::Color::WHITE)
      Gosu.draw_rect(width / 2 - 275, height / 2 + 155, 600, 80, Gosu::Color::GRAY, 9)
      @font.draw_text("Exit to Menu", width / 2 - 250, height / 2 + 150, 10, 1.5, 1.5, Gosu::Color::BLACK)
    when :playing, :game_over
      @player.draw

      if @infinite_ammo_timer > 0
        text = "∞ Ammo: #{@infinite_ammo_timer / 60}s"
        @font.draw_text(text, @player.x - 20, @player.y - 20, 5, 0.5, 0.5, Gosu::Color::FUCHSIA)
      end

      @bullets.each(&:draw)
      @enemy_bullets.each(&:draw)
      @enemies.each(&:draw)
      @explosions.each(&:draw)
      @floating_texts.each(&:draw)
      @buffs.each(&:draw)
      @font.draw_text("Integrity: #{@player.integrity.to_i}%", 20, 20, 5, 1.0, 1.0, Gosu::Color.argb(255, 232, 214, 30))
      @font.draw_text("Score: #{@score}", 850, 20, 5, 1.0, 1.0, Gosu::Color::RED)
      @font.draw_text("Survived: #{@survival_frames / 60}s", 850, 90, 5, 1.0, 1.0, Gosu::Color.rgb(192, 192, 192))
      draw_border_gradient(@flash_color) if @flash_timer > 0


      @font.draw_text("COMBO x#{@combo_count}", 20, 100, 5, 1.2, 1.2, Gosu::Color::CYAN)


      if @infinite_ammo_timer <= 0 && !@explosive_active
        ammo_text = "Ammo: #{@ammo}"
        ammo_x = @player.x
        ammo_y = @player.y + 110
        color = @ammo == 0 ? Gosu::Color::RED : Gosu::Color::AQUA
        @font.draw_text(ammo_text, ammo_x, ammo_y, 5, 0.5, 0.5, color)
      end

      if @explosive_active
        missile_text = "Missiles: #{@explosive_shots_left}"
        missile_x = @player.x
        missile_y = @player.y + 120
        color = Gosu::Color::YELLOW
        @font.draw_text(missile_text, missile_x, missile_y, 5, 0.5, 0.5, color)
      end

      if @state == :game_over
        @font.draw_text("GAME OVER", width / 2 - 340, height / 2 - 120, 10, 2.0, 2.0, Gosu::Color::RED)
        @font.draw_text("Press ENTER to restart", width / 2 - 500, height / 2, 10, 1.5, 1.5, Gosu::Color::WHITE)
        Gosu.draw_rect(width / 2 - 275, height / 2 + 155, 600, 80, Gosu::Color::GRAY, 9)
        @font.draw_text("Exit to Menu", width / 2 - 250, height / 2 + 150, 10, 1.5, 1.5, Gosu::Color::BLACK)
      end
    end
  end

  def button_up(id)
    if @state == :menu && id == Gosu::MS_LEFT
      if mouse_x.between?(width / 2 - 100, width / 2 + 100) && mouse_y.between?(height / 2 + 50, height / 2 + 130)
        close
      end
    elsif @state == :paused && id == Gosu::MS_LEFT
      if mouse_x.between?(width / 2 - 275, width / 2 + 325) && mouse_y.between?(height / 2 + 155, height / 2 + 235)
        @state = :menu
      end
    elsif @state == :game_over && id == Gosu::MS_LEFT
      if mouse_x.between?(width / 2 - 275, width / 2 + 325) && mouse_y.between?(height / 2 + 155, height / 2 + 235)
        @state = :menu
      end
    end
  end

end

window = GameWindow.new
window.show
