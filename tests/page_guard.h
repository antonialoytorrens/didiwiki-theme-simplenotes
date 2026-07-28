#ifndef DIDIWIKI_NOTES_PAGE_GUARD_H
#define DIDIWIKI_NOTES_PAGE_GUARD_H

/* Mirrors the `location = /WikiHome`, `/WikiFiles` and `/WikiHelp` blocks
 * in examples/nginx.conf: none of the three pages people are steered to on
 * every visit may be edited or deleted. Keep this predicate and the nginx
 * rules in sync by hand if either changes.
 *
 * Returns non-zero if a request for `page` with query string `args` is one
 * nginx would reject (edit or delete of a protected page), zero otherwise.
 * `page` and `args` may be NULL (no query string at all, e.g. a plain GET).
 */
int protected_page_action_blocked(const char *page, const char *args);

#endif
