#include "request_guard.h"

#include "page_guard.h"

void handle_request(const char *page, const char *args,
                     void (*on_block)(const char *page, const char *args),
                     void (*on_allow)(const char *page, const char *args)) {
  if (protected_page_action_blocked(page, args)) {
    on_block(page, args);
  } else {
    on_allow(page, args);
  }
}
