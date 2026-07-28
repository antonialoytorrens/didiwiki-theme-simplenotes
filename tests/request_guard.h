#ifndef DIDIWIKI_NOTES_REQUEST_GUARD_H
#define DIDIWIKI_NOTES_REQUEST_GUARD_H

/* Thin orchestration around wikihome_action_blocked(): calls `on_block` if
 * the request would be rejected, `on_allow` otherwise. Not wired into any
 * server - it exists as a seam the cmocka tests can mock, since the pure
 * predicate on its own gives Unity nothing further to exercise.
 */
void handle_request(const char *page, const char *args,
                     void (*on_block)(const char *page, const char *args),
                     void (*on_allow)(const char *page, const char *args));

#endif
