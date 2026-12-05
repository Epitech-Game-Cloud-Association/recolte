#include "../include/recolte.h"
#include <stdlib.h>
#include <time.h>

int main(void) {
    Game game;

    srand((unsigned int)time(NULL));
    if (!game_init(&game)) {
        return 1;
    }
    game_run(&game);
    game_destroy(&game);
    return 0;
}
