#include "../include/recolte.h"
#include <stdlib.h>

float clamp_f(float val, float min_v, float max_v) {
    if (val < min_v) return min_v;
    if (val > max_v) return max_v;
    return val;
}

float rand_range_f(float min_v, float max_v) {
    return min_v + ((float)rand() / (float)RAND_MAX) * (max_v - min_v);
}

bool check_circle_rect_collision(float cx, float cy, float r,
                                 float rx, float ry, float hw, float hh) {
    float closest_x = clamp_f(cx, rx - hw, rx + hw);
    float closest_y = clamp_f(cy, ry - hh, ry + hh);
    float dx = cx - closest_x;
    float dy = cy - closest_y;
    return (dx * dx + dy * dy) <= (r * r);
}

sfTexture *load_texture_without_white(const char *path) {
    sfImage *img = sfImage_createFromFile(path);
    if (!img) return NULL;

    sfVector2u size = sfImage_getSize(img);
    for (unsigned int y = 0; y < size.y; y++) {
        for (unsigned int x = 0; x < size.x; x++) {
            sfVector2u coords = {x, y};
            sfColor c = sfImage_getPixel(img, coords);
            if (c.r > 200 && c.g > 200 && c.b > 200) {
                c.a = 0;
                sfImage_setPixel(img, coords, c);
            }
        }
    }

    sfTexture *tex = sfTexture_createFromImage(img, NULL);
    sfImage_destroy(img);
    return tex;
}
