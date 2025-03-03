#include <errno.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>

#define PROGNAME "./mf"
const uint16_t DIRPERMS = 0755;
const uint16_t SHPERMS = 0755;
const uint8_t FILEPATH_SEP = '/';

uint8_t handle_file(char *);
uint8_t create_file(char *);
uint8_t create_dir(const char *);

int main(int argc, char **argv) {
  if (argc < 2) {
    fprintf(stderr, "%s: must give a list of files and/or directories to be created!\n", PROGNAME);
    return EXIT_FAILURE;
  }

  for (int i = 1; i < argc; i++) {
    uint8_t exitcode = handle_file(argv[i]);
    if (EXIT_SUCCESS != exitcode) {
      fprintf(stderr, "%s file handling failed, exitting ...", PROGNAME);
      exit(EXIT_FAILURE);
    }
  }

  return EXIT_SUCCESS;
}

uint8_t handle_file(char *file) {
  uint8_t exitcode = 0;
  size_t len = strlen(file);

  uint8_t contains_slash = (NULL != strchr(file, FILEPATH_SEP));
  uint8_t ends_with_slash = (len > 0 && file[len - 1] == FILEPATH_SEP);

  if (contains_slash && ends_with_slash) {
    exitcode = create_dir(file);
    return (EXIT_SUCCESS == exitcode) ? EXIT_SUCCESS : EXIT_FAILURE;
  }

  if (contains_slash) {
    exitcode = create_dir(file);
    if (EXIT_SUCCESS != exitcode) {
      return EXIT_FAILURE;
    }

    exitcode = create_file(file);
    return (EXIT_SUCCESS == exitcode) ? EXIT_SUCCESS : EXIT_FAILURE;
  }

  exitcode = create_file(file);
  return (EXIT_SUCCESS == exitcode) ? EXIT_SUCCESS : EXIT_FAILURE;
}

uint8_t create_file(char *filename) {
  size_t len = strlen(filename);
  uint8_t is_script = 1;

  // Check if the file ends with '.sh'
  if (len > 3 && filename[len - 3] == '.' && filename[len - 2] == 's' && filename[len - 1] == 'h') {
    is_script = 0;
    filename[len - 3] = '\0'; // Trim any '.sh' extension.
  }

  // Return if file already exists.
  FILE *file = NULL;
  file = fopen(filename, "r");
  if (NULL != file) {
    fprintf(stdout, "%s: the file '%s' already exits.\n", PROGNAME, filename);
    return EXIT_FAILURE;
  }

  // If the file doesn't exist (aka fopen ptr is NULL), try create it.
  file = fopen(filename, "w");
  if (NULL == file) {
    fprintf(stderr, "%s: can't create the %s '%s': %s\n", PROGNAME, ((0 == is_script) ? "script" : "file"), filename, strerror(errno));
    return EXIT_FAILURE;
  }

  // Return if the file isn't a script as no more work needs to be done.
  if (0 != is_script) {
    fprintf(stdout, "%s: successfully created the %s '%s'\n", PROGNAME, ((0 == is_script) ? "script" : "file"), filename);
    goto cleanup;
  }

  // Setup shell script boilerplate.
  int chmod_ret = chmod(filename, SHPERMS);
  if (0 != chmod_ret) { fprintf(stderr, "%s: couldn't change file permissions of '%s': %s\n", PROGNAME, filename, strerror(errno)); }
  if (0 == is_script) { fputs("#!/usr/bin/env sh\n\necho 'Hello World'\n", file); }

  fprintf(stdout, "%s: successfully created the %s '%s'\n", PROGNAME, ((0 == is_script) ? "script" : "file"), filename);

cleanup:
  fclose(file);
  file = NULL;

  return EXIT_SUCCESS;
}

uint8_t create_dir(const char *dirname) {
  uint8_t ret = EXIT_SUCCESS;

  const char *p = NULL;
  char *temp = NULL;

  temp = calloc(1, strlen(dirname) + 1);
  if (NULL == temp) {
    fprintf(stderr, "%s: couldn't allocate array memory: %s\n", PROGNAME, strerror(errno));
    return EXIT_FAILURE;
  }

  p = dirname;
  while (NULL != (p = strchr(p, FILEPATH_SEP))) {
    if (p != dirname && FILEPATH_SEP == *(p - 1)) {
      p++;
      continue;
    }

    memcpy(temp, dirname, (size_t)(p - dirname));
    temp[p - dirname] = '\0';
    p++;

    if (0 != mkdir(temp, DIRPERMS)) {
      if (errno != EEXIST) {
        ret = EXIT_FAILURE;
        fprintf(stderr, "%s: can't create directory %s: %s\n", PROGNAME, dirname, strerror(errno));
        break;
      }
    }
  }

  if (EXIT_SUCCESS == ret) { fprintf(stdout, "%s: successfully created directory %s\n", PROGNAME, temp); }

  free(temp);
  temp = NULL;

  return ret;
}
