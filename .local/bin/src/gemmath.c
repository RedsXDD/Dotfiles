#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv) {
  if (argc < 2) {
    printf("usage: %s <percentage> without %% sign.\n", argv[0]);
    return 1;
  }

  const uint32_t SEMI = 999999;
  uint32_t percentage = (uint32_t)atoi(argv[1]); // Ascii on argv[1] is also valid as the variable will be set to 0 by atoi.
  if (percentage > 120) {
    printf("The maximum possible ritual bonus within KOT is 120%%.\n");
      return 1;
  }

  uint32_t ideal_gem = (uint32_t)(((double)299999700 / (percentage + 100)) + 0.5);
  uint32_t total_semis = ideal_gem / SEMI;

  if (total_semis > 2) {
    printf("ideal gem = %i = %i semis", ideal_gem, total_semis);
  } else if (total_semis > 1) {
    uint32_t extra_gems = ideal_gem % SEMI;
    printf("ideal gem = %i = %i semis + %i", ideal_gem, total_semis, extra_gems);
  } else {
    uint32_t extra_gems = ideal_gem % SEMI - 100;
    printf("ideal gem = %i = %i semi + %i + 100", ideal_gem, total_semis, extra_gems);
  }
  printf("\n");

  return 0;
}
