#include "../include/recolte.h"
#include <CSFML/Window/WindowBase.h>
#include <stdio.h>
#include <string.h>

static void game_update_bucket(Game *game, float dt) {
    float dir = 0.0f;
    if (sfKeyboard_isKeyPressed(sfKeyLeft)) dir -= 1.0f;
    if (sfKeyboard_isKeyPressed(sfKeyRight)) dir += 1.0f;

    game->bucket_x += dir * BUCKET_SPEED * dt;
    game->bucket_x = clamp_f(game->bucket_x, BUCKET_MARGIN, WINDOW_WIDTH - BUCKET_MARGIN);
    sfSprite_setPosition(game->bucket_sprite, (sfVector2f){game->bucket_x, game->bucket_y});

    if (game->tween_active) {
        game->tween_time += dt;
        float sx = 1.0f, sy = 1.0f;
        if (game->tween_time < 0.08f) {
            float t = game->tween_time / 0.08f;
            sx = 1.0f + (1.15f - 1.0f) * t;
            sy = 1.0f + (0.85f - 1.0f) * t;
        } else if (game->tween_time < 0.20f) {
            float t = (game->tween_time - 0.08f) / 0.12f;
            sx = 1.15f + (1.0f - 1.15f) * t;
            sy = 0.85f + (1.0f - 0.85f) * t;
        } else {
            game->tween_active = false;
        }
        sfSprite_setScale(game->bucket_sprite, (sfVector2f){0.25f * sx, 0.25f * sy});
    }
}

static void game_update_apples(Game *game, float dt) {
    char score_buf[64];

    game->spawn_timer += dt;
    if (game->spawn_timer >= APPLE_SPAWN_INTERVAL) {
        game->spawn_timer -= APPLE_SPAWN_INTERVAL;
        for (int i = 0; i < MAX_APPLES; i++) {
            if (!game->apples[i].active) {
                game->apples[i].active = true;
                game->apples[i].x = rand_range_f(APPLE_SPAWN_MARGIN, WINDOW_WIDTH - APPLE_SPAWN_MARGIN);
                game->apples[i].y = APPLE_START_Y;
                break;
            }
        }
    }

    for (int i = 0; i < MAX_APPLES; i++) {
        if (!game->apples[i].active) continue;

        game->apples[i].y += APPLE_FALL_SPEED * dt;

        if (check_circle_rect_collision(game->apples[i].x, game->apples[i].y, APPLE_RADIUS,
                                        game->bucket_x, game->bucket_y, BUCKET_HALF_W, BUCKET_HALF_H)) {
            game->apples[i].active = false;
            game->score += 1;
            snprintf(score_buf, sizeof(score_buf), "Score : %d", game->score);
            sfText_setString(game->score_text, score_buf);
            game->tween_active = true;
            game->tween_time = 0.0f;
        } else if (game->apples[i].y > WINDOW_HEIGHT + 50.0f) {
            game->apples[i].active = false;
        }
    }
}

static void game_render(Game *game) {
    sfRenderWindow_clear(game->window, sfWhite);

    for (int i = 0; i < MAX_APPLES; i++) {
        if (!game->apples[i].active) continue;
        sfSprite_setPosition(game->apple_sprite, (sfVector2f){game->apples[i].x, game->apples[i].y});
        sfRenderWindow_drawSprite(game->window, game->apple_sprite, NULL);
    }

    sfRenderWindow_drawSprite(game->window, game->bucket_sprite, NULL);
    sfRenderWindow_drawText(game->window, game->score_text, NULL);
    sfRenderWindow_display(game->window);
}

bool game_init(Game *game) {
    memset(game, 0, sizeof(*game));

    sfVideoMode mode = {{WINDOW_WIDTH, WINDOW_HEIGHT}, 32};
    game->window = sfRenderWindow_create(mode, "Recolte", sfClose | sfResize, sfWindowed, NULL);
    if (!game->window) {
        fprintf(stderr, "Failed to create window\n");
        return false;
    }
    sfRenderWindow_setFramerateLimit(game->window, 60);

    game->bucket_tex = load_texture_without_white("assets/bucket.jpeg");
    game->apple_tex = load_texture_without_white("assets/apple.jpeg");
    game->font = sfFont_createFromFile("/usr/share/fonts/truetype/noto/NotoSans-Regular.ttf");
    if (!game->bucket_tex || !game->apple_tex || !game->font) {
        fprintf(stderr, "Failed to load assets\n");
        game_destroy(game);
        return false;
    }

    game->bucket_sprite = sfSprite_create(game->bucket_tex);
    sfVector2u bucket_size = sfTexture_getSize(game->bucket_tex);
    sfSprite_setOrigin(game->bucket_sprite, (sfVector2f){bucket_size.x / 2.0f, bucket_size.y / 2.0f});
    sfSprite_setScale(game->bucket_sprite, (sfVector2f){0.25f, 0.25f});

    game->apple_sprite = sfSprite_create(game->apple_tex);
    sfVector2u apple_size = sfTexture_getSize(game->apple_tex);
    sfSprite_setOrigin(game->apple_sprite, (sfVector2f){apple_size.x / 2.0f, apple_size.y / 2.0f});
    sfSprite_setScale(game->apple_sprite, (sfVector2f){0.08f, 0.08f});

    game->score_text = sfText_create(game->font);
    sfText_setCharacterSize(game->score_text, 32);
    sfText_setFillColor(game->score_text, sfBlack);
    sfText_setPosition(game->score_text, (sfVector2f){20.0f, 20.0f});
    sfText_setString(game->score_text, "Score : 0");

    game->bucket_x = BUCKET_START_X;
    game->bucket_y = BUCKET_START_Y;
    game->clock = sfClock_create();
    return true;
}

void game_run(Game *game) {
    while (sfRenderWindow_isOpen(game->window)) {
        sfEvent event;
        while (sfRenderWindow_pollEvent(game->window, &event)) {
            if (event.type == sfEvtClosed) {
                sfRenderWindow_close(game->window);
            }
        }

        float dt = sfTime_asSeconds(sfClock_restart(game->clock));
        if (dt > 0.1f) dt = 0.1f;

        game_update_bucket(game, dt);
        game_update_apples(game, dt);
        game_render(game);
    }
}

void game_destroy(Game *game) {
    if (game->clock) sfClock_destroy(game->clock);
    if (game->score_text) sfText_destroy(game->score_text);
    if (game->apple_sprite) sfSprite_destroy(game->apple_sprite);
    if (game->bucket_sprite) sfSprite_destroy(game->bucket_sprite);
    if (game->font) sfFont_destroy(game->font);
    if (game->apple_tex) sfTexture_destroy(game->apple_tex);
    if (game->bucket_tex) sfTexture_destroy(game->bucket_tex);
    if (game->window) sfRenderWindow_destroy(game->window);
}
