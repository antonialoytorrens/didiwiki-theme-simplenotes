#include <stdarg.h>
#include <stddef.h>
#include <setjmp.h>
#include <string.h>

#include <cmocka.h>

#include "request_guard.h"

/* Mock callbacks: record that they fired and let cmocka assert what they
 * were called with, via the usual expect_/check_expected pairing. */

static void mock_on_block(const char *page, const char *args) {
  function_called();
  check_expected_ptr(page);
  check_expected_ptr(args);
}

static void mock_on_allow(const char *page, const char *args) {
  function_called();
  check_expected_ptr(page);
  check_expected_ptr(args);
}

static void expect_block(const char *page, const char *args) {
  expect_function_call(mock_on_block);
  expect_string(mock_on_block, page, page);
  if (args) {
    expect_string(mock_on_block, args, args);
  } else {
    expect_value(mock_on_block, args, NULL);
  }
  handle_request(page, args, mock_on_block, mock_on_allow);
}

static void expect_allow(const char *page, const char *args) {
  expect_function_call(mock_on_allow);
  if (page) {
    expect_string(mock_on_allow, page, page);
  } else {
    expect_value(mock_on_allow, page, NULL);
  }
  if (args) {
    expect_string(mock_on_allow, args, args);
  } else {
    expect_value(mock_on_allow, args, NULL);
  }
  handle_request(page, args, mock_on_block, mock_on_allow);
}

static void test_blocks_protected_pages_edit_and_delete(void **state) {
  (void)state;
  expect_block("WikiHome", "edit");
  expect_block("WikiHome", "delete");
  expect_block("WikiFiles", "edit");
  expect_block("WikiFiles", "delete");
  expect_block("WikiHelp", "edit");
  expect_block("WikiHelp", "delete");
}

static void test_allows_plain_get_on_protected_pages(void **state) {
  (void)state;
  expect_allow("WikiHome", NULL);
  expect_allow("WikiFiles", NULL);
  expect_allow("WikiHelp", NULL);
}

static void test_allows_other_pages(void **state) {
  (void)state;
  expect_allow("SomeNote", "edit");
  expect_allow("SomeNote", "delete");
  expect_allow(NULL, "edit");
}

int main(void) {
  const struct CMUnitTest tests[] = {
      cmocka_unit_test(test_blocks_protected_pages_edit_and_delete),
      cmocka_unit_test(test_allows_plain_get_on_protected_pages),
      cmocka_unit_test(test_allows_other_pages),
  };
  return cmocka_run_group_tests(tests, NULL, NULL);
}
