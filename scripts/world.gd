extends Node2D

const WORLD_SIZE := Vector2(2400, 1600)

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color("#567b4b"))
    # Sentier sinueux
    var path := PackedVector2Array([
        Vector2(0, 800), Vector2(400, 760), Vector2(800, 900),
        Vector2(1200, 820), Vector2(1600, 680), Vector2(2000, 730),
        Vector2(2400, 620)
    ])
    for i in range(path.size() - 1):
        draw_line(path[i], path[i + 1], Color("#b99a68"), 105.0, true)
        draw_line(path[i], path[i + 1], Color("#d0b17d"), 82.0, true)
    # Arbres décoratifs déterministes
    for x in range(100, 2350, 170):
        for y in range(100, 1500, 155):
            var offset := Vector2(float((x * 7 + y * 3) % 65), float((x * 2 + y * 5) % 55))
            var p := Vector2(x, y) + offset
            if abs(p.y - (800.0 - p.x * 0.06)) > 115.0:
                draw_circle(p + Vector2(5, 10), 27, Color("#314c32"))
                draw_circle(p, 28, Color("#285a38"))
                draw_circle(p + Vector2(-7, -7), 17, Color("#3e7544"))
    # Clairière de départ
    draw_circle(Vector2(470, 760), 115, Color("#638c50"))
