#include <string.h>

#include "page_guard.h"

static const char *const PROTECTED_PAGES[] = {"WikiHome", "WikiFiles",
                                                "WikiHelp"};
static const int PROTECTED_PAGE_COUNT =
    sizeof(PROTECTED_PAGES) / sizeof(PROTECTED_PAGES[0]);

static int is_protected_page(const char *page) {
  int i;
  if (!page) {
    return 0;
  }
  for (i = 0; i < PROTECTED_PAGE_COUNT; i++) {
    if (strcmp(page, PROTECTED_PAGES[i]) == 0) {
      return 1;
    }
  }
  return 0;
}

int protected_page_action_blocked(const char *page, const char *args) {
  if (!is_protected_page(page) || !args) {
    return 0;
  }
  return strcmp(args, "edit") == 0 || strcmp(args, "delete") == 0;
}
