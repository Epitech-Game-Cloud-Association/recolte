#ifndef RECOLTE_H
#define RECOLTE_H

#include <CSFML/Graphics.h>
#include <CSFML/Window.h>
#include <CSFML/System.h>
#include <stdbool.h>

#define WINDOW_WIDTH 1152
#define WINDOW_HEIGHT 648

#define BUCKET_START_X 576.0f
#define BUCKET_START_Y 580.0f
#define BUCKET_SPEED 500.0f
#define BUCKET_MARGIN 60.0f
#define BUCKET_HALF_W 50.0f
#define BUCKET_HALF_H 40.0f

#define APPLE_SPAWN_INTERVAL 1.2f
#define APPLE_SPAWN_MARGIN 50.0f
#define APPLE_START_Y -40.0f
#define APPLE_FALL_SPEED 250.0f
#define APPLE_RADIUS 18.0f
#define MAX_APPLES 64

typedef struct {
    float x;
    float y;
    bool active;
} Apple;

typedef struct {
    sfRenderWindow *window;
    sfTexture *bucket_tex;
    sfTexture *apple_tex;
    sfFont *font;
    sfSprite *bucket_sprite;
    sfSprite *apple_sprite;
    sfText *score_text;
    sfClock *clock;

    float bucket_x;
    float bucket_y;
    bool tween_active;
    float tween_time;

    Apple apples[MAX_APPLES];
    float spawn_timer;
    int score;
} Game;

/* utils.c */
float clamp_f(float val, float min_v, float max_v);
float rand_range_f(float min_v, float max_v);
bool check_circle_rect_collision(float cx, float cy, float r,
                                 float rx, float ry, float hw, float hh);
sfTexture *load_texture_without_white(const char *path);

/* game.c */
bool game_init(Game *game);
void game_run(Game *game);
void game_destroy(Game *game);

#endif
